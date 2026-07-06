import 'package:get/get.dart';

class UploadThrottle {
  static final RxInt activeUploads = 0.obs;

  static const int maxUploads = 3;

  static Future<void> wait() async {
    while (activeUploads.value >= maxUploads) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  static void start() => activeUploads.value++;
  static void end() => activeUploads.value--;
}
