class NouriUser {
  String id;
  String name;
  String email;
  String password;
  String image;
  String bio; 
  String createdAt;
  String lastActive;
  bool isOnline;
  String pushToken;
  int recipesCount;
  int followingCount;
  int followersCount;

  NouriUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.recipesCount,
    required this.followingCount,
    required this.followersCount,
    required this.image,
    required this.bio, 
    required this.createdAt,
    required this.lastActive,
    required this.isOnline,
    required this.pushToken,
  });

  // Convert to JSON (for saving to Firestore)
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['image'] = image;
    data['name'] = name;
    data['email'] = email;
    data['password'] = password;
    data['bio'] = bio; 
    data['created_at'] = createdAt;
    data['is_online'] = isOnline;
    data['id'] = id;
    data['last_active'] = lastActive;
    data['push_token'] = pushToken;
    data['recipes_count'] = recipesCount;
    data['following_count'] = followingCount;
    data['followers_count'] = followersCount;
    return data;
  }

  // Create from JSON (for reading from Firestore)
  factory NouriUser.fromJson(Map<String, dynamic> json) {
    return NouriUser(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      image: json['image'] ?? '',
      bio: json['bio'] ?? '',
      createdAt: json['created_at'] ?? '',
      lastActive: json['last_active'] ?? '',
      isOnline: json['is_online'] ?? false,
      pushToken: json['push_token'] ?? '',
      recipesCount: (json['recipes_count'] is int) ? json['recipes_count'] : 0,
      followingCount: (json['following_count'] is int) ? json['following_count'] : 0,
      followersCount: (json['followers_count'] is int) ? json['followers_count'] : 0,
    );
  }
}