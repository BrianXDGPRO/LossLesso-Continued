import '../../domain/entities/setting.dart';

class SettingModel extends Setting {
  const SettingModel({
    required super.key,
    required super.value,
    required super.updatedAt,
  });

  factory SettingModel.fromMap(Map<String, Object?> map) {
    return SettingModel(
      key: map['key'] as String,
      value: map['value'] as String,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'key': key,
      'value': value,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory SettingModel.fromEntity(Setting setting) {
    return SettingModel(
      key: setting.key,
      value: setting.value,
      updatedAt: setting.updatedAt,
    );
  }
}
