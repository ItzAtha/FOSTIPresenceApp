import 'package:freezed_annotation/freezed_annotation.dart';

part 'member_filter.freezed.dart';

@freezed
abstract class FilterIndexSelection with _$FilterIndexSelection {
  const factory FilterIndexSelection({int? divisionIndex, int? generationIndex}) =
  _FilterIndexSelection;
}

@freezed
abstract class MemberFilterQuery with _$MemberFilterQuery {
  const factory MemberFilterQuery({String? divisionName, String? generationName}) =
  _MemberFilterQuery;
}