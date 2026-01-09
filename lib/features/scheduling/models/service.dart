enum ServiceType { haircut, haircutWash, perm, color }

String serviceTypeLabel(ServiceType type) {
  switch (type) {
    case ServiceType.haircut:
      return 'Haircut';
    case ServiceType.haircutWash:
      return 'Haircut + Wash';
    case ServiceType.perm:
      return 'Perm';
    case ServiceType.color:
      return 'Color';
  }
}

ServiceType serviceTypeFromString(String value) {
  return ServiceType.values.firstWhere(
    (e) => e.name == value,
    orElse: () => ServiceType.haircut,
  );
}

class Service {
  const Service({
    required this.id,
    required this.type,
    required this.name,
    required this.durationMinutes,
    required this.priceCents,
    required this.bufferMinutes,
  });

  final String id;
  final ServiceType type;
  final String name;
  final int durationMinutes;
  final int priceCents;
  final int bufferMinutes;

  Service copyWith({
    String? id,
    ServiceType? type,
    String? name,
    int? durationMinutes,
    int? priceCents,
    int? bufferMinutes,
  }) {
    return Service(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priceCents: priceCents ?? this.priceCents,
      bufferMinutes: bufferMinutes ?? this.bufferMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'name': name,
      'durationMinutes': durationMinutes,
      'priceCents': priceCents,
      'bufferMinutes': bufferMinutes,
    };
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String,
      type: serviceTypeFromString(json['type'] as String),
      name: json['name'] as String,
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      priceCents: (json['priceCents'] as num).toInt(),
      bufferMinutes: (json['bufferMinutes'] as num).toInt(),
    );
  }
}
