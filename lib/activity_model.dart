class ActivityModel {
  final String id;
  final double latitude;
  final double longitude;
  final String timestamp;
  final String imagePath;

  ActivityModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.imagePath,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) => ActivityModel(
    id: json['id'],
    latitude: json['latitude'],
    longitude: json['longitude'],
    timestamp: json['timestamp'],
    imagePath: json['imagePath'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'latitude': latitude,
    'longitude': longitude,
    'timestamp': timestamp,
    'imagePath': imagePath,
  };
}
