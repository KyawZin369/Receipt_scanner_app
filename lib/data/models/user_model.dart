import 'package:hive_flutter/hive_flutter.dart';

part 'user_model.g.dart';

@HiveType(typeId: 2)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String displayName;

  @HiveField(3)
  String? avatarUrl;

  @HiveField(4)
  String? accessToken;

  @HiveField(5)
  String? refreshToken;

  @HiveField(6)
  DateTime? tokenExpiresAt;

  @HiveField(7)
  DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.accessToken,
    this.refreshToken,
    this.tokenExpiresAt,
    required this.createdAt,
  });

  bool get isTokenValid =>
      accessToken != null &&
      (tokenExpiresAt == null || tokenExpiresAt!.isAfter(DateTime.now()));
}
