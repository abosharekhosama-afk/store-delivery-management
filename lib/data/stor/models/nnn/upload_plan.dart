import 'sync_action_type.dart';

class UploadPlan {
  /// Unique id
  final String id;

  /// نوع العملية
  final SyncActionType type;

  /// البيانات الخام
  final Map<String, dynamic> payload;

  /// المرحلة الحالية
  final int stepIndex;

  /// حالة التنفيذ
  final String status;

  /// عدد المحاولات
  final int retryCount;

  /// الصورة الرئيسية
  final String? mainImagePath;

  /// الصور الإضافية
  final List<String> additionalImagePaths;

  /// صور الفاريشن
  final Map<String, String> variationImagePaths;

  /// الملفات الأخرى
  final List<String> documentPaths;

  final List<String> videoPaths;

  final List<String> otherFiles;

  /// روابط الملفات المرفوعة

  final Map<String, String> uploadedUrls;

  /// Hash Cache

  final Map<String, String> uploadedHashes;

  /// مؤشر الاستكمال

  final int currentImageIndex;

  final int currentVariationIndex;

  final int currentDocumentIndex;

  final int currentVideoIndex;

  final int currentOtherFileIndex;

  const UploadPlan({
    required this.id,
    required this.type,
    required this.payload,
    this.stepIndex = 0,
    this.status = "pending",
    this.retryCount = 0,
    this.mainImagePath,
    this.additionalImagePaths = const [],
    this.variationImagePaths = const {},
    this.documentPaths = const [],
    this.videoPaths = const [],
    this.otherFiles = const [],
    this.uploadedUrls = const {},
    this.uploadedHashes = const {},
    this.currentImageIndex = 0,
    this.currentVariationIndex = 0,
    this.currentDocumentIndex = 0,
    this.currentVideoIndex = 0,
    this.currentOtherFileIndex = 0,
  });

  UploadPlan copyWith({
    String? id,
    SyncActionType? type,
    Map<String, dynamic>? payload,
    int? stepIndex,
    String? status,
    int? retryCount,
    String? mainImagePath,
    List<String>? additionalImagePaths,
    Map<String, String>? variationImagePaths,
    List<String>? documentPaths,
    List<String>? videoPaths,
    List<String>? otherFiles,
    Map<String, String>? uploadedUrls,
    Map<String, String>? uploadedHashes,
    int? currentImageIndex,
    int? currentVariationIndex,
    int? currentDocumentIndex,
    int? currentVideoIndex,
    int? currentOtherFileIndex,
  }) {
    return UploadPlan(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      stepIndex: stepIndex ?? this.stepIndex,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      mainImagePath: mainImagePath ?? this.mainImagePath,
      additionalImagePaths: additionalImagePaths ?? this.additionalImagePaths,
      variationImagePaths: variationImagePaths ?? this.variationImagePaths,
      documentPaths: documentPaths ?? this.documentPaths,
      videoPaths: videoPaths ?? this.videoPaths,
      otherFiles: otherFiles ?? this.otherFiles,
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      uploadedHashes: uploadedHashes ?? this.uploadedHashes,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
      currentVariationIndex:
          currentVariationIndex ?? this.currentVariationIndex,
      currentDocumentIndex: currentDocumentIndex ?? this.currentDocumentIndex,
      currentVideoIndex: currentVideoIndex ?? this.currentVideoIndex,
      currentOtherFileIndex:
          currentOtherFileIndex ?? this.currentOtherFileIndex,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "type": type.name,
      "payload": payload,
      "stepIndex": stepIndex,
      "status": status,
      "retryCount": retryCount,
      "mainImagePath": mainImagePath,
      "additionalImagePaths": additionalImagePaths,
      "variationImagePaths": variationImagePaths,
      "documentPaths": documentPaths,
      "videoPaths": videoPaths,
      "otherFiles": otherFiles,
      "uploadedUrls": uploadedUrls,
      "uploadedHashes": uploadedHashes,
      "currentImageIndex": currentImageIndex,
      "currentVariationIndex": currentVariationIndex,
      "currentDocumentIndex": currentDocumentIndex,
      "currentVideoIndex": currentVideoIndex,
      "currentOtherFileIndex": currentOtherFileIndex,
    };
  }

  factory UploadPlan.fromJson(Map<String, dynamic> json) {
    return UploadPlan(
      id: json["id"],
      type: SyncActionType.values.firstWhere((e) => e.name == json["type"]),
      payload: Map<String, dynamic>.from(json["payload"]),
      stepIndex: json["stepIndex"] ?? 0,
      status: json["status"] ?? "pending",
      retryCount: json["retryCount"] ?? 0,
      mainImagePath: json["mainImagePath"],
      additionalImagePaths: List<String>.from(
        json["additionalImagePaths"] ?? [],
      ),
      variationImagePaths: Map<String, String>.from(
        json["variationImagePaths"] ?? {},
      ),
      documentPaths: List<String>.from(json["documentPaths"] ?? []),
      videoPaths: List<String>.from(json["videoPaths"] ?? []),
      otherFiles: List<String>.from(json["otherFiles"] ?? []),
      uploadedUrls: Map<String, String>.from(json["uploadedUrls"] ?? {}),
      uploadedHashes: Map<String, String>.from(json["uploadedHashes"] ?? {}),
      currentImageIndex: json["currentImageIndex"] ?? 0,
      currentVariationIndex: json["currentVariationIndex"] ?? 0,
      currentDocumentIndex: json["currentDocumentIndex"] ?? 0,
      currentVideoIndex: json["currentVideoIndex"] ?? 0,
      currentOtherFileIndex: json["currentOtherFileIndex"] ?? 0,
    );
  }
}






/*
class UploadPlan {
  /// معرف العملية
  final String id;

  /// نوع العملية
  final SyncActionType action;

  /// حالة العملية
  final UploadState state;

  /// المرحلة الحالية
  final UploadStep step;

  /// بيانات العملية
  final Map<String, dynamic> payload;

  /// الصورة الرئيسية
  final String? mainImagePath;

  /// الصور الإضافية
  final List<String> additionalImages;

  /// صور الفاريشن
  ///
  /// key = variationId
  /// value = localPath
  final Map<String, String> variationImages;

  /// الملفات المرفوعة
  ///
  /// key = localPath
  /// value = firebaseUrl
  final Map<String, String> uploadedUrls;

  /// Hash Cache
  ///
  /// key = hash
  /// value = firebaseUrl
  final Map<String, String> uploadedHashes;

  /// آخر صورة إضافية تم رفعها
  final int additionalIndex;

  /// آخر Variation تم رفعه
  final int variationIndex;

  /// عدد المحاولات
  final int retryCount;

  /// وقت إنشاء الخطة
  final DateTime createdAt;

  /// آخر تعديل
  final DateTime updatedAt;

  const UploadPlan({
    required this.id,
    required this.action,
    required this.payload,

    this.state = UploadState.pending,
    this.step = UploadStep.preparing,

    this.mainImagePath,

    this.additionalImages = const [],

    this.variationImages = const {},

    this.uploadedUrls = const {},

    this.uploadedHashes = const {},

    this.additionalIndex = 0,

    this.variationIndex = 0,

    this.retryCount = 0,

    required this.createdAt,

    required this.updatedAt,
  });

  UploadPlan copyWith({
    String? id,
    SyncActionType? action,
    UploadState? state,
    UploadStep? step,
    Map<String, dynamic>? payload,
    String? mainImagePath,
    List<String>? additionalImages,
    Map<String, String>? variationImages,
    Map<String, String>? uploadedUrls,
    Map<String, String>? uploadedHashes,
    int? additionalIndex,
    int? variationIndex,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UploadPlan(
      id: id ?? this.id,
      action: action ?? this.action,
      state: state ?? this.state,
      step: step ?? this.step,
      payload: payload ?? this.payload,
      mainImagePath: mainImagePath ?? this.mainImagePath,
      additionalImages: additionalImages ?? this.additionalImages,
      variationImages: variationImages ?? this.variationImages,
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      uploadedHashes: uploadedHashes ?? this.uploadedHashes,
      additionalIndex: additionalIndex ?? this.additionalIndex,
      variationIndex: variationIndex ?? this.variationIndex,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "action": action.name,
      "state": state.name,
      "step": step.name,
      "payload": payload,
      "mainImagePath": mainImagePath,
      "additionalImages": additionalImages,
      "variationImages": variationImages,
      "uploadedUrls": uploadedUrls,
      "uploadedHashes": uploadedHashes,
      "additionalIndex": additionalIndex,
      "variationIndex": variationIndex,
      "retryCount": retryCount,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  factory UploadPlan.fromJson(Map<String, dynamic> json) {
    return UploadPlan(
      id: json["id"],

      action: SyncActionType.values.firstWhere((e) => e.name == json["action"]),

      state: UploadState.values.firstWhere((e) => e.name == json["state"]),

      step: UploadStep.values.firstWhere((e) => e.name == json["step"]),

      payload: Map<String, dynamic>.from(json["payload"]),

      mainImagePath: json["mainImagePath"],

      additionalImages: List<String>.from(json["additionalImages"] ?? []),

      variationImages: Map<String, String>.from(json["variationImages"] ?? {}),

      uploadedUrls: Map<String, String>.from(json["uploadedUrls"] ?? {}),

      uploadedHashes: Map<String, String>.from(json["uploadedHashes"] ?? {}),

      additionalIndex: json["additionalIndex"] ?? 0,

      variationIndex: json["variationIndex"] ?? 0,

      retryCount: json["retryCount"] ?? 0,

      createdAt: DateTime.parse(json["createdAt"]),

      updatedAt: DateTime.parse(json["updatedAt"]),
    );
  }
}
*/


















/*class UploadPlan {
  final String id;
  final SyncActionType type;
  final Map<String, dynamic> payload;

  final int stepIndex;

  final String? mainImagePath;
  final List<String> additionalImagePaths;
  final Map<String, String> variationImagePaths;

  final Map<String, String> uploadedUrls;
  final Map<String, String> uploadedHashes;

  final int currentImageIndex;
  final int currentVariationIndex;

  final int retryCount;
  final String status;

  const UploadPlan({
    required this.id,
    required this.type,
    required this.payload,
    this.stepIndex = 0,
    this.mainImagePath,
    this.additionalImagePaths = const [],
    this.variationImagePaths = const {},
    this.uploadedUrls = const {},
    this.uploadedHashes = const {},
    this.currentImageIndex = 0,
    this.currentVariationIndex = 0,
    this.retryCount = 0,
    this.status = "pending",
  });

  UploadPlan copyWith({
    String? id,
    SyncActionType? type,
    Map<String, dynamic>? payload,
    int? stepIndex,
    String? mainImagePath,
    List<String>? additionalImagePaths,
    Map<String, String>? variationImagePaths,
    Map<String, String>? uploadedUrls,
    Map<String, String>? uploadedHashes,
    int? currentImageIndex,
    int? currentVariationIndex,
    int? retryCount,
    String? status,
  }) {
    return UploadPlan(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      stepIndex: stepIndex ?? this.stepIndex,
      mainImagePath: mainImagePath ?? this.mainImagePath,
      additionalImagePaths: additionalImagePaths ?? this.additionalImagePaths,
      variationImagePaths: variationImagePaths ?? this.variationImagePaths,
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      uploadedHashes: uploadedHashes ?? this.uploadedHashes,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
      currentVariationIndex:
          currentVariationIndex ?? this.currentVariationIndex,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type.name,
    "payload": payload,
    "stepIndex": stepIndex,
    "mainImagePath": mainImagePath,
    "additionalImagePaths": additionalImagePaths,
    "variationImagePaths": variationImagePaths,
    "uploadedUrls": uploadedUrls,
    "uploadedHashes": uploadedHashes,
    "currentImageIndex": currentImageIndex,
    "currentVariationIndex": currentVariationIndex,
    "retryCount": retryCount,
    "status": status,
  };

  factory UploadPlan.fromJson(Map<String, dynamic> json) {
    return UploadPlan(
      id: json["id"],
      type: SyncActionType.values.firstWhere((e) => e.name == json["type"]),
      payload: Map<String, dynamic>.from(json["payload"]),

      stepIndex: json["stepIndex"] ?? 0,
      mainImagePath: json["mainImagePath"],

      additionalImagePaths: List<String>.from(
        json["additionalImagePaths"] ?? [],
      ),

      variationImagePaths: Map<String, String>.from(
        json["variationImagePaths"] ?? {},
      ),

      uploadedUrls: Map<String, String>.from(json["uploadedUrls"] ?? {}),
      uploadedHashes: Map<String, String>.from(json["uploadedHashes"] ?? {}),

      currentImageIndex: json["currentImageIndex"] ?? 0,
      currentVariationIndex: json["currentVariationIndex"] ?? 0,
      retryCount: json["retryCount"] ?? 0,
      status: json["status"] ?? "pending",
    );
  }
}*/


/*
class UploadPlan {
  /// معرف الخطة
  final String id;

  /// نوع العملية
  final SyncActionType type;

  /// بيانات العملية (Product / Category / ...)
  final Map<String, dynamic> payload;

  /// المرحلة الحالية
  ///
  /// 0 = Main Image
  /// 1 = Additional Images
  /// 2 = Variation Images
  /// 3 = Firestore
  /// 4 = Finished
  final int stepIndex;

  /// الصورة الرئيسية
  final String? mainImagePath;

  /// الصور الإضافية
  final List<String> additionalImagePaths;

  /// صور التنوعات
  ///
  /// key = VariationId
  /// value = Local Path
  final Map<String, String> variationImagePaths;

  /// روابط الصور التي تم رفعها
  ///
  /// key = Local Path
  /// value = Firebase Url
  final Map<String, String> uploadedUrls;

  /// الصور التي تم رفعها (Hash)
  ///
  /// تمنع رفع الصورة مرتين
  final Map<String, String> uploadedHashes;

  /// مؤشر الصورة الحالية
  ///
  /// يستخدم لاستكمال رفع الصور من آخر صورة
  final int currentImageIndex;

  /// مؤشر الفاريشن الحالي
  final int currentVariationIndex;

  /// عدد المحاولات
  final int retryCount;

  /// pending
  /// processing
  /// failed
  /// completed
  final String status;

  const UploadPlan({
    required this.id,
    required this.type,
    required this.payload,
    this.stepIndex = 0,
    this.mainImagePath,
    this.additionalImagePaths = const [],
    this.variationImagePaths = const {},
    this.uploadedUrls = const {},
    this.uploadedHashes = const {},
    this.currentImageIndex = 0,
    this.currentVariationIndex = 0,
    this.retryCount = 0,
    this.status = "pending",
  });

  UploadPlan copyWith({
    String? id,
    SyncActionType? type,
    Map<String, dynamic>? payload,
    int? stepIndex,
    String? mainImagePath,
    List<String>? additionalImagePaths,
    Map<String, String>? variationImagePaths,
    Map<String, String>? uploadedUrls,
    Map<String, String>? uploadedHashes,
    int? currentImageIndex,
    int? currentVariationIndex,
    int? retryCount,
    String? status,
  }) {
    return UploadPlan(
      id: id ?? this.id,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      stepIndex: stepIndex ?? this.stepIndex,
      mainImagePath: mainImagePath ?? this.mainImagePath,
      additionalImagePaths: additionalImagePaths ?? this.additionalImagePaths,
      variationImagePaths: variationImagePaths ?? this.variationImagePaths,
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      uploadedHashes: uploadedHashes ?? this.uploadedHashes,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
      currentVariationIndex:
          currentVariationIndex ?? this.currentVariationIndex,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "type": type.name,
      "payload": payload,
      "stepIndex": stepIndex,
      "mainImagePath": mainImagePath,
      "additionalImagePaths": additionalImagePaths,
      "variationImagePaths": variationImagePaths,
      "uploadedUrls": uploadedUrls,
      "uploadedHashes": uploadedHashes,
      "currentImageIndex": currentImageIndex,
      "currentVariationIndex": currentVariationIndex,
      "retryCount": retryCount,
      "status": status,
    };
  }

  factory UploadPlan.fromJson(Map<String, dynamic> json) {
    return UploadPlan(
      id: json["id"],
      type: SyncActionType.values.firstWhere((e) => e.name == json["type"]),
      payload: Map<String, dynamic>.from(json["payload"]),

      stepIndex: json["stepIndex"] ?? 0,

      mainImagePath: json["mainImagePath"],

      additionalImagePaths: List<String>.from(
        json["additionalImagePaths"] ?? [],
      ),

      variationImagePaths: Map<String, String>.from(
        json["variationImagePaths"] ?? {},
      ),

      uploadedUrls: Map<String, String>.from(json["uploadedUrls"] ?? {}),

      uploadedHashes: Map<String, String>.from(json["uploadedHashes"] ?? {}),

      currentImageIndex: json["currentImageIndex"] ?? 0,

      currentVariationIndex: json["currentVariationIndex"] ?? 0,

      retryCount: json["retryCount"] ?? 0,

      status: json["status"] ?? "pending",
    );
  }
}
*/