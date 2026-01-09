class TimeRange {
  const TimeRange({required this.startMinutes, required this.endMinutes});

  final int startMinutes;
  final int endMinutes;

  Map<String, dynamic> toJson() {
    return {
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
    };
  }

  factory TimeRange.fromJson(Map<String, dynamic> json) {
    return TimeRange(
      startMinutes: (json['startMinutes'] as num).toInt(),
      endMinutes: (json['endMinutes'] as num).toInt(),
    );
  }
}

class DayAvailability {
  const DayAvailability({
    required this.startMinutes,
    required this.endMinutes,
    required this.breaks,
  });

  final int startMinutes;
  final int endMinutes;
  final List<TimeRange> breaks;

  DayAvailability copyWith({
    int? startMinutes,
    int? endMinutes,
    List<TimeRange>? breaks,
  }) {
    return DayAvailability(
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      breaks: breaks ?? this.breaks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
      'breaks': breaks.map((b) => b.toJson()).toList(),
    };
  }

  factory DayAvailability.fromJson(Map<String, dynamic> json) {
    return DayAvailability(
      startMinutes: (json['startMinutes'] as num).toInt(),
      endMinutes: (json['endMinutes'] as num).toInt(),
      breaks: (json['breaks'] as List<dynamic>)
          .map((b) => TimeRange.fromJson(Map<String, dynamic>.from(b)))
          .toList(),
    );
  }
}

class DateException {
  const DateException({required this.closed, this.customHours});

  final bool closed;
  final DayAvailability? customHours;

  Map<String, dynamic> toJson() {
    return {
      'closed': closed,
      'customHours': customHours?.toJson(),
    };
  }

  factory DateException.fromJson(Map<String, dynamic> json) {
    return DateException(
      closed: json['closed'] as bool,
      customHours: json['customHours'] == null
          ? null
          : DayAvailability.fromJson(
              Map<String, dynamic>.from(json['customHours'] as Map),
            ),
    );
  }
}

class Availability {
  const Availability({
    required this.weeklyRules,
    required this.exceptions,
  });

  final Map<int, DayAvailability> weeklyRules;
  final Map<String, DateException> exceptions;

  Availability copyWith({
    Map<int, DayAvailability>? weeklyRules,
    Map<String, DateException>? exceptions,
  }) {
    return Availability(
      weeklyRules: weeklyRules ?? this.weeklyRules,
      exceptions: exceptions ?? this.exceptions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weeklyRules': weeklyRules.map(
        (key, value) => MapEntry(key.toString(), value.toJson()),
      ),
      'exceptions': exceptions.map(
        (key, value) => MapEntry(key, value.toJson()),
      ),
    };
  }

  factory Availability.fromJson(Map<String, dynamic> json) {
    final weekly = (json['weeklyRules'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        int.parse(key),
        DayAvailability.fromJson(Map<String, dynamic>.from(value)),
      ),
    );
    final exceptions = (json['exceptions'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        key,
        DateException.fromJson(Map<String, dynamic>.from(value)),
      ),
    );
    return Availability(weeklyRules: weekly, exceptions: exceptions);
  }
}
