import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;

import '../data/mock_data.dart';
import '../models/admin_alert.dart';
import '../models/business.dart';
import '../models/category.dart';
import '../models/moderation_notice.dart';
import '../models/product.dart';
import '../models/qr_scan.dart';
import '../models/rating.dart';
import '../models/reactivation_request.dart';

/// Estado compartido entre los flujos de cliente, emprendedor y administrador.
///
/// AppState() usa Firebase (Auth + Firestore). AppState.local() usa solo
/// memoria con datos de ejemplo y se utiliza en las pruebas.
class AppState extends ChangeNotifier {
  AppState()
      : _cloud = true,
        _categories = [],
        _businesses = [],
        _notices = [],
        _requests = [];

  AppState.local()
      : _cloud = false,
        _categories = MockData.categories(),
        _businesses = MockData.businesses(),
        _notices = MockData.notices(),
        _requests = MockData.requests();

  final bool _cloud;
  List<Category> _categories;
  List<Business> _businesses;
  List<ModerationNotice> _notices;
  List<ReactivationRequest> _requests;
  List<QrScan> _scans = [];

  Owner? _user;
  int _idCounter = 100;
  bool _catsLoaded = false;
  bool _seeding = false;
  bool _negLoaded = false;

  /// true cuando ya llegaron los negocios desde Firestore (o en modo local).
  bool get businessesLoaded => _negLoaded || !_cloud;

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _negDocs = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _prodDocs = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _calDocs = [];
  final List<StreamSubscription<dynamic>> _publicSubs = [];
  final List<StreamSubscription<dynamic>> _authSubs = [];

  final String deviceId = 'dispositivo-${DateTime.now().millisecondsSinceEpoch}';
  static const _qrPrefix = 'miralocal:emprendimiento:';

  String _newId(String prefix) => '$prefix${_idCounter++}';

  // Firebase se toca solo dentro de métodos de modo nube.
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Ejecuta una escritura en Firestore sin bloquear la interfaz.
  void _run(Future<void> Function() action) {
    if (!_cloud) return;
    action().catchError((Object e) {
      debugPrint('Firestore: $e');
    });
  }

  void _updateBusiness(String id, Map<String, dynamic> data) {
    _run(() => _db.collection('negocios').doc(id).update(data));
  }

  // ───────────── Escucha en tiempo real ─────────────
  /// Inicia las listas públicas (categorías, negocios, productos, calificaciones).
  void start() {
    if (!_cloud || _publicSubs.isNotEmpty) return;

    _publicSubs.add(_db.collection('categorias').snapshots().listen((snap) {
      final docs = snap.docs.toList()
        ..sort((a, b) => _ord(a.data()).compareTo(_ord(b.data())));
      _categories = [
        for (final d in docs)
          Category(
            id: d.id,
            name: (d.data()['nombre'] as String?) ?? '',
            description: (d.data()['descripcion'] as String?) ?? '',
          ),
      ];
      _catsLoaded = true;
      notifyListeners();
      _maybeSeedCategories();
    }, onError: _streamError));

    _publicSubs.add(_db.collection('negocios').snapshots().listen((snap) {
      _negDocs = snap.docs;
      _negLoaded = true;
      _rebuild();
    }, onError: _streamError));

    _publicSubs.add(_db.collection('productos').snapshots().listen((snap) {
      _prodDocs = snap.docs;
      _rebuild();
    }, onError: _streamError));

    _publicSubs.add(_db.collection('calificaciones').snapshots().listen((snap) {
      _calDocs = snap.docs;
      _rebuild();
    }, onError: _streamError));
  }

  /// Espera (máx. 3 s) a que lleguen los negocios, para decidir bien la pantalla de inicio.
  Future<void> waitForBusinesses() async {
    for (var i = 0; i < 30 && !businessesLoaded; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Listas que solo ve quien inició sesión (avisos, solicitudes, escaneos).
  void _startAuthStreams() {
    if (!_cloud) return;
    _stopAuthStreams();

    _authSubs.add(_db.collection('avisos').snapshots().listen((snap) {
      _notices = [
        for (final d in snap.docs)
          ModerationNotice(
            id: d.id,
            businessId: (d.data()['negocioId'] as String?) ?? d.id,
            status: _statusFrom(d.data()['estado'] as String?),
            reason: (d.data()['motivo'] as String?) ?? '',
            date: _date(d.data()['fecha']),
          ),
      ];
      notifyListeners();
    }, onError: _streamError));

    _authSubs.add(_db.collection('solicitudes').snapshots().listen((snap) {
      _requests = [
        for (final d in snap.docs)
          ReactivationRequest(
            id: d.id,
            businessId: (d.data()['negocioId'] as String?) ?? d.id,
            message: (d.data()['mensaje'] as String?) ?? '',
            date: _date(d.data()['fecha']),
          ),
      ];
      notifyListeners();
    }, onError: _streamError));

    _authSubs.add(_db.collection('escaneos').snapshots().listen((snap) {
      _scans = [
        for (final d in snap.docs)
          QrScan(
            id: d.id,
            businessId: (d.data()['negocioId'] as String?) ?? '',
            deviceId: (d.data()['deviceId'] as String?) ?? '',
            date: _date(d.data()['fecha']),
          ),
      ];
      notifyListeners();
    }, onError: _streamError));
  }

  void _stopAuthStreams() {
    for (final s in _authSubs) {
      s.cancel();
    }
    _authSubs.clear();
  }

  void _streamError(Object e) => debugPrint('Firestore stream: $e');

  @override
  void dispose() {
    for (final s in _publicSubs) {
      s.cancel();
    }
    _stopAuthStreams();
    super.dispose();
  }

  int _ord(Map<String, dynamic> m) => (m['orden'] as num?)?.toInt() ?? 999;

  DateTime _date(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();

  BusinessStatus _statusFrom(String? v) {
    switch (v) {
      case 'activo':
        return BusinessStatus.active;
      case 'rechazado':
        return BusinessStatus.rejected;
      case 'suspendido':
        return BusinessStatus.suspended;
      default:
        return BusinessStatus.pending;
    }
  }

  String _statusTo(BusinessStatus s) {
    switch (s) {
      case BusinessStatus.pending:
        return 'pendiente';
      case BusinessStatus.active:
        return 'activo';
      case BusinessStatus.rejected:
        return 'rechazado';
      case BusinessStatus.suspended:
        return 'suspendido';
    }
  }

  /// Reconstruye los negocios juntando negocios, productos y calificaciones.
  void _rebuild() {
    final products = <String, List<Product>>{};
    for (final d in _prodDocs) {
      final m = d.data();
      final bid = (m['negocioId'] as String?) ?? '';
      products.putIfAbsent(bid, () => []).add(Product(
            id: d.id,
            name: (m['nombre'] as String?) ?? '',
            price: (m['precio'] as num?)?.toDouble() ?? 0,
            photo: (m['foto'] as String?) ?? '',
            available: (m['disponible'] as bool?) ?? true,
            spec: (m['especificacion'] as String?) ?? '',
          ));
    }

    final ratings = <String, List<Rating>>{};
    for (final d in _calDocs) {
      final m = d.data();
      final bid = (m['negocioId'] as String?) ?? '';
      ratings.putIfAbsent(bid, () => []).add(Rating(
            id: d.id,
            businessId: bid,
            stars: (m['estrellas'] as num?)?.toInt() ?? 1,
            comment: (m['comentario'] as String?) ?? '',
            date: _date(m['fecha']),
          ));
    }
    for (final list in ratings.values) {
      list.sort((a, b) => a.date.compareTo(b.date));
    }

    final list = <Business>[
      for (final d in _negDocs)
        _businessFrom(
          d.id,
          d.data(),
          products[d.id] ?? <Product>[],
          ratings[d.id] ?? <Rating>[],
        ),
    ];
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _businesses = list;
    notifyListeners();
  }

  Business _businessFrom(
    String id,
    Map<String, dynamic> m,
    List<Product> products,
    List<Rating> ratings,
  ) {
    final created = m['creado'];
    return Business(
      id: id,
      name: (m['nombre'] as String?) ?? '',
      description: (m['descripcion'] as String?) ?? '',
      categoryId: (m['categoriaId'] as String?) ?? '',
      photos: List<String>.from((m['fotos'] as List<dynamic>?) ?? const []),
      products: products,
      days: ((m['dias'] as List<dynamic>?) ?? const [])
          .map((e) => (e as num).toInt())
          .toSet(),
      openMinutes: (m['apertura'] as num?)?.toInt() ?? 540,
      closeMinutes: (m['cierre'] as num?)?.toInt() ?? 1080,
      available: (m['disponible'] as bool?) ?? true,
      zone: (m['zona'] as String?) ?? '',
      ownerName: (m['ownerName'] as String?) ?? '',
      ownerEmail: (m['ownerEmail'] as String?) ?? '',
      ownerUid: (m['ownerUid'] as String?) ?? '',
      whatsapp: (m['whatsapp'] as String?) ?? '',
      ratings: ratings,
      status: _statusFrom(m['estado'] as String?),
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> _businessMap(Business b) => {
        'nombre': b.name,
        'descripcion': b.description,
        'categoriaId': b.categoryId,
        'fotos': List<String>.of(b.photos),
        'dias': (b.days.toList()..sort()),
        'apertura': b.openMinutes,
        'cierre': b.closeMinutes,
        'disponible': b.available,
        'zona': b.zone,
        'whatsapp': b.whatsapp,
        'estado': _statusTo(b.status),
        'ownerUid': b.ownerUid,
        'ownerEmail': b.ownerEmail,
        'ownerName': b.ownerName,
        'creado': FieldValue.serverTimestamp(),
      };

  /// El administrador crea las categorías base la primera vez que entra.
  void _maybeSeedCategories() {
    if (!_cloud || !_catsLoaded || _seeding) return;
    if (_categories.isNotEmpty || _user?.role != UserRole.administrador) return;
    _seeding = true;
    _run(() async {
      final batch = _db.batch();
      final defaults = MockData.categories();
      for (var i = 0; i < defaults.length; i++) {
        final c = defaults[i];
        batch.set(_db.collection('categorias').doc(c.id), {
          'nombre': c.name,
          'descripcion': c.description,
          'orden': i,
        });
      }
      await batch.commit();
    });
  }

  // ───────────── Consultas ─────────────
  List<Category> get categories => List.unmodifiable(_categories);
  List<Business> get businesses => List.unmodifiable(_businesses);
  List<ModerationNotice> get notices => List.unmodifiable(_notices);
  List<ReactivationRequest> get requests => List.unmodifiable(_requests);

  String categoryName(String id) {
    for (final c in _categories) {
      if (c.id == id) return c.name;
    }
    return 'Sin categoría';
  }

  Business? businessById(String id) {
    for (final b in _businesses) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Solo negocios activos y disponibles (regla de visibilidad del cliente).
  List<Business> get visibleBusinesses =>
      _businesses.where((b) => b.visibleToClients).toList();

  List<Business> featured({int limit = 4}) {
    final list = visibleBusinesses
      ..sort((a, b) => b.average.compareTo(a.average));
    return list.take(limit).toList();
  }

  int visibleCountForCategory(String categoryId) =>
      visibleBusinesses.where((b) => b.categoryId == categoryId).length;

  List<Business> searchVisible({String query = '', String? categoryId}) =>
      _filter(visibleBusinesses, query, categoryId, null);

  /// El administrador ve todos los negocios sin importar estado o disponibilidad.
  List<Business> searchAll({
    String query = '',
    String? categoryId,
    BusinessStatus? status,
  }) =>
      _filter(_businesses, query, categoryId, status);

  List<Business> _filter(
    Iterable<Business> source,
    String query,
    String? categoryId,
    BusinessStatus? status,
  ) {
    final q = query.trim().toLowerCase();
    return source
        .where((b) =>
            (q.isEmpty || b.name.toLowerCase().contains(q)) &&
            (categoryId == null || b.categoryId == categoryId) &&
            (status == null || b.status == status))
        .toList();
  }

  // ───────────── Avisos del administrador ─────────────
  /// Pendientes por atender: negocios nuevos por aprobar y solicitudes de
  /// reactivación. Se resuelven solos cuando el administrador actúa.
  List<AdminAlert> get adminAlerts {
    final list = <AdminAlert>[];
    for (final b in _businesses) {
      if (b.status == BusinessStatus.pending) {
        list.add(AdminAlert(
          type: AdminAlertType.newBusiness,
          businessId: b.id,
          title: 'Nuevo negocio por aprobar',
          detail: '${b.name} · ${categoryName(b.categoryId)}',
          date: b.createdAt,
        ));
      }
    }
    for (final r in _requests) {
      final b = businessById(r.businessId);
      if (b == null) continue;
      list.add(AdminAlert(
        type: AdminAlertType.reactivationRequest,
        businessId: b.id,
        title: 'Solicitud de reactivación',
        detail: '${b.name}: ${r.message}',
        date: r.date,
      ));
    }
    list.sort((a, b) => (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)));
    return list;
  }

  int get adminAlertCount => adminAlerts.length;

  // ───────────── Sesión real (Firebase Auth + Firestore) ─────────────
  Owner? get currentOwner => _user;
  bool get isLoggedIn => _user != null;
  UserRole? get role => _user?.role;

  Business? get ownerBusiness {
    final u = _user;
    if (u == null) return null;
    for (final b in _businesses) {
      final mine = u.uid.isNotEmpty
          ? b.ownerUid == u.uid
          : b.ownerEmail.toLowerCase() == u.email;
      if (mine) return b;
    }
    return null;
  }

  UserRole _roleFrom(String? value) {
    switch (value) {
      case 'emprendedor':
        return UserRole.emprendedor;
      case 'administrador':
        return UserRole.administrador;
      default:
        return UserRole.cliente;
    }
  }

  String _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'El correo no es válido';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo. Inicia sesión para continuar.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres)';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento';
      default:
        return 'No se pudo completar la acción (${e.code})';
    }
  }

  Future<void> _loadProfile(User u) async {
    final ref = _db.collection('usuarios').doc(u.uid);
    var snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'nombre': u.displayName ?? u.email ?? '',
        'correo': (u.email ?? '').toLowerCase(),
        'rol': 'cliente',
      });
      snap = await ref.get();
    }
    final d = snap.data() ?? <String, dynamic>{};
    _user = Owner(
      uid: u.uid,
      name: (d['nombre'] as String?) ?? '',
      email: (u.email ?? '').toLowerCase(),
      password: '',
      role: _roleFrom(d['rol'] as String?),
    );
    _startAuthStreams();
    notifyListeners();
    _maybeSeedCategories();
  }

  /// Devuelve un mensaje de error o null si el acceso fue correcto.
  Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _loadProfile(cred.user!);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e);
    } catch (_) {
      return 'No se pudo iniciar sesión. Revisa tu conexión.';
    }
  }

  /// Devuelve un mensaje de error o null si la cuenta se creó.
  Future<String?> registerOwner({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.emprendedor,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final cleanName = name.trim();
      await cred.user!.updateDisplayName(cleanName);
      await _db.collection('usuarios').doc(cred.user!.uid).set({
        'nombre': cleanName,
        'correo': email.trim().toLowerCase(),
        'rol': role.name,
      });
      _user = Owner(
        uid: cred.user!.uid,
        name: cleanName,
        email: email.trim().toLowerCase(),
        password: '',
        role: role,
      );
      _startAuthStreams();
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e);
    } catch (_) {
      return 'No se pudo crear la cuenta. Revisa tu conexión.';
    }
  }

  /// Envía el correo real de restablecimiento. Devuelve error o null.
  Future<String?> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e);
    } catch (_) {
      return 'No se pudo enviar el correo. Revisa tu conexión.';
    }
  }

  /// Recupera la sesión guardada al abrir la app. Devuelve true si había una.
  Future<bool> restoreSession() async {
    try {
      final u = _auth.currentUser;
      if (u == null) return false;
      await _loadProfile(u);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logoutOwner() async {
    _user = null;
    if (_cloud) {
      _stopAuthStreams();
      _notices = [];
      _requests = [];
      _scans = [];
    }
    notifyListeners();
    if (!_cloud) return;
    try {
      await _auth.signOut();
    } catch (_) {}
  }

  Future<void> updateProfile(String name) async {
    final u = _user;
    if (u == null) return;
    u.name = name.trim();
    final b = ownerBusiness;
    if (b != null) {
      b.ownerName = u.name;
      _updateBusiness(b.id, {'ownerName': u.name});
    }
    notifyListeners();
    _run(() => _db.collection('usuarios').doc(u.uid).update({'nombre': u.name}));
  }

  // ───────────── Emprendedor ─────────────
  Business registerBusiness({
    required String name,
    required String categoryId,
    required String description,
    required String zone,
    required Set<int> days,
    required int openMinutes,
    required int closeMinutes,
    required String whatsapp,
    required List<String> photos,
  }) {
    final owner = currentOwner!;
    final id = _cloud ? _db.collection('negocios').doc().id : _newId('b');
    final business = Business(
      id: id,
      name: name.trim(),
      description: description.trim(),
      categoryId: categoryId,
      photos: List<String>.of(photos),
      products: [],
      days: Set<int>.of(days),
      openMinutes: openMinutes,
      closeMinutes: closeMinutes,
      available: true,
      zone: zone.trim(),
      ownerName: owner.name,
      ownerEmail: owner.email,
      ownerUid: owner.uid,
      whatsapp: whatsapp.trim(),
      ratings: [],
      status: BusinessStatus.pending,
      createdAt: DateTime.now(),
    );
    owner.role = UserRole.emprendedor;
    _businesses.add(business);
    notifyListeners();
    _run(() async {
      final batch = _db.batch();
      batch.set(_db.collection('negocios').doc(id), _businessMap(business));
      batch.update(_db.collection('usuarios').doc(owner.uid), {'rol': 'emprendedor'});
      await batch.commit();
    });
    return business;
  }

  void updateBusinessInfo(
    Business b, {
    required String name,
    required String categoryId,
    required String description,
    required String zone,
    required String whatsapp,
  }) {
    b.name = name.trim();
    b.categoryId = categoryId;
    b.description = description.trim();
    b.zone = zone.trim();
    b.whatsapp = whatsapp.trim();
    notifyListeners();
    _updateBusiness(b.id, {
      'nombre': b.name,
      'categoriaId': b.categoryId,
      'descripcion': b.description,
      'zona': b.zone,
      'whatsapp': b.whatsapp,
    });
  }

  void setAvailability(Business b, bool value) {
    b.available = value;
    notifyListeners();
    _updateBusiness(b.id, {'disponible': value});
  }

  void updateSchedule(Business b, Set<int> days, int open, int close) {
    b.days = Set<int>.of(days);
    b.openMinutes = open;
    b.closeMinutes = close;
    notifyListeners();
    _updateBusiness(b.id, {
      'dias': (b.days.toList()..sort()),
      'apertura': open,
      'cierre': close,
    });
  }

  void addProduct(Business b,
      {required String name,
      required double price,
      required String photo,
      required bool available,
      String spec = ''}) {
    final id = _cloud ? _db.collection('productos').doc().id : _newId('p');
    final photoValue = photo.trim().isEmpty ? name.trim() : photo.trim();
    b.products.add(Product(
      id: id,
      name: name.trim(),
      price: price,
      photo: photoValue,
      available: available,
      spec: spec.trim(),
    ));
    notifyListeners();
    _run(() => _db.collection('productos').doc(id).set({
          'negocioId': b.id,
          'nombre': name.trim(),
          'precio': price,
          'foto': photoValue,
          'disponible': available,
          'especificacion': spec.trim(),
        }));
  }

  void updateProduct(Product p,
      {required String name,
      required double price,
      required String photo,
      required bool available,
      String spec = ''}) {
    p.name = name.trim();
    p.price = price;
    p.photo = photo.trim().isEmpty ? name.trim() : photo.trim();
    p.available = available;
    p.spec = spec.trim();
    notifyListeners();
    _run(() => _db.collection('productos').doc(p.id).update({
          'nombre': p.name,
          'precio': p.price,
          'foto': p.photo,
          'disponible': p.available,
          'especificacion': p.spec,
        }));
  }

  void setProductAvailability(Product p, bool value) {
    p.available = value;
    notifyListeners();
    _run(() => _db.collection('productos').doc(p.id).update({'disponible': value}));
  }

  void removeProduct(Business b, Product p) {
    b.products.remove(p);
    notifyListeners();
    _run(() => _db.collection('productos').doc(p.id).delete());
  }

  void _savePhotos(Business b) =>
      _updateBusiness(b.id, {'fotos': List<String>.of(b.photos)});

  void addPhoto(Business b, String photo) {
    b.photos.add(photo);
    notifyListeners();
    _savePhotos(b);
  }

  /// No permite eliminar la última fotografía. Devuelve si se eliminó.
  bool removePhoto(Business b, String photo) {
    if (b.photos.length <= 1) return false;
    b.photos.remove(photo);
    notifyListeners();
    _savePhotos(b);
    return true;
  }

  void setCover(Business b, String photo) {
    if (b.photos.remove(photo)) {
      b.photos.insert(0, photo);
      notifyListeners();
      _savePhotos(b);
    }
  }

  // ───────────── Cliente ─────────────
  /// Una calificación por usuario y negocio: si vuelve a calificar, se actualiza.
  void addRating(Business b, int stars, String comment) {
    final uid = _user?.uid ?? '';
    if (_cloud && uid.isEmpty) return;
    final id = _cloud ? '${b.id}_$uid' : _newId('r');
    b.ratings.removeWhere((r) => r.id == id);
    b.ratings.add(Rating(
      id: id,
      businessId: b.id,
      stars: stars,
      comment: comment.trim(),
      date: DateTime.now(),
    ));
    notifyListeners();
    _run(() => _db.collection('calificaciones').doc(id).set({
          'negocioId': b.id,
          'uid': uid,
          'estrellas': stars,
          'comentario': comment.trim(),
          'fecha': FieldValue.serverTimestamp(),
        }));
  }

 // ───────────── Moderación ─────────────

// Aprueba un emprendimiento y cambia su estado a activo.
void approve(Business b) {
  b.status = BusinessStatus.active;
  notifyListeners();
  // Actualiza el estado del negocio en Firestore.
  _updateBusiness(b.id, {'estado': 'activo'});
}

// Rechaza un emprendimiento y registra el motivo.
void reject(Business b, String reason) =>
    _sanction(b, BusinessStatus.rejected, reason);

// Suspende un emprendimiento y registra el motivo.
void suspend(Business b, String reason) =>
    _sanction(b, BusinessStatus.suspended, reason);

// Aplica una sanción y guarda el aviso correspondiente.
void _sanction(Business b, BusinessStatus status, String reason) {
  // Cambia el estado del emprendimiento.
  b.status = status;

  // Elimina avisos y solicitudes anteriores de ese negocio.
  _notices.removeWhere((n) => n.businessId == b.id);
  _requests.removeWhere((r) => r.businessId == b.id);

  // Crea un aviso con el motivo de la sanción y la fecha.
  _notices.add(ModerationNotice(
    id: _cloud ? b.id : _newId('n'),
    businessId: b.id,
    status: status,
    reason: reason.trim(),
    date: DateTime.now(),
  ));

  notifyListeners();

  // Guarda los cambios en Firestore mediante una operación por lotes.
  _run(() async {
    final batch = _db.batch();

    // Actualiza el estado del negocio.
    batch.update(_db.collection('negocios').doc(b.id), {'estado': _statusTo(status)});

    // Guarda el aviso de moderación.
    batch.set(_db.collection('avisos').doc(b.id), {
      'negocioId': b.id,
      'estado': _statusTo(status),
      'motivo': reason.trim(),
      'fecha': FieldValue.serverTimestamp(),
    });

    // Elimina cualquier solicitud de reactivación anterior.
    batch.delete(_db.collection('solicitudes').doc(b.id));

    await batch.commit();
  });
}

/// Reactiva el negocio, lo marca como disponible y elimina sus pendientes.
void reactivate(Business b) {
  // Cambia el negocio a activo y disponible.
  b.status = BusinessStatus.active;
  b.available = true;

  // Elimina la solicitud y el aviso de moderación.
  _requests.removeWhere((r) => r.businessId == b.id);
  _notices.removeWhere((n) => n.businessId == b.id);

  notifyListeners();

  // Actualiza el negocio y elimina los registros pendientes en Firestore.
  _run(() async {
    final batch = _db.batch();

    batch.update(_db.collection('negocios').doc(b.id),
        {'estado': 'activo', 'disponible': true});

    batch.delete(_db.collection('avisos').doc(b.id));
    batch.delete(_db.collection('solicitudes').doc(b.id));

    await batch.commit();
  });
}

// Busca si existe un aviso de moderación para un negocio.
ModerationNotice? noticeFor(String businessId) {
  for (final n in _notices) {
    if (n.businessId == businessId) return n;
  }
  return null;
}

// Busca si existe una solicitud de reactivación para un negocio.
ReactivationRequest? requestFor(String businessId) {
  for (final r in _requests) {
    if (r.businessId == businessId) return r;
  }
  return null;
}

// Comprueba si el negocio tiene una solicitud pendiente.
bool hasPendingRequest(String businessId) => requestFor(businessId) != null;

// Obtiene la cantidad total de solicitudes pendientes.
int get pendingRequestsCount => _requests.length;

/// Devuelve false si ya hay una pendiente, el mensaje está vacío
/// o el negocio no está rechazado/suspendido.
bool requestReactivation(Business b, String message) {
  // Evita que se envíen solicitudes duplicadas.
  if (hasPendingRequest(b.id)) return false;

  // Comprueba que el mensaje no esté vacío.
  if (message.trim().isEmpty) return false;

  // Solo permite solicitar la reactivación si el negocio fue rechazado o suspendido.
  if (b.status != BusinessStatus.rejected &&
      b.status != BusinessStatus.suspended) {
    return false;
  }

  // Registra la solicitud con el mensaje y la fecha.
  _requests.add(ReactivationRequest(
    id: _cloud ? b.id : _newId('q'),
    businessId: b.id,
    message: message.trim(),
    date: DateTime.now(),
  ));

  notifyListeners();

  // Guarda la solicitud en Firestore.
  _run(() => _db.collection('solicitudes').doc(b.id).set({
        'negocioId': b.id,
        'mensaje': message.trim(),
        'fecha': FieldValue.serverTimestamp(),
      }));

  return true;
}

  // ───────────── Categorías ─────────────
  int businessCountForCategory(String categoryId) =>
      _businesses.where((b) => b.categoryId == categoryId).length;

  void addCategory(String name, String description) {
    final id = _cloud ? _db.collection('categorias').doc().id : _newId('c');
    _categories.add(Category(
      id: id,
      name: name.trim(),
      description: description.trim(),
    ));
    notifyListeners();
    _run(() => _db.collection('categorias').doc(id).set({
          'nombre': name.trim(),
          'descripcion': description.trim(),
          'orden': DateTime.now().millisecondsSinceEpoch,
        }));
  }

  void editCategory(Category c, String name, String description) {
    c.name = name.trim();
    c.description = description.trim();
    notifyListeners();
    _run(() => _db.collection('categorias').doc(c.id).update({
          'nombre': c.name,
          'descripcion': c.description,
        }));
  }

  /// No elimina categorías con negocios asociados. Devuelve si se eliminó.
  bool deleteCategory(Category c) {
    if (businessCountForCategory(c.id) > 0) return false;
    _categories.remove(c);
    notifyListeners();
    _run(() => _db.collection('categorias').doc(c.id).delete());
    return true;
  }

  
// ───────────── Código QR ─────────────

// Genera el texto que tendrá el código QR.
// Une el prefijo con el identificador del negocio.
String qrCodeFor(Business b) => '$_qrPrefix${b.id}';

/// Devuelve el negocio del código o null si no es válido.
Business? businessFromQr(String code) {

  // Comprueba que el código comience con el prefijo de Mira Local.
  // Si no comienza así, devuelve null porque no es un código válido.
  if (!code.startsWith(_qrPrefix)) return null;

  // Quita el prefijo y utiliza el identificador restante
  // para buscar el negocio correspondiente.
  return businessById(code.substring(_qrPrefix.length));
}

// Registra cuando una persona escanea el código QR de un negocio.
void registerScan(Business b) {

  // Crea un nuevo registro de escaneo en la lista local.
  _scans.add(QrScan(
    id: _newId('s'),
    businessId: b.id,
    deviceId: deviceId,
    date: DateTime.now(),
  ));

  // Notifica a las pantallas que hubo un cambio en los datos.
  notifyListeners();

  // Guarda el escaneo en Firestore si se está utilizando el modo nube.
  _run(() async {
    await _db.collection('escaneos').add({
      'negocioId': b.id, // Identificador del negocio escaneado.
      'deviceId': deviceId, // Identificador del dispositivo.
      'fecha': FieldValue.serverTimestamp(), // Fecha y hora del servidor.
    });
  });
}

// Cuenta cuántos escaneos tiene un negocio.
int scanCount(String businessId) =>
    _scans.where((s) => s.businessId == businessId).length;

// Obtiene los cinco negocios con más escaneos.
List<MapEntry<Business, int>> mostScanned({int limit = 5}) {

  // Recorre todos los negocios y crea una relación
  // entre cada negocio y la cantidad de escaneos que tiene.
  final list = _businesses
      .map((b) => MapEntry(b, scanCount(b.id)))

      // Descarta los negocios que todavía no tienen escaneos.
      .where((e) => e.value > 0)
      .toList()

    // Ordena los negocios de mayor a menor cantidad de escaneos.
    ..sort((a, b) => b.value.compareTo(a.value));

  // Devuelve los primeros cinco resultados.
  return list.take(limit).toList();
}


  // ───────────── Estadísticas ─────────────
  int get totalBusinesses => _businesses.length;

  int countByStatus(BusinessStatus s) =>
      _businesses.where((b) => b.status == s).length;

  double get globalAverage {
    var total = 0;
    var count = 0;
    for (final b in _businesses) {
      for (final r in b.ratings) {
        total += r.stars;
        count++;
      }
    }
    return count == 0 ? 0 : total / count;
  }

  List<Business> topRated({int limit = 5}) {
    final list = _businesses.where((b) => b.ratingCount > 0).toList()
      ..sort((a, b) {
        final c = b.average.compareTo(a.average);
        return c != 0 ? c : b.ratingCount.compareTo(a.ratingCount);
      });
    return list.take(limit).toList();
  }

  List<MapEntry<Category, int>> categoriesRanking() {
    final list = _categories
        .map((c) => MapEntry(c, businessCountForCategory(c.id)))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }
}