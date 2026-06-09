class Branch {
  final int id;
  final String name;
  final String? address;
  final String? city;
  final String? phone;
  final bool isActive;

  Branch({required this.id, required this.name, this.address, this.city, this.phone, required this.isActive});

  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    address: json['address'],
    city: json['city'],
    phone: json['phone'],
    isActive: json['isActive'] ?? json['is_active'] == 1 || json['is_active'] == true,
  );
}

class Department {
  final int id;
  final String name;
  final String? description;
  final int? branchId;
  final bool isActive;

  Department({required this.id, required this.name, this.description, this.branchId, required this.isActive});

  factory Department.fromJson(Map<String, dynamic> json) => Department(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    description: json['description'],
    branchId: json['branchId'] ?? json['branch_id'],
    isActive: json['isActive'] ?? json['is_active'] == 1 || json['is_active'] == true,
  );
}

class Designation {
  final int id;
  final String name;
  final String? level;
  final bool isActive;

  Designation({required this.id, required this.name, this.level, required this.isActive});

  factory Designation.fromJson(Map<String, dynamic> json) => Designation(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    level: json['level'],
    isActive: json['isActive'] ?? json['is_active'] == 1 || json['is_active'] == true,
  );
}

class AppRole {
  final int id;
  final String name;
  final String slug;
  final List<String> permissions;

  AppRole({required this.id, required this.name, required this.slug, required this.permissions});

  factory AppRole.fromJson(Map<String, dynamic> json) => AppRole(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    slug: json['slug'] ?? '',
    permissions: json['permissions'] != null 
        ? List<String>.from(json['permissions']) 
        : [],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'slug': slug,
    'permissions': permissions,
  };
}
