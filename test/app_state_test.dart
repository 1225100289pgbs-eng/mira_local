import 'package:flutter_test/flutter_test.dart';
import 'package:mira_local/models/admin_alert.dart';
import 'package:mira_local/models/business.dart';
import 'package:mira_local/state/app_state.dart';

Business byName(AppState s, String name) =>
    s.businesses.firstWhere((b) => b.name == name);

void main() {
  group('Visibilidad', () {
    test('el cliente solo ve negocios activos y disponibles', () {
      final s = AppState.local();
      expect(s.visibleBusinesses.length, 3);
      expect(
        s.visibleBusinesses
            .every((b) => b.status == BusinessStatus.active && b.available),
        isTrue,
      );
    });

    test('el administrador ve todos los negocios', () {
      final s = AppState.local();
      expect(s.searchAll().length, 7);
      expect(s.searchAll(status: BusinessStatus.pending).length, 1);
    });
  });

  group('Moderación', () {
    test('suspender oculta el negocio y crea la notificación', () {
      final s = AppState.local();
      final b = byName(s, 'Dulces de la Abuela');
      s.suspend(b, 'Motivo de prueba');
      expect(b.visibleToClients, isFalse);
      final notice = s.noticeFor(b.id)!;
      expect(notice.status, BusinessStatus.suspended);
      expect(notice.reason, 'Motivo de prueba');
    });

    test('reactivar activa, marca disponible y limpia solicitud y aviso', () {
      final s = AppState.local();
      final b = byName(s, 'Lino del Sur');
      expect(s.hasPendingRequest(b.id), isTrue);
      s.reactivate(b);
      expect(b.status, BusinessStatus.active);
      expect(b.available, isTrue);
      expect(s.hasPendingRequest(b.id), isFalse);
      expect(s.noticeFor(b.id), isNull);
      expect(b.visibleToClients, isTrue);
    });
  });

  group('Solicitud de reactivación', () {
    test('no permite duplicados ni mensajes vacíos', () {
      final s = AppState.local();
      final b = byName(s, 'Feria Verde');
      expect(s.requestReactivation(b, '   '), isFalse);
      expect(s.requestReactivation(b, 'Ya completé la descripción'), isTrue);
      expect(s.requestReactivation(b, 'Otro intento'), isFalse);
      expect(s.pendingRequestsCount, 2);
    });
  });

  group('Categorías', () {
    test('no elimina categorías con negocios asociados', () {
      final s = AppState.local();
      final comida = s.categories.firstWhere((c) => c.id == 'comida');
      final otros = s.categories.firstWhere((c) => c.id == 'otros');
      expect(s.deleteCategory(comida), isFalse);
      expect(s.deleteCategory(otros), isTrue);
    });
  });

  group('Calificaciones', () {
    test('agregar una calificación actualiza cantidad y distribución', () {
      final s = AppState.local();
      final b = byName(s, 'Dulces de la Abuela');
      final before = b.ratingCount;
      s.addRating(b, 1, '');
      expect(b.ratingCount, before + 1);
      expect(b.distribution[0], 1);
    });
  });

  group('Código QR', () {
    test('el código abre el negocio correcto y cuenta escaneos', () {
      final s = AppState.local();
      final b = byName(s, 'Dulces de la Abuela');
      final code = s.qrCodeFor(b);
      expect(s.businessFromQr(code), same(b));
      expect(s.businessFromQr('otra cosa'), isNull);
      s.registerScan(b);
      s.registerScan(b);
      expect(s.scanCount(b.id), 2);
    });
  });

  group('Productos', () {
    test('el producto guarda su especificación', () {
      final s = AppState.local();
      final b = byName(s, 'Dulces de la Abuela');
      s.addProduct(b,
          name: 'Pastel de fresa',
          price: 200,
          photo: '',
          available: true,
          spec: '  20 cm, 8 porciones  ');
      final p = b.products.last;
      expect(p.spec, '20 cm, 8 porciones');
      s.updateProduct(p,
          name: p.name,
          price: p.price,
          photo: p.photo,
          available: true,
          spec: 'Sin gluten');
      expect(p.spec, 'Sin gluten');
    });
  });

  group('Avisos del administrador', () {
    test('incluyen negocios pendientes y solicitudes, y se resuelven solos', () {
      final s = AppState.local();
      expect(s.adminAlerts.length, 2);
      expect(
        s.adminAlerts.where((a) => a.type == AdminAlertType.newBusiness).length,
        1,
      );

      s.approve(byName(s, 'Taller Jacarandá'));
      expect(s.adminAlertCount, 1);

      s.reactivate(byName(s, 'Lino del Sur'));
      expect(s.adminAlertCount, 0);
    });
  });
}