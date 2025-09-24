import 'package:json_annotation/json_annotation.dart';

part 'options.g.dart';

@JsonSerializable(includeIfNull: false)
class OptionStage {
  final String stageId;
  final String name;
  final String? desc;
  final int? position;
  final bool deleted;

  OptionStage({
    required this.stageId,
    required this.name,
    this.desc,
    this.position,
    required this.deleted,
  });

  factory OptionStage.fromJson(Map<String, dynamic> json) =>
      _$OptionStageFromJson(json);

  Map<String, dynamic> toJson() => _$OptionStageToJson(this);
}

@JsonSerializable(includeIfNull: false)
class Option {
  final String optionId;
  final String name;
  final String? desc;
  final bool deleted;
  final List<OptionStage> stages;

  Option({
    required this.optionId,
    required this.name,
    this.desc,
    required this.deleted,
    required this.stages,
  });

  factory Option.fromJson(Map<String, dynamic> json) => _$OptionFromJson(json);

  Map<String, dynamic> toJson() => _$OptionToJson(this);
}
