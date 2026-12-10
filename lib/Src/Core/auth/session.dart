class Session {
  const Session({required this.userId, this.displayName, this.companyId, this.companyName});
  final String userId;
  final String? displayName;
  final String? companyId;
  final String? companyName;

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        userId: json['userId']?.toString() ?? '',
        displayName: json['displayName']?.toString(),
        companyId: json['companyId']?.toString(),
        companyName: json['companyName']?.toString(),
      );
}
