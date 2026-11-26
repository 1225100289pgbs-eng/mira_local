enum AdminAlertType { newBusiness, reactivationRequest }

/// Aviso para el administrador, calculado a partir de los datos pendientes.
class AdminAlert {
  const AdminAlert({
    required this.type,
    required this.businessId,
    required this.title,
    required this.detail,
    required this.date,
  });

  final AdminAlertType type;
  final String businessId;
  final String title;
  final String detail;
  final DateTime? date;
}