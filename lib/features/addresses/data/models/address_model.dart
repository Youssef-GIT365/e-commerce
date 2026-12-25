import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  final String id;
  final String name;
  final String details;
  final String phone;
  final String city;

  const AddressModel({
    required this.id,
    required this.name,
    required this.details,
    required this.phone,
    required this.city,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Home').toString(),
      details: (json['details'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, details, phone, city];
}
