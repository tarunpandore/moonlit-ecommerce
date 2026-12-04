import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
    required this.slug,
    required this.name,
    required this.roomType,
  });

  final String slug;
  final String name;
  final String roomType;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      slug: (json['slug'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      roomType: (json['audience'] ?? 'desk').toString(),
    );
  }

  @override
  List<Object?> get props => [slug, name, roomType];
}
