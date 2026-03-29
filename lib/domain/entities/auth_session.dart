import 'package:equatable/equatable.dart';

/// Logged-in user + bearer token from `/auth/login` and `/auth/register`.
class AuthSession extends Equatable {
  const AuthSession({
    required this.id,
    required this.email,
    required this.username,
    required this.accessToken,
  });

  final String id;
  final String email;
  final String username;
  final String accessToken;

  @override
  List<Object?> get props => [id, email, username, accessToken];
}
