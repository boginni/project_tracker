class DeviceEntity {
  final String id;
  final String name;
  final String platform;

  const DeviceEntity({
    required this.id,
    required this.name,
    this.platform = '',
  });
}
