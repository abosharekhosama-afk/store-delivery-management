import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:stors_admin_panel/data/abstract/sync_action_type.dart';
import 'package:stors_admin_panel/data/stor/controller/product/product_image_controller.dart';
import 'package:stors_admin_panel/data/stor/models/offline_queue.dart';
import 'package:stors_admin_panel/data/stor/models/product_model.dart';
import 'package:stors_admin_panel/data/stor/models/upload_plan.dart';
import 'package:stors_admin_panel/utils/helpers/cloud_helper_functions_mobile.dart';
import 'package:stors_admin_panel/utils/helpers/network_manager.dart';

class SyncManager extends GetxController {
  static SyncManager get instance => Get.find();

  final RxBool isSyncing = false.obs;

  @override
  void onInit() {
    super.onInit();

    ever(NetworkManager.instance.isConnected, (connected) {
      if (connected == true) {
        syncPendingTasks();
      }
    });
  }

  /// إضافة Plan
  Future<void> addPlan(UploadPlan plan) async {
    await OfflineQueue.addPlan(plan);
  }

  /// تشغيل المزامنة
  Future<void> syncPendingTasks() async {
    if (isSyncing.value) return;

    isSyncing.value = true;

    final plans = await OfflineQueue.getPlans();

    for (final plan in plans) {
      try {
        await _executePlan(plan);

        await OfflineQueue.removePlan(plan.id);
      } catch (e) {
        final updatedPlan = plan.copyWith(retryCount: plan.retryCount + 1);
        await OfflineQueue.updatePlan(updatedPlan);

        final updated = UploadPlan(
          id: plan.id,
          type: plan.type,
          payload: plan.payload,
          stepIndex: plan.stepIndex,
          localImagePaths: plan.localImagePaths,
          uploadedUrls: plan.uploadedUrls,
          retryCount: plan.retryCount,
          status: plan.retryCount > 3 ? "failed" : "pending",
        );

        await OfflineQueue.updatePlan(updated);
      }
    }

    isSyncing.value = false;
  }

  /// تنفيذ خطة الرفع (Resume Engine)
  Future<void> _executePlan(UploadPlan plan) async {
    switch (plan.type) {
      case SyncActionType.uploadProduct:
        await _uploadProduct(plan);
        break;

      default:
        throw Exception("Unknown type");
    }
  }

  Future<void> _uploadProduct(UploadPlan plan) async {
    final product = ProductModel.fromJson(plan.payload);

    final imageController = ProductImageController.instance;

    // STEP 0: Main Image
    if (plan.stepIndex <= 0) {
      final mainBytes = await _getFile(plan.localImagePaths.first);

      final url = await TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: mainBytes,
        imageName: "${product.id}_main.jpg",
      );

      product.thumbnail = url;
      plan.uploadedUrls.add(url);
      final updatedPlan = plan.copyWith(stepIndex: 1);
      await OfflineQueue.updatePlan(updatedPlan);
    }

    // STEP 1: Additional Images
    if (plan.stepIndex <= 1) {
      for (final path in plan.localImagePaths.skip(1)) {
        final bytes = await _getFile(path);

        final url = await TCloudHelperFunctions.uploadImageData(
          path: "Products/Images",
          imageData: bytes,
          imageName: "${product.id}_extra.jpg",
        );

        plan.uploadedUrls.add(url);
      }

      final updatedPlan = plan.copyWith(stepIndex: 2);
      await OfflineQueue.updatePlan(updatedPlan);
    }

    // STEP 2: Firestore Save
    if (plan.stepIndex <= 2) {
      await FirebaseFirestore.instance
          .collection("Products")
          .doc(product.id)
          .set(product.toJson());

      final updatedPlan = plan.copyWith(stepIndex: 3);
      await OfflineQueue.updatePlan(updatedPlan);
    }
  }

  Future<Uint8List> _getFile(String path) async {
    return await File(path).readAsBytes();
  }
}
