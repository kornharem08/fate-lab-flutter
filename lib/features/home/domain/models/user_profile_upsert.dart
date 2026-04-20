class UserProfileUpsert {
  const UserProfileUpsert({
    required this.googleId,
    required this.email,
    required this.displayName,
    required this.imageUrls,
    this.birthDate,
    this.birthTime,
    this.lat,
    this.lng,
    this.address,
  });

  final String googleId;
  final String email;
  final String displayName;
  final String? birthDate;
  final String? birthTime;
  final double? lat;
  final double? lng;
  final String? address;
  final List<String> imageUrls;

  Map<String, dynamic> toJson() {
    return {
      'googleId': googleId,
      'email': email,
      'displayName': displayName,
      if (birthDate != null) 'birthDate': birthDate,
      if (birthTime != null) 'birthTime': birthTime,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (address != null) 'address': address,
      'imageUrls': imageUrls,
    };
  }
}