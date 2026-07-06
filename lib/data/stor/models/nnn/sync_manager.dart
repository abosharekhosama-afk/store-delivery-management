import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:stors_admin_panel/data/reposity/images/uploaded_image_repository.dart';
import 'package:stors_admin_panel/data/stor/models/nnn/offline_queue.dart';
import 'package:stors_admin_panel/data/stor/models/nnn/sync_action_type.dart';
import 'package:stors_admin_panel/data/stor/models/nnn/upload_plan.dart';
import 'package:stors_admin_panel/data/stor/models/nnn/upload_state.dart';
import 'package:stors_admin_panel/data/stor/models/nnn/upload_step.dart';
import 'package:stors_admin_panel/data/stor/models/nnn/upload_worker.dart';
import 'package:stors_admin_panel/utils/helpers/cloud_helper_functions_mobile.dart';
import 'package:stors_admin_panel/utils/helpers/smart_compression_cache.dart';

class SyncManager extends GetxController {
  static SyncManager get instance => Get.find();

  final RxBool _isRunning = false.obs;
  final UploadWorker _worker = UploadWorker(maxParallel: 3);
  final UploadedImageRepository _imageRepository =
      UploadedImageRepository.instance;

  // =========================
  // START ENGINE
  // =========================
  Future<void> start() async {
    if (_isRunning.value) return;

    _isRunning.value = true;

    while (true) {
      final plan = await OfflineQueue.nextPendingPlan();

      if (plan == null) {
        _isRunning.value = false;
        break;
      }

      await _processPlan(plan);
    }
  }

  // =========================
  // PROCESS PLAN
  // =========================
  Future<void> _processPlan(UploadPlan plan) async {
    try {
      await OfflineQueue.updatePlan(
        plan.copyWith(status: UploadState.processing.name),
      );

      UploadStep step = UploadStep.values[plan.stepIndex];

      while (step != UploadStep.completed) {
        plan = await _executeStep(plan, step);
        await _safeCommit(plan);

        step = step.next();
        plan = plan.copyWith(stepIndex: step.index);
      }

      await OfflineQueue.updatePlan(
        plan.copyWith(status: UploadState.completed.name),
      );
    } catch (e) {
      await _handleError(plan, e);
    }
  }

  // =========================
  // STEP EXECUTOR
  // =========================
  Future<UploadPlan> _executeStep(UploadPlan plan, UploadStep step) async {
    switch (step) {
      case UploadStep.preparing:
        return plan;

      case UploadStep.uploadMainImage:
        return await _uploadMainImage(plan);

      case UploadStep.uploadAdditionalImages:
        return await _uploadAdditionalImages(plan);

      case UploadStep.uploadVariationImages:
        return await _uploadVariationImages(plan);

      case UploadStep.saveFirestore:
        return await _uploadFirestore(plan);

      case UploadStep.cleanup:
        return plan;

      case UploadStep.completed:
        return plan;
      case UploadStep.uploadFiles:
        // TODO: Handle this case.
        throw UnimplementedError();
      case UploadStep.uploadVideos:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  // =========================
  // MAIN IMAGE
  // =========================
  Future<UploadPlan> _uploadMainImage(UploadPlan plan) async {
    if (plan.mainImagePath == null || plan.mainImagePath!.isEmpty) {
      return plan;
    }

    final bytes = await _safeReadFile(plan.mainImagePath!);

    /*
    final compressed = await SmartCompressionCache.smartCompressImage(
      bytes,
      _generateHash(bytes),
    );

    final url = await _safeUpload(() async {
      return await TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: compressed,
        imageName: "${plan.id}_main.jpg",
      );
    });*/

    final url = await _uploadImageIfNeeded(
      bytes: bytes,
      imageName: "${plan.id}_main.jpg",
      folder: "Products/Images",
    );

    final updated = Map<String, String>.from(plan.uploadedUrls);
    updated[plan.mainImagePath!] = url;

    return plan.copyWith(uploadedUrls: updated);
  }

  // =========================
  // ADDITIONAL IMAGES (PARALLEL)
  // =========================
  Future<UploadPlan> _uploadAdditionalImages(UploadPlan plan) async {
    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final tasks = plan.additionalImagePaths.map((path) {
      return _worker.run(() async {
        if (uploaded.containsKey(path)) return;

        final bytes = await _safeReadFile(path);
        /*
        final hash = _generateHash(bytes);

        final compressed = await SmartCompressionCache.smartCompressImage(
          bytes,
          hash,
        );

        final url = await _safeUpload(() async {
          return await TCloudHelperFunctions.uploadImageData(
            path: "Products/Images",
            imageData: compressed,
            imageName:
                "${plan.id}_${DateTime.now().millisecondsSinceEpoch}.jpg",
          );
        });*/
        final url = await _uploadImageIfNeeded(
          bytes: bytes,
          imageName: "${plan.id}_${DateTime.now().millisecondsSinceEpoch}.jpg",
          folder: "Products/Images",
        );

        uploaded[path] = url;
      });
    }).toList();

    await Future.wait(tasks);

    return plan.copyWith(uploadedUrls: uploaded);
  }

  // =========================
  // VARIATION IMAGES
  // =========================
  Future<UploadPlan> _uploadVariationImages(UploadPlan plan) async {
    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final tasks = plan.variationImagePaths.entries.map((entry) {
      return _worker.run(() async {
        final path = entry.value;

        final bytes = await _safeReadFile(path);
        //final hash = _generateHash(bytes);

        /*final compressed = await SmartCompressionCache.smartCompressImage(
          bytes,
          hash,
        );

        final url = await _safeUpload(() async {
          return await TCloudHelperFunctions.uploadImageData(
            path: "Products/Variations",
            imageData: compressed,
            imageName: "${plan.id}_var_${entry.key}.jpg",
          );
        });*/

        final url = await _uploadImageIfNeeded(
          bytes: bytes,
          imageName: "${plan.id}_var_${entry.key}.jpg",
          folder: "Products/Variations",
        );

        uploaded["var_${entry.key}"] = url;
      });
    }).toList();

    await Future.wait(tasks);

    return plan.copyWith(uploadedUrls: uploaded);
  }

  // =========================
  // FIRESTORE
  // =========================
  Future<UploadPlan> _uploadFirestore(UploadPlan plan) async {
    final data = plan.payload;
    data["uploadedUrls"] = plan.uploadedUrls;

    await _safeUpload(() async {
      await FirebaseFirestore.instance
          .collection("Products")
          .doc(plan.id)
          .set(data);
    });

    return plan;
  }

  // =========================
  // SAFE COMMIT
  // =========================
  Future<void> _safeCommit(UploadPlan plan) async {
    final latest = await OfflineQueue.getPlan(plan.id);

    if (latest == null) return;
    if (latest.stepIndex > plan.stepIndex) return;

    await OfflineQueue.updatePlan(plan);
  }

  // =========================
  // FILE READ
  // =========================
  Future<Uint8List> _safeReadFile(String path) async {
    final file = File(path);

    if (!await file.exists()) {
      throw Exception("File missing: $path");
    }

    return await file.readAsBytes();
  }

  // =========================
  // SAFE UPLOAD + RETRY
  // =========================
  Future<T> _safeUpload<T>(Future<T> Function() action) async {
    return await _retry(action);
  }

  Future<T> _retry<T>(Future<T> Function() action, {int maxRetries = 3}) async {
    int attempt = 0;

    while (true) {
      try {
        return await action();
      } catch (e) {
        attempt++;

        final type = _classifyError(e);

        if (attempt >= maxRetries) rethrow;
        if (type == SyncErrorType.fileMissing) rethrow;

        await Future.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
  }

  // =========================
  // ERROR HANDLING
  // =========================
  Future<void> _handleError(UploadPlan plan, dynamic e) async {
    final type = _classifyError(e);

    if (type.shouldRetry) {
      await OfflineQueue.updatePlan(
        plan.copyWith(status: UploadState.pending.name),
      );
      return;
    }

    await OfflineQueue.updatePlan(
      plan.copyWith(status: UploadState.failed.name),
    );
  }

  // =========================
  // ERROR CLASSIFICATION
  // =========================
  SyncErrorType _classifyError(dynamic e) {
    final msg = e.toString().toLowerCase();

    if (msg.contains("socket") || msg.contains("network")) {
      return SyncErrorType.network;
    }

    if (msg.contains("timeout")) return SyncErrorType.timeout;

    if (msg.contains("404") || msg.contains("file")) {
      return SyncErrorType.fileMissing;
    }

    if (msg.contains("500") || msg.contains("server")) {
      return SyncErrorType.server;
    }

    return SyncErrorType.unknown;
  }

  String _generateHash(Uint8List bytes) {
    return md5.convert(bytes).toString();
  }

  Future<String> _uploadImageIfNeeded({
    required Uint8List bytes,
    required String imageName,
    required String folder,
  }) async {
    final hash = md5.convert(bytes).toString();

    //--------------------------------------------------
    // 1- هل رفعت سابقاً؟
    //--------------------------------------------------

    final existing = await _imageRepository.getUrl(hash);

    if (existing != null) {
      return existing;
    }

    //--------------------------------------------------
    // 2- ضغط
    //--------------------------------------------------

    final compressed = await SmartCompressionCache.smartCompressImage(
      bytes,
      hash,
    );

    //--------------------------------------------------
    // 3- رفع
    //--------------------------------------------------

    final url = await _safeUpload(() async {
      return await TCloudHelperFunctions.uploadImageData(
        path: folder,
        imageData: compressed,
        imageName: imageName,
      );
    });

    //--------------------------------------------------
    // 4- حفظ
    //--------------------------------------------------

    await _imageRepository.save(hash, url);

    return url;
  }
}








/*
class SyncManager extends GetxController {
  static SyncManager get instance => Get.find();

  final RxBool _isRunning = false.obs;

  final UploadWorker _worker = UploadWorker(maxParallel: 3);

  // =========================
  // START ENGINE
  // =========================
  Future<void> start() async {
    if (_isRunning.value) return;

    _isRunning.value = true;

    while (true) {
      final plan = await OfflineQueue.nextPendingPlan();

      if (plan == null) {
        _isRunning.value = false;
        break;
      }

      await _processPlan(plan);
    }
  }

  // =========================
  // PROCESS PLAN (NEW STATE MACHINE)
  // =========================
  Future<void> _processPlan(UploadPlan plan) async {
    try {
      await OfflineQueue.updatePlan(
        plan.copyWith(status: UploadState.processing.name),
      );

      UploadStep step = UploadStep.values[plan.stepIndex];

      while (step != UploadStep.completed) {
        plan = await _executeStep(plan, step);
        await _safeCommit(plan);

        step = step.next();

        plan = plan.copyWith(stepIndex: step.index);
      }

      await OfflineQueue.updatePlan(
        plan.copyWith(status: UploadState.completed.name),
      );
    } catch (e) {
      await _handleError(plan, e);
    }
  }

  // =========================
  // STEP EXECUTOR (ENUM BASED)
  // =========================
  Future<UploadPlan> _executeStep(UploadPlan plan, UploadStep step) async {
    switch (step) {
      case UploadStep.preparing:
        return plan;

      case UploadStep.uploadMainImage:
        return await _uploadMainImage(plan);

      case UploadStep.uploadAdditionalImages:
        return await _uploadAdditionalImages(plan);

      case UploadStep.uploadVariationImages:
        return await _uploadVariationImages(plan);

      case UploadStep.saveFirestore:
        return await _uploadFirestore(plan);

      case UploadStep.cleanup:
        return plan;

      case UploadStep.completed:
        return plan;
    }
  }

  // =========================
  // MAIN IMAGE
  // =========================
  Future<UploadPlan> _uploadMainImage(UploadPlan plan) async {
    if (plan.mainImagePath == null || plan.mainImagePath!.isEmpty) {
      return plan;
    }

    final bytes = await _safeReadFile(plan.mainImagePath!);

    final url = await _safeUpload(() async {
      return await TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: bytes,
        imageName: "${plan.id}_main.jpg",
      );
    });

    final updated = Map<String, String>.from(plan.uploadedUrls);
    updated[plan.mainImagePath!] = url;

    return plan.copyWith(uploadedUrls: updated);
  }

  // =========================
  // ADDITIONAL IMAGES (PARALLEL)
  // =========================
  Future<UploadPlan> _uploadAdditionalImages(UploadPlan plan) async {
    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final tasks = plan.additionalImagePaths.map((path) {
      if (uploaded.containsKey(path)) return Future.value();

      return _worker.run(() async {
        final bytes = await _safeReadFile(path);

        final url = await _safeUpload(() async {
          return await TCloudHelperFunctions.uploadImageData(
            path: "Products/Images",
            imageData: bytes,
            imageName:
                "${plan.id}_img_${DateTime.now().millisecondsSinceEpoch}.jpg",
          );
        });

        uploaded[path] = url;
      });
    }).toList();

    await Future.wait(tasks);

    return plan.copyWith(uploadedUrls: uploaded);
  }

  // =========================
  // VARIATION IMAGES
  // =========================
  Future<UploadPlan> _uploadVariationImages(UploadPlan plan) async {
    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final tasks = plan.variationImagePaths.entries.map((entry) {
      return _worker.run(() async {
        final bytes = await _safeReadFile(entry.value);

        final url = await _safeUpload(() async {
          return await TCloudHelperFunctions.uploadImageData(
            path: "Products/Variations",
            imageData: bytes,
            imageName: "${plan.id}_var_${entry.key}.jpg",
          );
        });

        uploaded[entry.value] = url;
      });
    }).toList();

    await Future.wait(tasks);

    return plan.copyWith(uploadedUrls: uploaded);
  }

  // =========================
  // FIRESTORE
  // =========================
  Future<UploadPlan> _uploadFirestore(UploadPlan plan) async {
    final data = plan.payload;
    data["uploadedUrls"] = plan.uploadedUrls;

    await _safeUpload(() async {
      await FirebaseFirestore.instance
          .collection("Products")
          .doc(plan.id)
          .set(data);
    });

    return plan;
  }

  // =========================
  // SAFE COMMIT
  // =========================
  Future<void> _safeCommit(UploadPlan plan) async {
    final latest = await OfflineQueue.getPlan(plan.id);

    if (latest == null) return;
    if (latest.stepIndex > plan.stepIndex) return;

    await OfflineQueue.updatePlan(plan);
  }

  // =========================
  // FILE READ
  // =========================
  Future<Uint8List> _safeReadFile(String path) async {
    final file = File(path);

    if (!await file.exists()) {
      throw Exception("File missing: $path");
    }

    return await file.readAsBytes();
  }

  // =========================
  // SAFE UPLOAD + RETRY
  // =========================
  Future<T> _safeUpload<T>(Future<T> Function() action) async {
    return await _retry(action);
  }

  Future<T> _retry<T>(Future<T> Function() action, {int maxRetries = 3}) async {
    int attempt = 0;

    while (true) {
      try {
        return await action();
      } catch (e) {
        attempt++;

        final type = _classifyError(e);

        if (attempt >= maxRetries) rethrow;
        if (type == SyncErrorType.fileMissing) rethrow;

        await Future.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
  }

  // =========================
  // ERROR HANDLING
  // =========================
  Future<void> _handleError(UploadPlan plan, dynamic e) async {
    final type = _classifyError(e);

    if (type.shouldRetry) {
      await OfflineQueue.updatePlan(
        plan.copyWith(status: UploadState.pending.name),
      );
      return;
    }

    await OfflineQueue.updatePlan(
      plan.copyWith(status: UploadState.failed.name),
    );
  }

  // =========================
  // CLASSIFY ERROR
  // =========================
  SyncErrorType _classifyError(dynamic e) {
    final msg = e.toString().toLowerCase();

    if (msg.contains("socket") || msg.contains("network")) {
      return SyncErrorType.network;
    }

    if (msg.contains("timeout")) return SyncErrorType.timeout;

    if (msg.contains("404") || msg.contains("file")) {
      return SyncErrorType.fileMissing;
    }

    if (msg.contains("500") || msg.contains("server")) {
      return SyncErrorType.server;
    }

    return SyncErrorType.unknown;
  }
}
*/








/*
class SyncManager extends GetxController {
  static SyncManager get instance => Get.find();

  final RxBool _isRunning = false.obs;

  // =========================
  // START ENGINE
  // =========================
  Future<void> start() async {
    if (_isRunning.value) return;

    _isRunning.value = true;

    while (true) {
      final plan = await OfflineQueue.nextPendingPlan();

      if (plan == null) {
        _isRunning.value = false;
        break;
      }

      await _processPlan(plan);
    }
  }

  // =========================
  // PROCESS
  // =========================
  Future<void> _processPlan(UploadPlan initial) async {
    UploadPlan plan = initial;

    try {
      await OfflineQueue.updateStatus(plan.id, "processing");

      while (plan.stepIndex < 4) {
        plan = await _executeStep(plan);
        await _safeCommit(plan);
      }

      await OfflineQueue.updateStatus(plan.id, "completed");
    } catch (e) {
      await _handleError(plan, e);
    }
  }

  // =========================
  // STEP ENGINE
  // =========================
  Future<UploadPlan> _executeStep(UploadPlan plan) async {
    switch (plan.stepIndex) {
      case 0:
        return await _uploadMain(plan);
      case 1:
        return await _uploadAdditional(plan);
      case 2:
        return await _uploadVariations(plan);
      case 3:
        return await _uploadFirestore(plan);
      default:
        return plan.copyWith(stepIndex: 4);
    }
  }

  // =========================
  // MAIN IMAGE
  // =========================
  Future<UploadPlan> _uploadMain(UploadPlan plan) async {
    if (plan.mainImagePath == null) return plan.copyWith(stepIndex: 1);

    final bytes = await _read(plan.mainImagePath!);

    final url = await _upload(
      () => TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: bytes,
        imageName: "${plan.id}_main.jpg",
      ),
    );

    final map = Map<String, String>.from(plan.uploadedUrls);
    map[plan.mainImagePath!] = url;

    return plan.copyWith(uploadedUrls: map, stepIndex: 1);
  }

  // =========================
  // ADDITIONAL (PARALLEL READY)
  // =========================
  Future<UploadPlan> _uploadAdditional(UploadPlan plan) async {
    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final futures = <Future>[];

    for (
      int i = plan.currentImageIndex;
      i < plan.additionalImagePaths.length;
      i++
    ) {
      final path = plan.additionalImagePaths[i];

      if (uploaded.containsKey(path)) continue;

      futures.add(
        _upload(() async {
          final bytes = await _read(path);

          final url = await TCloudHelperFunctions.uploadImageData(
            path: "Products/Images",
            imageData: bytes,
            imageName: "${plan.id}_img_$i.jpg",
          );

          uploaded[path] = url;
        }),
      );
    }

    await Future.wait(futures);

    return plan.copyWith(
      uploadedUrls: uploaded,
      stepIndex: 2,
      currentImageIndex: 0,
    );
  }

  // =========================
  // VARIATIONS (PARALLEL READY)
  // =========================
  Future<UploadPlan> _uploadVariations(UploadPlan plan) async {
    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final futures = <Future>[];

    final entries = plan.variationImagePaths.entries.toList();

    for (int i = plan.currentVariationIndex; i < entries.length; i++) {
      final e = entries[i];

      futures.add(
        _upload(() async {
          final bytes = await _read(e.value);

          final url = await TCloudHelperFunctions.uploadImageData(
            path: "Products/Variations",
            imageData: bytes,
            imageName: "${plan.id}_var_${e.key}.jpg",
          );

          uploaded[e.value] = url;
        }),
      );
    }

    await Future.wait(futures);

    return plan.copyWith(uploadedUrls: uploaded, stepIndex: 3);
  }

  // =========================
  // FIRESTORE
  // =========================
  Future<UploadPlan> _uploadFirestore(UploadPlan plan) async {
    final data = plan.payload;
    data["uploadedUrls"] = plan.uploadedUrls;

    await _upload(() async {
      await FirebaseFirestore.instance
          .collection("Products")
          .doc(plan.id)
          .set(data);
    });

    return plan.copyWith(stepIndex: 4);
  }

  // =========================
  // SAFE WRAPPERS
  // =========================
  Future<T> _upload<T>(Future<T> Function() task) async {
    return await task();
  }

  Future<Uint8List> _read(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw Exception("File missing");
    }
    return await file.readAsBytes();
  }

  Future<void> _safeCommit(UploadPlan plan) async {
    final latest = await OfflineQueue.getPlan(plan.id);
    if (latest == null) return;

    if (latest.stepIndex > plan.stepIndex) return;

    await OfflineQueue.updatePlan(plan);
  }

  // =========================
  // ERROR HANDLER
  // =========================
  Future<void> _handleError(UploadPlan plan, dynamic e) async {
    await OfflineQueue.updateStatus(plan.id, "failed");
  }
}
*/





/*
class SyncManager extends GetxController {
  static SyncManager get instance => Get.find();

  final RxBool _isRunning = false.obs;

  final UploadWorker _worker = UploadWorker(maxParallel: 3);

  // =========================
  // MAIN ENGINE LOOP
  // =========================
  Future<void> start() async {
    if (_isRunning.value) return;

    _isRunning.value = true;

    while (true) {
      final plan = await OfflineQueue.nextPendingPlan();

      if (plan == null) {
        _isRunning.value = false;
        break;
      }

      await _processPlan(plan);
    }
  }

  // =========================
  // PROCESS PLAN (STATE MACHINE)
  // =========================
  Future<void> _processPlan(UploadPlan initialPlan) async {
    UploadPlan plan = initialPlan;

    try {
      await OfflineQueue.updateStatus(plan.id, "processing");

      while (plan.stepIndex < 4) {
        plan = await _executeStep(plan);

        await _safeCommit(plan);
      }

      await OfflineQueue.updateStatus(plan.id, "completed");
    } catch (e) {
      await _handleError(plan, e);
    }
  }

  // =========================
  // STEP EXECUTOR
  // =========================
  Future<UploadPlan> _executeStep(UploadPlan plan) async {
    switch (plan.stepIndex) {
      case 0:
        return await _uploadMainImage(plan);

      case 1:
        return await _uploadAdditionalImages(plan);

      case 2:
        return await _uploadVariationImages(plan);

      case 3:
        return await _uploadFirestore(plan);

      default:
        return plan.copyWith(stepIndex: 4);
    }
  }

  // =========================
  // MAIN IMAGE
  // =========================
  Future<UploadPlan> _uploadMainImage(UploadPlan plan) async {
    if (plan.mainImagePath == null || plan.mainImagePath!.isEmpty) {
      return plan.copyWith(stepIndex: 1);
    }

    final bytes = await _safeReadFile(plan.mainImagePath!);

    final url = await _safeUpload(
      () => TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: bytes,
        imageName: "${plan.id}_main.jpg",
      ),
    );

    final updatedUrls = Map<String, String>.from(plan.uploadedUrls);
    updatedUrls[plan.mainImagePath!] = url;

    return plan.copyWith(uploadedUrls: updatedUrls, stepIndex: 1);
  }

  // =========================
  // ADDITIONAL IMAGES
  // =========================
  Future<UploadPlan> _uploadAdditionalImages(UploadPlan plan) async {
    final images = plan.additionalImagePaths;

    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final List<Future> tasks = [];

    for (int i = plan.currentImageIndex; i < images.length; i++) {
      final path = images[i];

      if (uploaded.containsKey(path)) continue;

      tasks.add(
        _worker.run(() async {
          final bytes = await _safeReadFile(path);

          final url = await _safeUpload(
            () => TCloudHelperFunctions.uploadImageData(
              path: "Products/Images",
              imageData: bytes,
              imageName: "${plan.id}_img_$i.jpg",
            ),
          );

          uploaded[path] = url;
        }),
      );
    }

    await Future.wait(tasks);

    return plan.copyWith(uploadedUrls: uploaded, stepIndex: 2);
  }

  /*
  Future<UploadPlan> _uploadAdditionalImages(UploadPlan plan) async {
    final images = plan.additionalImagePaths;

    int index = plan.currentImageIndex;

    final uploaded = Map<String, String>.from(plan.uploadedUrls);
    final hashes = Map<String, String>.from(plan.uploadedHashes);

    for (int i = index; i < images.length; i++) {
      final path = images[i];

      if (uploaded.containsKey(path)) continue;

      final bytes = await _safeReadFile(path);

      final url = await _safeUpload(
        () => TCloudHelperFunctions.uploadImageData(
          path: "Products/Images",
          imageData: bytes,
          imageName: "${plan.id}_img_$i.jpg",
        ),
      );

      uploaded[path] = url;
      hashes[path] = url;

      plan = plan.copyWith(
        uploadedUrls: uploaded,
        uploadedHashes: hashes,
        currentImageIndex: i + 1,
      );

      await _safeCommit(plan);
    }

    return plan.copyWith(stepIndex: 2, currentImageIndex: 0);
  }
*/
  // =========================
  // VARIATION IMAGES
  // =========================
  Future<UploadPlan> _uploadVariationImages(UploadPlan plan) async {
    final entries = plan.variationImagePaths.entries.toList();

    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    final List<Future> tasks = [];

    for (int i = plan.currentVariationIndex; i < entries.length; i++) {
      final entry = entries[i];

      tasks.add(
        _worker.run(() async {
          final bytes = await _safeReadFile(entry.value);

          final url = await _safeUpload(
            () => TCloudHelperFunctions.uploadImageData(
              path: "Products/Variations",
              imageData: bytes,
              imageName: "${plan.id}_var_${entry.key}.jpg",
            ),
          );

          uploaded[entry.value] = url;
        }),
      );
    }

    await Future.wait(tasks);

    return plan.copyWith(uploadedUrls: uploaded, stepIndex: 3);
  }

  /*
  Future<UploadPlan> _uploadVariationImages(UploadPlan plan) async {
    final entries = plan.variationImagePaths.entries.toList();

    int index = plan.currentVariationIndex;

    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    for (int i = index; i < entries.length; i++) {
      final entry = entries[i];

      final variationId = entry.key;
      final path = entry.value;

      if (uploaded.containsKey(path)) continue;

      final bytes = await _safeReadFile(path);

      final url = await _safeUpload(
        () => TCloudHelperFunctions.uploadImageData(
          path: "Products/Variations",
          imageData: bytes,
          imageName: "${plan.id}_var_$variationId.jpg",
        ),
      );

      uploaded[path] = url;

      plan = plan.copyWith(
        uploadedUrls: uploaded,
        currentVariationIndex: i + 1,
      );

      await _safeCommit(plan);
    }

    return plan.copyWith(stepIndex: 3, currentVariationIndex: 0);
  }
*/
  // =========================
  // FIRESTORE STEP
  // =========================
  Future<UploadPlan> _uploadFirestore(UploadPlan plan) async {
    final data = plan.payload;

    data["uploadedUrls"] = plan.uploadedUrls;

    await _safeUpload(() async {
      await FirebaseFirestore.instance
          .collection("Products")
          .doc(plan.id)
          .set(data);
    });

    return plan.copyWith(stepIndex: 4);
  }

  // =========================
  // SAFE COMMIT (CRASH PROTECTION)
  // =========================
  Future<void> _safeCommit(UploadPlan plan) async {
    final latest = await OfflineQueue.getPlan(plan.id);

    if (latest == null) return;

    if (latest.stepIndex > plan.stepIndex) return;

    await OfflineQueue.updatePlan(plan);
  }

  // =========================
  // SAFE FILE READ
  // =========================
  Future<Uint8List> _safeReadFile(String path) async {
    final file = File(path);

    if (!await file.exists()) {
      throw Exception("File missing: $path");
    }

    return await file.readAsBytes();
  }

  // =========================
  // SAFE UPLOAD WRAPPER
  // =========================
  Future<T> _safeUpload<T>(Future<T> Function() task) async {
    return await _retry(() async => await task());
  }

  // =========================
  // RETRY ENGINE
  // =========================
  Future<T> _retry<T>(Future<T> Function() action, {int maxRetries = 3}) async {
    int attempt = 0;

    while (true) {
      try {
        return await action();
      } catch (e) {
        attempt++;

        final type = _classifyError(e);

        if (type == SyncErrorType.fileMissing) {
          rethrow;
        }

        if (attempt >= maxRetries) {
          rethrow;
        }

        await Future.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
  }

  // =========================
  // ERROR HANDLER
  // =========================
  Future<void> _handleError(UploadPlan plan, dynamic e) async {
    final type = _classifyError(e);

    switch (type) {
      case SyncErrorType.network:
        await OfflineQueue.updateStatus(plan.id, "pending");
        return;

      case SyncErrorType.server:
        await OfflineQueue.increaseRetry(plan.id);
        await OfflineQueue.updateStatus(plan.id, "pending");
        return;

      case SyncErrorType.fileMissing:
        await OfflineQueue.updateStatus(plan.id, "failed");
        return;

      default:
        await OfflineQueue.updateStatus(plan.id, "failed");
    }
  }

  // =========================
  // ERROR CLASSIFICATION
  // =========================
  SyncErrorType _classifyError(dynamic e) {
    final msg = e.toString().toLowerCase();

    if (msg.contains("socket") || msg.contains("network")) {
      return SyncErrorType.network;
    }

    if (msg.contains("timeout")) {
      return SyncErrorType.timeout;
    }

    if (msg.contains("404") || msg.contains("file")) {
      return SyncErrorType.fileMissing;
    }

    if (msg.contains("500") || msg.contains("server")) {
      return SyncErrorType.server;
    }

    return SyncErrorType.unknown;
  }
}
*/
















/*
class SyncManager extends GetxController {
  static SyncManager get instance => Get.find();

  final RxBool _isRunning = false.obs;

  /// تشغيل النظام
  Future<void> start() async {
    if (_isRunning.value) return;

    _isRunning.value = true;

    while (true) {
      final plan = await OfflineQueue.nextPendingPlan();

      if (plan == null) {
        _isRunning.value = false;
        break;
      }

      await _processPlan(plan);
    }
  }

  Future<void> _processPlan(UploadPlan initialPlan) async {
    UploadPlan plan = initialPlan;

    try {
      await OfflineQueue.updateStatus(plan.id, "processing");

      while (plan.stepIndex < 4) {
        plan = await _executeStep(plan);

        await OfflineQueue.updatePlan(plan);
      }

      await OfflineQueue.updateStatus(plan.id, "completed");
    } catch (e) {
      await _handleError(plan, e);
    }
  }

  Future<String> _safeUpload(Future<String> Function() task) async {
    return await _retry(() async => await task());
  }

  Future<UploadPlan> _executeStep(UploadPlan plan) async {
    switch (plan.stepIndex) {
      case 0:
        return await _uploadMainImage(plan);

      case 1:
        return await _uploadAdditionalImages(plan);

      case 2:
        return await _uploadVariationImages(plan);

      case 3:
        return await _uploadFirestore(plan);

      default:
        return plan.copyWith(stepIndex: 4);
    }
  }

  Future<void> _handleError(UploadPlan plan, dynamic e) async {
    final type = _classifyError(e);

    switch (type) {
      case SyncErrorType.network:
        await OfflineQueue.updateStatus(plan.id, "pending");
        return;

      case SyncErrorType.server:
        await OfflineQueue.increaseRetry(plan.id);

        await OfflineQueue.updateStatus(plan.id, "pending");
        return;

      case SyncErrorType.fileMissing:
        await OfflineQueue.updateStatus(plan.id, "failed");
        return;

      default:
        await OfflineQueue.updateStatus(plan.id, "failed");
    }
  }

  Future<void> _safeCommit(UploadPlan plan) async {
    final latest = await OfflineQueue.getPlan(plan.id);

    if (latest == null) return;

    // منع overwrite قديم
    if (latest.stepIndex > plan.stepIndex) {
      return;
    }

    await OfflineQueue.updatePlan(plan);
  }

  Future<UploadPlan> _uploadMainImage(UploadPlan plan) async {
    if (plan.mainImagePath == null || plan.mainImagePath!.isEmpty) {
      return plan.copyWith(stepIndex: 1);
    }

    final bytes = await _readFileBytes(plan.mainImagePath!);

    final url = await TCloudHelperFunctions.uploadImageData(
      path: "Products/Images",
      imageData: bytes,
      imageName: "${plan.id}_main.jpg",
    );

    final updatedUrls = Map<String, String>.from(plan.uploadedUrls);
    updatedUrls[plan.mainImagePath!] = url;

    return plan.copyWith(uploadedUrls: updatedUrls, stepIndex: 1);
  }

  Future<UploadPlan> _uploadAdditionalImages(UploadPlan plan) async {
    final images = plan.additionalImagePaths;

    int index = plan.currentImageIndex;

    final uploaded = Map<String, String>.from(plan.uploadedUrls);
    final hashes = Map<String, String>.from(plan.uploadedHashes);

    for (int i = index; i < images.length; i++) {
      final path = images[i];

      // 🔥 skip لو مرفوع مسبقاً
      if (uploaded.containsKey(path)) continue;

      final bytes = await _readFileBytes(path);

      final url = await TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: bytes,
        imageName: "${plan.id}_img_$i.jpg",
      );

      uploaded[path] = url;
      hashes[path] = url;

      plan = plan.copyWith(
        uploadedUrls: uploaded,
        uploadedHashes: hashes,
        currentImageIndex: i + 1,
      );

      await OfflineQueue.updatePlan(plan);
    }

    return plan.copyWith(stepIndex: 2, currentImageIndex: 0);
  }

  Future<UploadPlan> _uploadVariationImages(UploadPlan plan) async {
    final entries = plan.variationImagePaths.entries.toList();

    int index = plan.currentVariationIndex;

    final uploaded = Map<String, String>.from(plan.uploadedUrls);

    for (int i = index; i < entries.length; i++) {
      final entry = entries[i];

      final variationId = entry.key;
      final path = entry.value;

      if (uploaded.containsKey(path)) continue;

      final bytes = await _readFileBytes(path);

      final url = await TCloudHelperFunctions.uploadImageData(
        path: "Products/Variations",
        imageData: bytes,
        imageName: "${plan.id}_var_$variationId.jpg",
      );

      uploaded[path] = url;

      plan = plan.copyWith(
        uploadedUrls: uploaded,
        currentVariationIndex: i + 1,
      );

      await OfflineQueue.updatePlan(plan);
    }

    return plan.copyWith(stepIndex: 3, currentVariationIndex: 0);
  }

  Future<UploadPlan> _uploadFirestore(UploadPlan plan) async {
    final data = plan.payload;

    data["uploadedUrls"] = plan.uploadedUrls;

    await FirebaseFirestore.instance
        .collection("Products")
        .doc(plan.id)
        .set(data);

    return plan.copyWith(stepIndex: 4);
  }

  Future<Uint8List> _readFileBytes(String path) async {
    return await File(path).readAsBytes();
  }

  SyncErrorType _classifyError(dynamic e) {
    final msg = e.toString().toLowerCase();

    if (msg.contains("socket") || msg.contains("network")) {
      return SyncErrorType.network;
    }

    if (msg.contains("timeout")) {
      return SyncErrorType.timeout;
    }

    if (msg.contains("404") || msg.contains("file")) {
      return SyncErrorType.fileMissing;
    }

    if (msg.contains("500") || msg.contains("server")) {
      return SyncErrorType.server;
    }

    return SyncErrorType.unknown;
  }

  Future<T> _retry<T>(Future<T> Function() action, {int maxRetries = 3}) async {
    int attempt = 0;

    while (true) {
      try {
        return await action();
      } catch (e) {
        attempt++;

        final type = _classifyError(e);

        // ❌ أخطاء لا تعاد
        if (type == SyncErrorType.fileMissing) {
          rethrow;
        }

        if (attempt >= maxRetries) {
          rethrow;
        }

        // ⚡ backoff ذكي (سريع لكن مستقر)
        await Future.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
  }

  Future<String> _safeUploadImage({
    required Future<String> Function() uploadTask,
  }) async {
    return await _retry(() async {
      return await uploadTask();
    });
  }
}
*/


/*
  Future<UploadPlan> _uploadMainImage(UploadPlan plan) async {
    if (plan.mainImagePath == null) {
      return plan.copyWith(stepIndex: 1);
    }

    final bytes = await File(plan.mainImagePath!).readAsBytes();

    final url = await _safeUploadImage(
      uploadTask: () => TCloudHelperFunctions.uploadImageData(
        path: "Products/Images",
        imageData: bytes,
        imageName: "${plan.id}_main.jpg",
      ),
    );

    final updated = Map<String, String>.from(plan.uploadedUrls);
    updated[plan.mainImagePath!] = url;

    return plan.copyWith(uploadedUrls: updated, stepIndex: 1);
  }
*/

  /*
  Future<void> _processPlan(UploadPlan plan) async {
    try {
      await OfflineQueue.updateStatus(plan.id, "processing");

      UploadPlan current = plan;

      switch (current.stepIndex) {
        case 0:
          current = await _uploadMainImage(current);
          break;

        case 1:
          current = await _uploadAdditionalImages(current);
          break;

        case 2:
          current = await _uploadVariationImages(current);
          break;

        case 3:
          current = await _uploadFirestore(current);
          break;

        case 4:
          await OfflineQueue.updateStatus(current.id, "completed");
          return;
      }

      await OfflineQueue.updatePlan(current);

      // 🔥 يكمل نفس الخطة مباشرة (بدون إعادة جلب)
      await _processPlan(current);
    } catch (e) {
      await OfflineQueue.updateStatus(plan.id, "failed");
    }
  }
*/