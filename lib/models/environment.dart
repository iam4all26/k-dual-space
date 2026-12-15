class Environment {
  const Environment({
    required this.id,
    required this.name,
    required this.icon,
    required this.status,
    required this.storagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String icon;
  final String status;
  final String storagePath;
  final int createdAt;
  final int updatedAt;

  /// Engine user ID. env_001 maps to user 0, env_002 to user 1, and so on.
  int get userId => (int.tryParse(id.replaceFirst('env_', '')) ?? 1) - 1;

  Environment copyWith({String? name, String? icon, String? status, int? updatedAt}) {
    return Environment(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      storagePath: storagePath,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'icon': icon,
        'status': status,
        'storage_path': storagePath,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory Environment.fromMap(Map<String, Object?> m) => Environment(
        id: m['id'] as String,
        name: m['name'] as String,
        icon: (m['icon'] as String?) ?? 'purple',
        status: (m['status'] as String?) ?? 'stopped',
        storagePath: m['storage_path'] as String,
        createdAt: m['created_at'] as int,
        updatedAt: m['updated_at'] as int,
      );
}
