// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'result_with_count.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResultWithCount<T> _$ResultWithCountFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => ResultWithCount<T>(
  count: (json['count'] as num).toInt(),
  items: (json['items'] as List<dynamic>).map(fromJsonT).toList(),
  limit: (json['limit'] as num?)?.toInt(),
  page: (json['page'] as num?)?.toInt(),
);

Map<String, dynamic> _$ResultWithCountToJson<T>(
  ResultWithCount<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'count': instance.count,
  'items': instance.items.map(toJsonT).toList(),
  'limit': instance.limit,
  'page': instance.page,
};

ResultWithCountAndFilters<T> _$ResultWithCountAndFiltersFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => ResultWithCountAndFilters<T>(
  count: (json['count'] as num).toInt(),
  data: (json['data'] as List<dynamic>).map(fromJsonT).toList(),
  limit: (json['limit'] as num?)?.toInt(),
  page: (json['page'] as num?)?.toInt(),
);

Map<String, dynamic> _$ResultWithCountAndFiltersToJson<T>(
  ResultWithCountAndFilters<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'count': instance.count,
  'data': instance.data.map(toJsonT).toList(),
  'limit': instance.limit,
  'page': instance.page,
};
