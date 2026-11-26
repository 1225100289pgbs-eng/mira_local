class QrScan {
  const QrScan({
    required this.id,
    required this.businessId,
    required this.deviceId,
    required this.date,
  });

  final String id;
  final String businessId;
  final String deviceId;
  final DateTime date;
}