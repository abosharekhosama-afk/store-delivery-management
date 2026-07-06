import 'package:hive/hive.dart';
import 'upload_plan.dart';

class OfflineQueue {
  static const String boxName = "upload_plans";

  static Future<Box> _box() async => Hive.openBox(boxName);

  static Future<void> addPlan(UploadPlan plan) async {
    final box = await _box();
    await box.put(plan.id, plan.toJson());
  }

  static Future<List<UploadPlan>> getPlans() async {
    final box = await _box();
    return box.values
        .map((e) => UploadPlan.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> updatePlan(UploadPlan plan) async {
    final box = await _box();
    await box.put(plan.id, plan.toJson());
  }

  static Future<void> removePlan(String id) async {
    final box = await _box();
    await box.delete(id);
  }
}
