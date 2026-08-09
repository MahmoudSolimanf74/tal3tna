class AppSettingsModel {
  AppSettingsModel({
    this.userName = '',
    this.isDarkMode = true,
    this.locale = 'ar',
    this.profileImagePath = '',
  });

  final String userName;
  final bool isDarkMode;
  final String locale;
  final String profileImagePath;

  AppSettingsModel copyWith({
    String? userName,
    bool? isDarkMode,
    String? locale,
    String? profileImagePath,
  }) {
    return AppSettingsModel(
      userName: userName ?? this.userName,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      locale: locale ?? this.locale,
      profileImagePath: profileImagePath ?? this.profileImagePath,
    );
  }

  Map<String, dynamic> toMap() => {
        'userName': userName,
        'isDarkMode': isDarkMode,
        'locale': locale,
        'profileImagePath': profileImagePath,
      };

  factory AppSettingsModel.fromMap(Map<dynamic, dynamic> map) {
    return AppSettingsModel(
      userName: map['userName'] as String? ?? '',
      isDarkMode: map['isDarkMode'] as bool? ?? true,
      locale: map['locale'] as String? ?? 'ar',
      profileImagePath: map['profileImagePath'] as String? ?? '',
    );
  }
}
