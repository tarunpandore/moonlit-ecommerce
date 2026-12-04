import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  const AddressModel({
    required this.id,
    required this.label,
    required this.line1,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String line1;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  Map<String, dynamic> toShippingJson() => {
        'label': label,
        'line1': line1,
        'city': city,
        'state': state,
        'postalCode': postalCode,
        'country': country,
      };

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? 'Home').toString(),
      line1: (json['line1'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      postalCode: (json['postal_code'] ?? '').toString(),
      country: (json['country'] ?? 'IN').toString(),
      isDefault: json['is_default'] == true,
    );
  }

  @override
  List<Object?> get props => [id, label, line1, city, state, postalCode, isDefault];
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.email,
    this.username,
    this.phoneNumber,
    this.role = 'customer',
  });

  final String id;
  final String email;
  final String? username;
  final String? phoneNumber;
  final String role;

  factory UserProfile.fromApi({
    required Map<String, dynamic> user,
    Map<String, dynamic>? profile,
  }) {
    return UserProfile(
      id: (user['id'] ?? profile?['id'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      username: profile?['username']?.toString(),
      phoneNumber: profile?['phone_number']?.toString(),
      role: (profile?['role'] ?? 'customer').toString(),
    );
  }

  @override
  List<Object?> get props => [id, email, username, phoneNumber, role];
}
