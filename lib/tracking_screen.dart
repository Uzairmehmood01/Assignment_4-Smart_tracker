import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'tracking_provider.dart';
import 'activity_model.dart';
import 'history_screen.dart';
import 'activity_card.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracking = Provider.of<TrackingProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("SmartTracker"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'View Activity History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: _buildMap(tracking),
          ),
          Expanded(
            flex: 2,
            child: _buildRecentActivities(tracking),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await tracking.logActivity();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Activity Logged!")),
          );
        },
        tooltip: 'Log Activity',
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }

  /// Builds FlutterMap with current GPS position
  Widget _buildMap(TrackingProvider tracking) {
    final position = LatLng(tracking.latitude, tracking.longitude);

    return FlutterMap(
      options: MapOptions(
        center: position,
        zoom: 16.0,
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: 'com.example.smarttracker',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: position,
              width: 50,
              height: 50,
              builder: (ctx) => const Icon(
                Icons.location_pin,
                color: Colors.red,
                size: 40,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Shows last 5 activities saved offline
  Widget _buildRecentActivities(TrackingProvider tracking) {
    final recent = tracking.recentActivities.reversed.toList();

    if (recent.isEmpty) {
      return const Center(
        child: Text("No recent activities."),
      );
    }

    return ListView.builder(
      itemCount: recent.length,
      itemBuilder: (context, index) {
        final activity = recent[index];
        return ActivityCard(activity: activity);
      },
    );
  }
}
