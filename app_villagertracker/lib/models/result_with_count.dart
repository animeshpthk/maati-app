import 'package:json_annotation/json_annotation.dart';
part 'result_with_count.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class ResultWithCount<T> {
  final int count;
  final List<T> items;

  ResultWithCount({required this.count, required this.items});
  factory ResultWithCount.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ResultWithCountFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ResultWithCountToJson(this, toJsonT);
}

@JsonSerializable(genericArgumentFactories: true)
class ResultWithCountAndFilters<T> {
  final int count;
  final List<T> data;

  ResultWithCountAndFilters({required this.count, required this.data});
  factory ResultWithCountAndFilters.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ResultWithCountAndFiltersFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ResultWithCountAndFiltersToJson(this, toJsonT);
}
