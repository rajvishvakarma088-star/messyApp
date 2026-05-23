class MenuModel {
  final String date; // "YYYY-MM-DD"
  final List<String> morningItems;
  final List<String> eveningItems;
  final String morningLabel;
  final String eveningLabel;
  final String eveningTime;
  final String createdBy;

  MenuModel({
    required this.date,
    required this.morningItems,
    required this.eveningItems,
    required this.morningLabel,
    required this.eveningLabel,
    required this.eveningTime,
    required this.createdBy,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json, String documentId) {
    return MenuModel(
      date: documentId,
      morningItems: List<String>.from(json['morningItems'] ?? []),
      eveningItems: List<String>.from(json['eveningItems'] ?? []),
      morningLabel: json['morningLabel'] ?? '',
      eveningLabel: json['eveningLabel'] ?? '',
      eveningTime: json['eveningTime'] ?? '8:00 PM',
      createdBy: json['createdBy'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'morningItems': morningItems,
      'eveningItems': eveningItems,
      'morningLabel': morningLabel,
      'eveningLabel': eveningLabel,
      'eveningTime': eveningTime,
      'createdBy': createdBy,
    };
  }
}
