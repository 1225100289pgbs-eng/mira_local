/// Representa una solicitud que realiza el emprendedor para reactivar su negocio.
class ReactivationRequest {
  const ReactivationRequest({
    required this.id,
    required this.businessId,
    required this.message,
    required this.date,
  });

  // Identificador único de la solicitud.
  final String id;

  // Identificador del negocio que se desea reactivar.
  final String businessId;

  // Mensaje donde el emprendedor explica su solicitud.
  final String message;

  // Fecha en la que se realizó la solicitud.
  final DateTime date;
}