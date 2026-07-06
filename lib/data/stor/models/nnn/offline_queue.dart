import 'package:hive/hive.dart';
import 'upload_plan.dart';
import 'package:hive/hive.dart';
import 'upload_plan.dart';

import 'package:hive_flutter/hive_flutter.dart';

class OfflineQueue {
  OfflineQueue._();

  static const String boxName = "upload_plans";

  static Box? _cachedBox;

  //=============================
  // BOX
  //=============================

  static Future<Box> _box() async {
    if (_cachedBox != null && _cachedBox!.isOpen) {
      return _cachedBox!;
    }

    _cachedBox = await Hive.openBox(boxName);

    return _cachedBox!;
  }

  //=============================
  // CRUD
  //=============================

  static Future<void> addPlan(UploadPlan plan) async {
    final box = await _box();

    await box.put(plan.id, plan.toJson());
  }

  static Future<void> updatePlan(UploadPlan plan) async {
    final box = await _box();

    await box.put(plan.id, plan.toJson());
  }

  static Future<void> removePlan(String id) async {
    final box = await _box();

    await box.delete(id);
  }

  static Future<void> clear() async {
    final box = await _box();

    await box.clear();
  }

  //=============================
  // READ
  //=============================

  static Future<UploadPlan?> getPlan(String id) async {
    final box = await _box();

    final data = box.get(id);

    if (data == null) return null;

    return UploadPlan.fromJson(Map<String, dynamic>.from(data));
  }

  static Future<List<UploadPlan>> getPlans() async {
    final box = await _box();

    final plans = box.values
        .map((e) => UploadPlan.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    plans.sort((a, b) => a.id.compareTo(b.id));

    return plans;
  }

  static Future<int> count() async {
    final box = await _box();

    return box.length;
  }

  static Future<bool> contains(String id) async {
    final box = await _box();

    return box.containsKey(id);
  }

  //=============================
  // FILTERS
  //=============================

  static Future<List<UploadPlan>> pendingPlans() async {
    final plans = await getPlans();

    return plans.where((e) => e.status == "pending").toList();
  }

  static Future<List<UploadPlan>> processingPlans() async {
    final plans = await getPlans();

    return plans.where((e) => e.status == "processing").toList();
  }

  static Future<List<UploadPlan>> failedPlans() async {
    final plans = await getPlans();

    return plans.where((e) => e.status == "failed").toList();
  }

  static Future<List<UploadPlan>> completedPlans() async {
    final plans = await getPlans();

    return plans.where((e) => e.status == "completed").toList();
  }

  //=============================
  // NEXT
  //=============================

  static Future<UploadPlan?> nextPendingPlan() async {
    final plans = await pendingPlans();

    if (plans.isEmpty) return null;

    return plans.first;
  }

  static Future<UploadPlan?> nextFailedPlan() async {
    final plans = await failedPlans();

    if (plans.isEmpty) return null;

    return plans.first;
  }

  //=============================
  // STATUS
  //=============================

  static Future<void> updateStatus(String id, String status) async {
    final plan = await getPlan(id);

    if (plan == null) return;

    await updatePlan(plan.copyWith(status: status));
  }

  static Future<void> increaseRetry(String id) async {
    final plan = await getPlan(id);

    if (plan == null) return;

    await updatePlan(plan.copyWith(retryCount: plan.retryCount + 1));
  }

  static Future<void> resetRetry(String id) async {
    final plan = await getPlan(id);

    if (plan == null) return;

    await updatePlan(plan.copyWith(retryCount: 0));
  }

  //=============================
  // RESUME
  //=============================

  static Future<void> resumeFailedPlans() async {
    final plans = await failedPlans();

    for (final plan in plans) {
      await updatePlan(plan.copyWith(status: "pending"));
    }
  }

  static Future<void> resumeProcessingPlans() async {
    final plans = await processingPlans();

    for (final plan in plans) {
      await updatePlan(plan.copyWith(status: "pending"));
    }
  }

  //=============================
  // CLEANUP
  //=============================

  static Future<void> removeCompletedPlans() async {
    final plans = await completedPlans();

    for (final plan in plans) {
      await removePlan(plan.id);
    }
  }

  static Future<void> dispose() async {
    if (_cachedBox != null && _cachedBox!.isOpen) {
      await _cachedBox!.close();
    }

    _cachedBox = null;
  }
}












/*
class OfflineQueue {
  OfflineQueue._();

  static const String boxName = "upload_plans";
  static Box? _box;

  static Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox(boxName);
    return _box!;
  }

  static Future<void> addPlan(UploadPlan plan) async {
    final box = await _getBox();
    await box.put(plan.id, plan.toJson());
  }

  static Future<void> updatePlan(UploadPlan plan) async {
    final box = await _getBox();
    await box.put(plan.id, plan.toJson());
  }

  static Future<UploadPlan?> getPlan(String id) async {
    final box = await _getBox();
    final data = box.get(id);
    if (data == null) return null;
    return UploadPlan.fromJson(Map<String, dynamic>.from(data));
  }

  static Future<void> updateStatus(String id, String status) async {
    final plan = await getPlan(id);
    if (plan == null) return;
    await updatePlan(plan.copyWith(status: status));
  }

  static Future<void> increaseRetry(String id) async {
    final plan = await getPlan(id);
    if (plan == null) return;
    await updatePlan(plan.copyWith(retryCount: plan.retryCount + 1));
  }

  static Future<List<UploadPlan>> nextBatch({int limit = 1}) async {
    final box = await _getBox();

    final plans = box.values
        .map((e) => UploadPlan.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.status == "pending")
        .take(limit)
        .toList();

    return plans;
  }

  static Future<UploadPlan?> nextPendingPlan() async {
    final list = await nextBatch();
    return list.isEmpty ? null : list.first;
  }
}

*/


/*
class OfflineQueue {
  OfflineQueue._();

  static const String boxName = "upload_plans";

  static Box? _cachedBox;

  /// فتح الـ Box مرة واحدة فقط
  static Future<Box> _box() async {
    if (_cachedBox != null && _cachedBox!.isOpen) {
      return _cachedBox!;
    }

    _cachedBox = await Hive.openBox(boxName);
    return _cachedBox!;
  }

  /// إضافة خطة جديدة
  static Future<void> addPlan(UploadPlan plan) async {
    final box = await _box();
    await box.put(plan.id, plan.toJson());
  }

  /// تحديث خطة
  static Future<void> updatePlan(UploadPlan plan) async {
    final box = await _box();
    await box.put(plan.id, plan.toJson());
  }

  /// حذف خطة
  static Future<void> removePlan(String id) async {
    final box = await _box();
    await box.delete(id);
  }

  /// حذف جميع الخطط
  static Future<void> clear() async {
    final box = await _box();
    await box.clear();
  }

  /// عدد الخطط
  static Future<int> count() async {
    final box = await _box();
    return box.length;
  }

  /// هل توجد خطة؟
  static Future<bool> contains(String id) async {
    final box = await _box();
    return box.containsKey(id);
  }

  /// الحصول على خطة واحدة
  static Future<UploadPlan?> getPlan(String id) async {
    final box = await _box();

    final data = box.get(id);

    if (data == null) {
      return null;
    }

    return UploadPlan.fromJson(Map<String, dynamic>.from(data));
  }

  /// جميع الخطط مرتبة حسب وقت الإنشاء
  static Future<List<UploadPlan>> getPlans() async {
    final box = await _box();

    final plans = box.values
        .map((e) => UploadPlan.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    plans.sort((a, b) => a.id.compareTo(b.id));

    return plans;
  }

  /// أول خطة Pending
  static Future<UploadPlan?> nextPendingPlan() async {
    final plans = await getPlans();

    try {
      return plans.firstWhere((e) => e.status == "pending");
    } catch (_) {
      return null;
    }
  }

  /// أول خطة Failed
  static Future<UploadPlan?> nextFailedPlan() async {
    final plans = await getPlans();

    try {
      return plans.firstWhere((e) => e.status == "failed");
    } catch (_) {
      return null;
    }
  }

  /// تحديث الحالة فقط
  static Future<void> updateStatus(String id, String status) async {
    final plan = await getPlan(id);

    if (plan == null) return;

    await updatePlan(plan.copyWith(status: status));
  }

  /// زيادة عدد المحاولات
  static Future<void> increaseRetry(String id) async {
    final plan = await getPlan(id);

    if (plan == null) return;

    await updatePlan(plan.copyWith(retryCount: plan.retryCount + 1));
  }

  /// إغلاق الـ Box
  static Future<void> dispose() async {
    if (_cachedBox != null && _cachedBox!.isOpen) {
      await _cachedBox!.close();
    }

    _cachedBox = null;
  }
}
*/