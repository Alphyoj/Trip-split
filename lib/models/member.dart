class Member {
  int? id;
  int tripId;
  String name;
  String contact;
  String? photoPath;

  Member({
    this.id,
    required this.tripId,
    required this.name,
    required this.contact,
    this.photoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'name': name,
      'contact': contact,
      'photo_path': photoPath,
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'],
      tripId: map['trip_id'],
      name: map['name'],
      contact: map['contact'],
      photoPath: map['photo_path'],
    );
  }
}