import 'package:cloud_firestore/cloud_firestore.dart';

class Staff {
  final String id;
  final String name;
  final String password;
  final String phone;
  final String email;

  Staff({required this.id, required this.name, required this.password, required this.phone,required this.email});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'password':password,
        'phone': phone,
        'email':email,
      };

  factory Staff.fromJson(Map<String, dynamic> json) => Staff(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        password:json['password']??'',
        phone: json['phone'] ?? '',
        email: json['email'] ?? '',
      );
}

class Customer {
  final String id;
  final String name;
  final String phoneNumber;
  final String password;
  final String email;

  // ---- company fields -------------------------------------------------
  final String companyName;
  final String companyPhone;
  final String companyEmail;
  final String companyAddress;

  // ---- staff ---------------------------------------------------------
  final List<Staff> staff;

  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.password,
    required this.email,
    required this.companyName,
    required this.companyPhone,
    required this.companyEmail,
    required this.companyAddress,
    required this.staff,
    required this.createdAt,
  });

  // --------------------------------------------------------------------
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phoneNumber': phoneNumber,
        'password': password,
        'email': email,
        'companyName': companyName,
        'companyPhone': companyPhone,
        'companyEmail': companyEmail,
        'companyAddress': companyAddress,
        'staff': staff.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  // --------------------------------------------------------------------
  factory Customer.fromJson(Map<String, dynamic> json) {
    var staffList = (json['staff'] as List<dynamic>?)
            ?.map((e) => Staff.fromJson(e as Map<String, dynamic>))
            .toList() ??
        <Staff>[];

    return Customer(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      password: json['password'] ?? '',
      email: json['email'] ?? '',
      companyName: json['companyName'] ?? '',
      companyPhone: json['companyPhone'] ?? '',
      companyEmail: json['companyEmail'] ?? '',
      companyAddress: json['companyAddress'] ?? '',
      staff: staffList,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  // --------------------------------------------------------------------
  factory Customer.fromFirestore(Map<String, dynamic> data, String documentId) {
    var staffList = (data['staff'] as List<dynamic>?)
            ?.map((e) => Staff.fromJson(e as Map<String, dynamic>))
            .toList() ??
        <Staff>[];

    return Customer(
      id: documentId,
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      password: data['password'] ?? '',
      email: data['email'] ?? '',
      companyName: data['companyName'] ?? '',
      companyPhone: data['companyPhone'] ?? '',
      companyEmail: data['companyEmail'] ?? '',
      companyAddress: data['companyAddress'] ?? '',
      staff: staffList,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  // --------------------------------------------------------------------
  Customer copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? password,
    String? email,
    String? companyName,
    String? companyPhone,
    String? companyEmail,
    String? companyAddress,
    List<Staff>? staff,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      password: password ?? this.password,
      email: email ?? this.email,
      companyName: companyName ?? this.companyName,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
      companyAddress: companyAddress ?? this.companyAddress,
      staff: staff ?? this.staff,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}