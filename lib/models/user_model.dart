class UserModel {
  final int id;
  final String username;
  final int userType;
  final String mail;
  final String telephone;
  final String login;
  final String? legalForm;
  final String? lastConnection;
  final bool status;
  final bool isDeleted;

  UserModel({
    required this.id,
    required this.username,
    required this.userType,
    required this.mail,
    required this.telephone,
    required this.login,
    this.legalForm,
    this.lastConnection,
    required this.status,
    required this.isDeleted,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _toInt(json['id']) ?? 0,
      username: json['username']?.toString() ?? '',
      userType: _toInt(json['userType']) ?? 0,
      mail: json['mail']?.toString() ?? '',
      telephone: json['telephone']?.toString() ?? '',
      login: json['login']?.toString() ?? '',
      legalForm: json['legalForm']?.toString(),
      lastConnection: json['lastConnection']?.toString(),
      status: json['status'] is bool ? json['status'] : (json['status']?.toString() == 'true'),
      isDeleted: json['isDeleted'] is bool ? json['isDeleted'] : (json['isDeleted']?.toString() == 'true'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'userType': userType,
    'mail': mail,
    'telephone': telephone,
    'login': login,
    'legalForm': legalForm,
    'lastConnection': lastConnection,
    'status': status,
    'isDeleted': isDeleted,
  };

  /// Labels des types utilisateurs
  String get userTypeLabel {
    switch (userType) {
      case 1: return 'Administrateur';
      case 2: return 'Commercial';
      case 3: return 'Prescripteur';
      case 4: return 'Client';
      case 5: return 'Distributeur';
      default: return 'Utilisateur';
    }
  }

  /// Initiales pour l'avatar
  String get initials {
    final parts = username.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return username.isNotEmpty ? username[0].toUpperCase() : '?';
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}
