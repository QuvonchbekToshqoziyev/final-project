/// Campus building and room navigation data to help students locate instructors.
class CampusRoom {
  const CampusRoom({
    required this.roomNumber,
    required this.building,
    required this.floor,
    required this.wing,
    required this.landmarks,
  });

  final String roomNumber;
  final String building;
  final int floor;
  final String wing;
  final String landmarks;

  factory CampusRoom.fromJson(Map<String, dynamic> json) {
    return CampusRoom(
      roomNumber: json['room_number'] as String,
      building: json['building'] as String,
      floor: (json['floor'] as num).toInt(),
      wing: json['wing'] as String,
      landmarks: json['landmarks'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'room_number': roomNumber,
        'building': building,
        'floor': floor,
        'wing': wing,
        'landmarks': landmarks,
      };
}
