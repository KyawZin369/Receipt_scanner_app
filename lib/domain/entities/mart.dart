import 'package:equatable/equatable.dart';

/// A mart / store entry from the API (`GET /marts`, `POST /marts`).
class Mart extends Equatable {
  const Mart({
    required this.id,
    required this.name,
    this.description = '',
    this.logoUrl = '',
    this.createdAt = '',
  });

  final String id;
  final String name;
  final String description;
  final String logoUrl;
  final String createdAt;

  factory Mart.fromJson(Map<String, dynamic> json) {
    return Mart(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      logoUrl: json['logo_url'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name, description, logoUrl, createdAt];
}
