import 'package:hive_flutter/hive_flutter.dart';
import 'activity_model.dart';

class StorageService {
  final String boxName = "activitiesBox";

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
  }

  Future<void> saveActivity(ActivityModel activity) async {
    var box = Hive.box(boxName);
    List<Map<String, dynamic>> list = List<Map<String, dynamic>>.from(
      box.get("items", defaultValue: <Map<String, dynamic>>[]),
    );

    if (list.length >= 5) list.removeAt(0);
    list.add(activity.toJson());
    await box.put("items", list);
  }

  List<ActivityModel> getRecentActivities() {
    var box = Hive.box(boxName);
    List<Map<String, dynamic>> list = List<Map<String, dynamic>>.from(
      box.get("items", defaultValue: <Map<String, dynamic>>[]),
    );
    return list.map((e) => ActivityModel.fromJson(e)).toList();
  }
}
