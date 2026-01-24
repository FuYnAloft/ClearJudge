// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'runner_defs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RunnerProfile _$RunnerProfileFromJson(Map<String, dynamic> json) =>
    _RunnerProfile(
      id: json['id'] as String,
      base: json['base'] as String,
      name: json['name'] as String,
      type: $enumDecode(_$RunnerTypeEnumMap, json['type']),
      staticConfig: json['staticConfig'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$RunnerProfileToJson(_RunnerProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'base': instance.base,
      'name': instance.name,
      'type': _$RunnerTypeEnumMap[instance.type]!,
      'staticConfig': instance.staticConfig,
    };

const _$RunnerTypeEnumMap = {
  RunnerType.local: 'local',
  RunnerType.remote: 'remote',
};
