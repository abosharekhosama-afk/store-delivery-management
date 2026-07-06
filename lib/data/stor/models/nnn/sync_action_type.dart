enum SyncActionType {
  // =========================
  // Products
  // =========================
  uploadProduct,
  updateProduct,
  deleteProduct,

  // =========================
  // Categories
  // =========================
  uploadCategory,
  updateCategory,
  deleteCategory,

  // =========================
  // Brands
  // =========================
  uploadBrand,
  updateBrand,
  deleteBrand,

  // =========================
  // Banners
  // =========================
  uploadBanner,
  updateBanner,
  deleteBanner,

  // =========================
  // Orders
  // =========================
  createOrder,
  updateOrder,
  cancelOrder,

  // =========================
  // Users
  // =========================
  createUser,
  updateUser,
  deleteUser,

  // =========================
  // Generic Files
  // =========================
  uploadFile,
  deleteFile,
}

extension SyncActionTypeExtension on SyncActionType {
  bool get isUpload =>
      this == SyncActionType.uploadProduct ||
      this == SyncActionType.uploadCategory ||
      this == SyncActionType.uploadBrand ||
      this == SyncActionType.uploadBanner ||
      this == SyncActionType.uploadFile;

  bool get isUpdate =>
      this == SyncActionType.updateProduct ||
      this == SyncActionType.updateCategory ||
      this == SyncActionType.updateBrand ||
      this == SyncActionType.updateBanner ||
      this == SyncActionType.updateOrder ||
      this == SyncActionType.updateUser;

  bool get isDelete =>
      this == SyncActionType.deleteProduct ||
      this == SyncActionType.deleteCategory ||
      this == SyncActionType.deleteBrand ||
      this == SyncActionType.deleteBanner ||
      this == SyncActionType.deleteUser ||
      this == SyncActionType.deleteFile;

  bool get needsFirestore => !isDelete;

  bool get needsFileUpload {
    switch (this) {
      case SyncActionType.uploadProduct:
      case SyncActionType.updateProduct:
      case SyncActionType.uploadBanner:
      case SyncActionType.updateBanner:
      case SyncActionType.uploadBrand:
      case SyncActionType.updateBrand:
      case SyncActionType.uploadCategory:
      case SyncActionType.updateCategory:
      case SyncActionType.uploadFile:
        return true;

      default:
        return false;
    }
  }
}

enum SyncErrorType {
  /// لا يوجد اتصال
  network,

  /// انتهت المهلة
  timeout,

  /// مشكلة من Firebase أو الخادم
  server,

  /// الملف المحلي غير موجود
  fileMissing,

  /// رفض صلاحيات
  permissionDenied,

  /// انتهت صلاحية تسجيل الدخول
  unauthorized,

  /// البيانات غير صحيحة
  invalidData,

  /// العملية ألغيت
  cancelled,

  /// خطأ غير معروف
  unknown,
}

extension SyncErrorTypeExtension on SyncErrorType {
  bool get shouldRetry {
    switch (this) {
      case SyncErrorType.network:
      case SyncErrorType.timeout:
      case SyncErrorType.server:
        return true;

      default:
        return false;
    }
  }

  bool get isFatal {
    switch (this) {
      case SyncErrorType.fileMissing:
      case SyncErrorType.permissionDenied:
      case SyncErrorType.invalidData:
      case SyncErrorType.unauthorized:
        return true;

      default:
        return false;
    }
  }

  String get message {
    switch (this) {
      case SyncErrorType.network:
        return "لا يوجد اتصال بالإنترنت";

      case SyncErrorType.timeout:
        return "انتهت مهلة الاتصال";

      case SyncErrorType.server:
        return "حدث خطأ في الخادم";

      case SyncErrorType.fileMissing:
        return "الملف غير موجود";

      case SyncErrorType.permissionDenied:
        return "ليس لديك صلاحية";

      case SyncErrorType.unauthorized:
        return "انتهت صلاحية تسجيل الدخول";

      case SyncErrorType.invalidData:
        return "البيانات غير صالحة";

      case SyncErrorType.cancelled:
        return "تم إلغاء العملية";

      case SyncErrorType.unknown:
        return "خطأ غير معروف";
    }
  }
}


/*
enum SyncActionType {
  // Products
  uploadProduct,
  updateProduct,
  deleteProduct,

  // Categories
  uploadCategory,
  updateCategory,
  deleteCategory,

  // Brands
  uploadBrand,
  updateBrand,
  deleteBrand,

  // Banners
  uploadBanner,
  updateBanner,
  deleteBanner,

  // Orders
  createOrder,
  updateOrder,
  cancelOrder,

  // Users
  createUser,
  updateUser,
  deleteUser,

  // Generic Files
  uploadFile,
  deleteFile,
}

enum SyncErrorType { network, server, timeout, fileMissing, unknown }
*/