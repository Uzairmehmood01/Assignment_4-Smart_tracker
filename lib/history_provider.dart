import 'package:flutter/material.dart';
import 'activity_model.dart'; // Make sure this defines ActivityModel
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class HistoryProvider extends ChangeNotifier {
  List<ActivityModel> recent = [];
  List<ActivityModel> activities = [];
  late Box<String> hiveBox;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);
    hiveBox = await Hive.openBox<String>('activitiesBox');
    await loadHistory();
  }

  Future<void> addActivity(ActivityModel activity) async {
    recent.insert(0, activity);
    if (recent.length > 5) recent.removeLast();

    hiveBox.put(activity.timestamp, jsonEncode(activity.toJson()));
    notifyListeners();

    // Simulate API sync
    await _syncToApi(activity);
  }

  Future<void> deleteActivity(ActivityModel activity) async {
    recent.remove(activity);
    activities.remove(activity);
    hiveBox.delete(activity.timestamp);
    notifyListeners();
    await _deleteFromApi(activity);
  }

  Future<void> loadHistory() async {
    // Load offline activities
    recent = hiveBox.values
        .map((e) => ActivityModel.fromJson(jsonDecode(e)))
        .toList();

    // Load from API (mock)
    try {
      final res = await http.get(
          Uri.parse("https://jsonplaceholder.typicode.com/photos?_limit=5"));
      if (res.statusCode == 200) {
        activities = List<ActivityModel>.from(jsonDecode(res.body).map((item) =>
            ActivityModel.fromJson({
              'latitude': 0.0,
              'longitude': 0.0,
              'timestamp': DateTime.now().toIso8601String(),
              'imagePath': '', // No image in placeholder
            })));
      }
    } catch (_) {
      activities = [];
    }

    notifyListeners();
  }

  Future<void> _syncToApi(ActivityModel activity) async {
    try {
      await http.post(
        Uri.parse("https://jsonplaceholder.typicode.com/posts"),
        body: jsonEncode(activity.toJson()),
        headers: {"Content-Type": "application/json"},
      );
    } catch (_) {}
  }

  Future<void> _deleteFromApi(ActivityModel activity) async {
    try {
      await http.delete(
        Uri.parse("https://jsonplaceholder.typicode.com/posts/1"),
      );
    } catch (_) {}
  }
}
