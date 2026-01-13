class FundiProfile {
  final String uid;
  final List<String> skills;
  final String location;
  final String category;
  final double rating;
  final int reviewCount;
  final List<String> portfolioUrls;
  final List<String> videoUrls;
  final bool isAvailable;
  final bool isVerified;
  // New Fields
  final String? phoneNumber;
  final Map<String, String> socialLinks; // generic key-value map for socials
  final List<String> certificateUrls;

  const FundiProfile({
    required this.uid,
    required this.skills,
    required this.location,
    this.category = 'General',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.portfolioUrls = const [],
    this.videoUrls = const [],
    this.isAvailable = true,
    this.isVerified = false,
    this.phoneNumber,
    this.socialLinks = const {},
    this.certificateUrls = const [],
  });

  factory FundiProfile.fromMap(Map<String, dynamic> map, String uid) {
    return FundiProfile(
      uid: uid,
      skills: List<String>.from(map['skills'] ?? []),
      location: map['location'] as String? ?? 'Unknown',
      category: map['category'] as String? ?? 'General',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      portfolioUrls: List<String>.from(map['portfolioUrls'] ?? []),
      videoUrls: List<String>.from(map['videoUrls'] ?? []),
      isAvailable: map['isAvailable'] as bool? ?? true,
      isVerified: map['isVerified'] as bool? ?? false,
      phoneNumber: map['phoneNumber'] as String?,
      socialLinks: Map<String, String>.from(map['socialLinks'] ?? {}),
      certificateUrls: List<String>.from(map['certificateUrls'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'skills': skills,
      'location': location,
      'category': category,
      'rating': rating,
      'reviewCount': reviewCount,
      'portfolioUrls': portfolioUrls,
      'videoUrls': videoUrls,
      'isAvailable': isAvailable,
      'isVerified': isVerified,
      'phoneNumber': phoneNumber,
      'socialLinks': socialLinks,
      'certificateUrls': certificateUrls,
    };
  }
}
