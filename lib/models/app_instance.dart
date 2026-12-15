class AppInstance {
  const AppInstance({
    required this.id,
    required this.environmentId,
    required this.name,
    required this.packageName,
    required this.version,
    required this.source,
    required this.status,
  });

  final int id;
  final String environmentId;
  final String name;
  final String packageName;
  final String? version;
  final String source;
  final String status;

  factory AppInstance.fromMap(Map<String, Object?> m) => AppInstance(
        id: m['id'] as int,
        environmentId: m['environment_id'] as String,
        name: m['instance_name'] as String,
        packageName: m['package_name'] as String,
        version: m['version'] as String?,
        source: (m['installation_source'] as String?) ?? '',
        status: (m['status'] as String?) ?? 'installed',
      );
}
