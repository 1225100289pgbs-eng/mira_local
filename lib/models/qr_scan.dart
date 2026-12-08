// Representa un registro de un escaneo de código QR.
class QrScan {

  // Constructor de la clase.
  // Todos los datos son obligatorios.
  const QrScan({
    required this.id,
    required this.businessId,
    required this.deviceId,
    required this.date,
  });

  // Identificador único del registro.
  final String id;

  // Identificador del emprendimiento al que pertenece el QR.
  final String businessId;

  // Identificador generado para reconocer el dispositivo.
  final String deviceId;

  // Fecha y hora en que se realizó el escaneo.
  final DateTime date;
}