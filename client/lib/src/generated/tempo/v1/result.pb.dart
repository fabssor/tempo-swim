// This is a generated file - do not edit.
//
// Generated from tempo/v1/result.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'result.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'result.pbenum.dart';

/// The final result of one participant in one discipline. It does not refer to
/// a heat, so heats can be reseeded or edited without losing results. Rankings
/// are not stored; clients derive them.
class Result extends $pb.GeneratedMessage {
  factory Result({
    $fixnum.Int64? competitionId,
    $fixnum.Int64? disciplineId,
    $fixnum.Int64? participantId,
    ResultStatus? status,
    $core.int? timeMs,
    $core.String? dsqReason,
    $fixnum.Int64? revision,
  }) {
    final result = Result._();
    if (competitionId != null) result.competitionId = competitionId;
    if (disciplineId != null) result.disciplineId = disciplineId;
    if (participantId != null) result.participantId = participantId;
    if (status != null) result.status = status;
    if (timeMs != null) result.timeMs = timeMs;
    if (dsqReason != null) result.dsqReason = dsqReason;
    if (revision != null) result.revision = revision;
    return result;
  }

  Result._();

  factory Result.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Result()..mergeFromBuffer(data, registry);
  factory Result.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Result()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Result',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Result.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..aInt64(2, _omitFieldNames ? '' : 'disciplineId')
    ..aInt64(3, _omitFieldNames ? '' : 'participantId')
    ..aE<ResultStatus>(4, _omitFieldNames ? '' : 'status',
        enumValues: ResultStatus.values)
    ..aI(5, _omitFieldNames ? '' : 'timeMs')
    ..aOS(6, _omitFieldNames ? '' : 'dsqReason')
    ..aInt64(7, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Result clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Result copyWith(void Function(Result) updates) =>
      super.copyWith((message) => updates(message as Result)) as Result;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Result() / Result.new instead')
  static Result create() => Result._();
  static $pb.GeneratedMessage $_createMessage() => Result._();
  @$core.override
  Result createEmptyInstance() => Result._();
  @$core.pragma('dart2js:noInline')
  static Result getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Result>(Result.$_createMessage);
  static Result? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get competitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set competitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetitionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get disciplineId => $_getI64(1);
  @$pb.TagNumber(2)
  set disciplineId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisciplineId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisciplineId() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get participantId => $_getI64(2);
  @$pb.TagNumber(3)
  set participantId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasParticipantId() => $_has(2);
  @$pb.TagNumber(3)
  void clearParticipantId() => $_clearField(3);

  @$pb.TagNumber(4)
  ResultStatus get status => $_getN(3);
  @$pb.TagNumber(4)
  set status(ResultStatus value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);

  /// Milliseconds, in full hundredths of a second. 0 unless status is OK.
  @$pb.TagNumber(5)
  $core.int get timeMs => $_getIZ(4);
  @$pb.TagNumber(5)
  set timeMs($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTimeMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearTimeMs() => $_clearField(5);

  /// Optional free text; empty unless status is DSQ.
  @$pb.TagNumber(6)
  $core.String get dsqReason => $_getSZ(5);
  @$pb.TagNumber(6)
  set dsqReason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDsqReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearDsqReason() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get revision => $_getI64(6);
  @$pb.TagNumber(7)
  set revision($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRevision() => $_has(6);
  @$pb.TagNumber(7)
  void clearRevision() => $_clearField(7);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
