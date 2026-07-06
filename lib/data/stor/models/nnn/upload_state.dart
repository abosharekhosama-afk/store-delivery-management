enum UploadState {
  /// بانتظار التنفيذ
  pending,

  /// يتم التنفيذ الآن
  processing,

  /// انتهى بنجاح
  completed,

  /// سيتم إعادة المحاولة
  retrying,

  /// فشل نهائياً
  failed,

  /// ألغاه المستخدم
  cancelled,
}

extension UploadStateExtension on UploadState {
  bool get isPending => this == UploadState.pending;

  bool get isProcessing => this == UploadState.processing;

  bool get isRetrying => this == UploadState.retrying;

  bool get isCompleted => this == UploadState.completed;

  bool get isFailed => this == UploadState.failed;

  bool get isCancelled => this == UploadState.cancelled;

  /// هل يسمح بتنفيذ هذه الخطة؟
  bool get canExecute =>
      this == UploadState.pending || this == UploadState.retrying;

  /// هل انتهت الخطة؟
  bool get isFinished =>
      this == UploadState.completed ||
      this == UploadState.failed ||
      this == UploadState.cancelled;

  /// الحالة التالية بعد بدء التنفيذ
  UploadState start() {
    return UploadState.processing;
  }

  /// عند النجاح
  UploadState complete() {
    return UploadState.completed;
  }

  /// عند انقطاع الشبكة
  UploadState retry() {
    return UploadState.retrying;
  }

  /// عند الفشل النهائي
  UploadState fail() {
    return UploadState.failed;
  }

  /// عند الإلغاء
  UploadState cancel() {
    return UploadState.cancelled;
  }
}

/*
enum UploadState {
  /// الخطة محفوظة وتنتظر التنفيذ
  pending,

  /// يتم تنفيذها حالياً
  processing,

  /// انتهت بنجاح
  completed,

  /// فشلت وسيتم إعادة المحاولة
  retrying,

  /// تجاوزت عدد المحاولات المسموح بها
  failed,

  /// ألغيت بواسطة المستخدم
  cancelled,
}

extension UploadStateExtension on UploadState {
  bool get isPending => this == UploadState.pending;

  bool get isProcessing => this == UploadState.processing;

  bool get isCompleted => this == UploadState.completed;

  bool get isRetrying => this == UploadState.retrying;

  bool get isFailed => this == UploadState.failed;

  bool get isCancelled => this == UploadState.cancelled;

  bool get canExecute =>
      this == UploadState.pending || this == UploadState.retrying;

  bool get isFinished =>
      this == UploadState.completed ||
      this == UploadState.failed ||
      this == UploadState.cancelled;
}*/
