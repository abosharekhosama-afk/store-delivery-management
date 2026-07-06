class VariationUploadData {
  final String variationId;

  /// المسار الفعلي للصورة على الجهاز (المصدر الأساسي للرفع)
  final String? imagePath;

  /// بصمة الصورة لمنع التكرار
  final String? imageHash;

  /// رابط بعد الرفع (اختياري)
  final String? uploadedUrl;

  const VariationUploadData({
    required this.variationId,
    this.imagePath,
    this.imageHash,
    this.uploadedUrl,
  });

  VariationUploadData copyWith({
    String? variationId,
    String? imagePath,
    String? imageHash,
    String? uploadedUrl,
  }) {
    return VariationUploadData(
      variationId: variationId ?? this.variationId,
      imagePath: imagePath ?? this.imagePath,
      imageHash: imageHash ?? this.imageHash,
      uploadedUrl: uploadedUrl ?? this.uploadedUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "variationId": variationId,
      "imagePath": imagePath,
      "imageHash": imageHash,
      "uploadedUrl": uploadedUrl,
    };
  }

  factory VariationUploadData.fromJson(Map<String, dynamic> json) {
    return VariationUploadData(
      variationId: json["variationId"],
      imagePath: json["imagePath"],
      imageHash: json["imageHash"],
      uploadedUrl: json["uploadedUrl"],
    );
  }
}
