import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'activity_card.dart';
import 'history_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Activity History")),
      body: Consumer<HistoryProvider>(
        builder: (context, historyProvider, _) {
          return FutureBuilder(
            future: historyProvider.loadHistory(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text("Recent (Offline)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (historyProvider.recent.isEmpty)
                    const Text("No recent activities."),
                  ...historyProvider.recent.map((e) => ActivityCard(
                    activity: e,
                    onDelete: () => historyProvider.deleteActivity(e),
                  )),

                  const Divider(height: 32),

                  const Text("All (API)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (historyProvider.activities.isEmpty)
                    const Text("No activities from API."),
                  ...historyProvider.activities.map((e) => ActivityCard(activity: e)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
