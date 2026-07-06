import 'package:stors_admin_panel/data/abstract/sync_action_type.dart';

class UploadPlan {
  final String id;

  final SyncActionType type;

  final Map<String, dynamic> payload;

  // 👇 مراحل التنفيذ (مهم جداً للـ resume)
  final int stepIndex;

  final List<String> localImagePaths;
  final List<String> uploadedUrls;

  final int retryCount;
  final String status; // pending, processing, failed, done

  UploadPlan({
    required this.id,
    required this.type,
    required this.payload,
    this.stepIndex = 0,
    this.localImagePaths = const [],
    this.uploadedUrls = const [],
    this.retryCount = 0,
    this.status = "pending",
  });

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type.name,
    "payload": payload,
    "stepIndex": stepIndex,
    "localImagePaths": localImagePaths,
    "uploadedUrls": uploadedUrls,
    "retryCount": retryCount,
    "status": status,
  };

  factory UploadPlan.fromJson(Map<String, dynamic> json) {
    return UploadPlan(
      id: json["id"],
      type: SyncActionType.values.firstWhere((e) => e.name == json["type"]),
      payload: Map<String, dynamic>.from(json["payload"]),
      stepIndex: json["stepIndex"] ?? 0,
      localImagePaths: List<String>.from(json["localImagePaths"] ?? []),
      uploadedUrls: List<String>.from(json["uploadedUrls"] ?? []),
      retryCount: json["retryCount"] ?? 0,
      status: json["status"] ?? "pending",
    );
  }
  UploadPlan copyWith({
    String? id,
    SyncActionType? type,
    Map<String, dynamic>? payload,
    int? stepIndex,
    List<String>? localImagePaths,
    List<String>? uploadedUrls,
    int? retryCount,
    String? status,
  }) {
    return UploadPlan(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      stepIndex: stepIndex ?? this.stepIndex,
      localImagePaths: localImagePaths ?? this.localImagePaths,
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
    );
  }
}
