import 'dart:convert';
import 'package:http/http.dart' as http;
import 'activity_model.dart';

class ApiService {
  final String baseUrl = "http://10.0.2.2:3000"; // Android emulator localhost

  Future<List<ActivityModel>> fetchActivities() async {
    final res = await http.get(Uri.parse("$baseUrl/activities"));
    final List data = jsonDecode(res.body);
    return data.map((e) => ActivityModel.fromJson(e)).toList();
  }

  Future<void> createActivity(ActivityModel activity) async {
    await http.post(
      Uri.parse("$baseUrl/activities"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(activity.toJson()),
    );
  }

  Future<void> deleteActivity(String id) async {
    await http.delete(Uri.parse("$baseUrl/activities/$id"));
  }
}
