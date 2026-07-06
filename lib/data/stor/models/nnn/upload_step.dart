enum UploadStep {
  /// تجهيز البيانات
  preparing,

  /// الصورة الرئيسية
  uploadMainImage,

  /// الصور الإضافية
  uploadAdditionalImages,

  /// صور الفاريشن
  uploadVariationImages,

  /// ملفات إضافية
  uploadFiles,

  /// فيديوهات
  uploadVideos,

  /// حفظ Firestore
  saveFirestore,

  /// تنظيف الملفات المؤقتة
  cleanup,

  /// انتهى
  completed,
}

extension UploadStepExtension on UploadStep {
  bool get isPreparing => this == UploadStep.preparing;

  bool get isUploading =>
      this == UploadStep.uploadMainImage ||
      this == UploadStep.uploadAdditionalImages ||
      this == UploadStep.uploadVariationImages ||
      this == UploadStep.uploadFiles ||
      this == UploadStep.uploadVideos;

  bool get isFirestore => this == UploadStep.saveFirestore;

  bool get isCleanup => this == UploadStep.cleanup;

  bool get isCompleted => this == UploadStep.completed;

  bool get requiresUpload {
    switch (this) {
      case UploadStep.uploadMainImage:
      case UploadStep.uploadAdditionalImages:
      case UploadStep.uploadVariationImages:
      case UploadStep.uploadFiles:
      case UploadStep.uploadVideos:
        return true;

      default:
        return false;
    }
  }

  UploadStep next() {
    switch (this) {
      case UploadStep.preparing:
        return UploadStep.uploadMainImage;

      case UploadStep.uploadMainImage:
        return UploadStep.uploadAdditionalImages;

      case UploadStep.uploadAdditionalImages:
        return UploadStep.uploadVariationImages;

      case UploadStep.uploadVariationImages:
        return UploadStep.uploadFiles;

      case UploadStep.uploadFiles:
        return UploadStep.uploadVideos;

      case UploadStep.uploadVideos:
        return UploadStep.saveFirestore;

      case UploadStep.saveFirestore:
        return UploadStep.cleanup;

      case UploadStep.cleanup:
        return UploadStep.completed;

      case UploadStep.completed:
        return UploadStep.completed;
    }
  }
}

/*
enum UploadStep {
  preparing,

  uploadMainImage,

  uploadAdditionalImages,

  uploadVariationImages,

  uploadDocuments,

  uploadVideos,

  uploadOtherFiles,

  saveFirestore,

  cleanup,

  completed,
}

extension UploadStepExtension on UploadStep {
  bool get isCompleted => this == UploadStep.completed;

  bool get isCleanup => this == UploadStep.cleanup;

  bool get isFirestore => this == UploadStep.saveFirestore;

  bool get isUploading =>
      this == UploadStep.uploadMainImage ||
      this == UploadStep.uploadAdditionalImages ||
      this == UploadStep.uploadVariationImages ||
      this == UploadStep.uploadDocuments ||
      this == UploadStep.uploadVideos ||
      this == UploadStep.uploadOtherFiles;
}*/
