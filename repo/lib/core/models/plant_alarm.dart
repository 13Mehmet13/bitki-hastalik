class PlantAlarm {
  final int id;
  final String plantName;
  final String alarmMessage;
  final int hour;
  final int minute;
  final List<int> weekdays;
  final bool enabled;

  const PlantAlarm({
    required this.id,
    required this.plantName,
    required this.alarmMessage,
    required this.hour,
    required this.minute,
    required this.weekdays,
    required this.enabled,
  });

  PlantAlarm copyWith({
    int? id,
    String? plantName,
    String? alarmMessage,
    int? hour,
    int? minute,
    List<int>? weekdays,
    bool? enabled,
  }) {
    return PlantAlarm(
      id: id ?? this.id,
      plantName: plantName ?? this.plantName,
      alarmMessage: alarmMessage ?? this.alarmMessage,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdays: weekdays ?? this.weekdays,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantName': plantName,
        'alarmMessage': alarmMessage,
        'hour': hour,
        'minute': minute,
        'weekdays': weekdays,
        'enabled': enabled,
      };

  factory PlantAlarm.fromJson(Map<String, dynamic> json) => PlantAlarm(
        id: json['id'] as int,
        plantName: json['plantName'] as String,
        alarmMessage:
            (json['alarmMessage'] as String?) ?? 'Bitkiyi sulama zamanı.',
        hour: json['hour'] as int,
        minute: json['minute'] as int,
        weekdays: (json['weekdays'] as List).cast<int>(),
        enabled: json['enabled'] as bool,
      );
}
