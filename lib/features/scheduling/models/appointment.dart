enum AppointmentStatus { booked, cancelled, completed }

AppointmentStatus appointmentStatusFromString(String value) {
  return AppointmentStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => AppointmentStatus.booked,
  );
}

class Appointment {
  const Appointment({
    required this.id,
    required this.serviceId,
    required this.startUtc,
    required this.durationMinutes,
    required this.clientName,
    this.clientPhone,
    this.notes,
    required this.status,
  });

  final String id;
  final String serviceId;
  final DateTime startUtc;
  final int durationMinutes;
  final String clientName;
  final String? clientPhone;
  final String? notes;
  final AppointmentStatus status;

  Appointment copyWith({
    String? id,
    String? serviceId,
    DateTime? startUtc,
    int? durationMinutes,
    String? clientName,
    String? clientPhone,
    String? notes,
    AppointmentStatus? status,
  }) {
    return Appointment(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      startUtc: startUtc ?? this.startUtc,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceId': serviceId,
      'startUtc': startUtc.toUtc().toIso8601String(),
      'durationMinutes': durationMinutes,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'notes': notes,
      'status': status.name,
    };
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as String,
      serviceId: json['serviceId'] as String,
      startUtc: DateTime.parse(json['startUtc'] as String).toUtc(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      clientName: json['clientName'] as String,
      clientPhone: json['clientPhone'] as String?,
      notes: json['notes'] as String?,
      status: appointmentStatusFromString(json['status'] as String),
    );
  }
}
