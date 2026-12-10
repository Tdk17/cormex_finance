class DashboardSummary {
  const DashboardSummary({required this.receivedCents, required this.upcomingAppointments, required this.asOf});
  final int receivedCents;
  final int upcomingAppointments;
  final DateTime asOf;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) => DashboardSummary(
        receivedCents: (json['receivedCents'] as num?)?.toInt() ?? 0,
        upcomingAppointments: (json['upcomingAppointments'] as num?)?.toInt() ?? 0,
        asOf: DateTime.tryParse(json['asOf']?.toString() ?? '') ?? DateTime.now(),
      );
}
