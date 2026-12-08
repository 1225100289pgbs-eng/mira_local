import 'business.dart';

/// Representa el aviso que recibe el emprendedor cuando su negocio
/// es rechazado o suspendido por moderación.
class ModerationNotice {
  const ModerationNotice({
    required this.id,
    required this.businessId,
    required this.status,
    required this.reason,
    required this.date,
  });

  // Identificador único del aviso.
  final String id;

  // Identificador del emprendimiento al que pertenece el aviso.
  final String businessId;

  // Estado de moderación del negocio, por ejemplo, rechazado o suspendido.
  final BusinessStatus status;

  // Explicación del motivo por el que se tomó esa decisión.
  final String reason;

  // Fecha en la que se generó el aviso.
  final DateTime date;
}