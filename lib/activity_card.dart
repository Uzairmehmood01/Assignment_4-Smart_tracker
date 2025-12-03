import 'dart:io'; // For Image.file (not supported on Web)
import 'package:flutter/material.dart';
import 'activity_model.dart'; // Make sure this defines ActivityModel

class ActivityCard extends StatelessWidget {
  final ActivityModel activity;
  final VoidCallback? onDelete;

  const ActivityCard({
    Key? key,
    required this.activity,
    this.onDelete,
  }) : super(key: key);

  /// Format timestamp as DD/MM/YYYY HH:mm
  String get formattedTime {
    final dt = DateTime.tryParse(activity.timestamp);
    if (dt == null) return 'Invalid time';
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: _buildImage(),
        title: Text(
          'Location: (${activity.latitude.toStringAsFixed(5)}, ${activity.longitude.toStringAsFixed(5)})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Time: $formattedTime'),
        trailing: onDelete != null
            ? IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
          tooltip: 'Delete activity',
        )
            : null,
      ),
    );
  }

  /// Builds image widget with fallback for missing/broken images.
  /// Demonstrates cross-device robustness (CLO3)
  Widget _buildImage() {
    if (activity.imagePath.isEmpty) {
      return const Icon(
        Icons.image_not_supported,
        size: 64,
        color: Colors.grey,
      );
    }

    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(activity.imagePath),
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.broken_image,
            size: 64,
            color: Colors.grey,
          ),
        ),
      );
    } catch (_) {
      // Handles invalid file paths or unsupported platforms
      return const Icon(
        Icons.broken_image,
        size: 64,
        color: Colors.grey,
      );
    }
  }
}
