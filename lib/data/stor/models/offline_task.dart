
/*
class OfflineTask {
  final String id;
  final String type; // upload_product, update_order...
  final Map<String, dynamic> data;
  final DateTime createdAt;
  int retryCount;
  String status; // pending, processing, failed

  OfflineTask({
    required this.id,
    required this.type,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
    this.status = "pending",
  });

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "data": data,
    "createdAt": createdAt.toIso8601String(),
    "retryCount": retryCount,
    "status": status,
  };

  factory OfflineTask.fromJson(Map<String, dynamic> json) {
    return OfflineTask(
      id: json["id"],
      type: json["type"],
      data: Map<String, dynamic>.from(json["data"]),
      createdAt: DateTime.parse(json["createdAt"]),
      retryCount: json["retryCount"],
      status: json["status"],
    );
  }
}
*/