// Tipos de avisos que puede recibir el administrador.
enum AdminAlertType {
  newBusiness, // Cuando se registra un nuevo emprendimiento.
  reactivationRequest, // Cuando se solicita reactivar un negocio.
}

/// Representa un aviso para el administrador generado a partir de información pendiente.
class AdminAlert {
  const AdminAlert({
    required this.type,
    required this.businessId,
    required this.title,
    required this.detail,
    required this.date,
  });

  // Indica qué tipo de aviso se está mostrando.
  final AdminAlertType type;

  // Identificador del emprendimiento relacionado con el aviso.
  final String businessId;

  // Título principal del aviso.
  final String title;

  // Información adicional sobre lo que necesita atención.
  final String detail;

  // Fecha relacionada con el aviso; puede ser nula si no está disponible.
  final DateTime? date;
}