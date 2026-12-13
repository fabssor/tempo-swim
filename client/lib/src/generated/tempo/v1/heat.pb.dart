// This is a generated file - do not edit.
//
// Generated from tempo/v1/heat.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'participant.pbenum.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// Heats and lanes of one discipline. Heats are formed per category (age
/// group and gender); categories are never mixed in a heat.
///
/// The heats of a discipline are a value list that is replaced as a whole
/// (like the age groups). Results refer to (participant, discipline), not to
/// heats, so heats can be reseeded or edited without losing anything.
class DisciplineHeats extends $pb.GeneratedMessage {
  factory DisciplineHeats({
    $fixnum.Int64? disciplineId,
    $fixnum.Int64? competitionId,
    $core.Iterable<Heat>? heats,
    $fixnum.Int64? revision,
  }) {
    final result = DisciplineHeats._();
    if (disciplineId != null) result.disciplineId = disciplineId;
    if (competitionId != null) result.competitionId = competitionId;
    if (heats != null) result.heats.addAll(heats);
    if (revision != null) result.revision = revision;
    return result;
  }

  DisciplineHeats._();

  factory DisciplineHeats.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineHeats()..mergeFromBuffer(data, registry);
  factory DisciplineHeats.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineHeats()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisciplineHeats',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: DisciplineHeats.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'disciplineId')
    ..aInt64(2, _omitFieldNames ? '' : 'competitionId')
    ..pPM<Heat>(3, _omitFieldNames ? '' : 'heats',
        subBuilder: Heat.$_createMessage)
    ..aInt64(4, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineHeats clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineHeats copyWith(void Function(DisciplineHeats) updates) =>
      super.copyWith((message) => updates(message as DisciplineHeats))
          as DisciplineHeats;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisciplineHeats() / DisciplineHeats.new instead')
  static DisciplineHeats create() => DisciplineHeats._();
  static $pb.GeneratedMessage $_createMessage() => DisciplineHeats._();
  @$core.override
  DisciplineHeats createEmptyInstance() => DisciplineHeats._();
  @$core.pragma('dart2js:noInline')
  static DisciplineHeats getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DisciplineHeats>(
          DisciplineHeats.$_createMessage);
  static DisciplineHeats? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get disciplineId => $_getI64(0);
  @$pb.TagNumber(1)
  set disciplineId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDisciplineId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDisciplineId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get competitionId => $_getI64(1);
  @$pb.TagNumber(2)
  set competitionId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCompetitionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearCompetitionId() => $_clearField(2);

  /// In running order. Empty: not seeded yet (or cleared).
  @$pb.TagNumber(3)
  $pb.PbList<Heat> get heats => $_getList(2);

  /// Revision of the last change to these heats; 0 if never seeded.
  @$pb.TagNumber(4)
  $fixnum.Int64 get revision => $_getI64(3);
  @$pb.TagNumber(4)
  set revision($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevision() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevision() => $_clearField(4);
}

class Heat extends $pb.GeneratedMessage {
  factory Heat({
    $core.int? number,
    $core.int? ageGroupIndex,
    $0.Gender? gender,
    $core.Iterable<LaneAssignment>? lanes,
  }) {
    final result = Heat._();
    if (number != null) result.number = number;
    if (ageGroupIndex != null) result.ageGroupIndex = ageGroupIndex;
    if (gender != null) result.gender = gender;
    if (lanes != null) result.lanes.addAll(lanes);
    return result;
  }

  Heat._();

  factory Heat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Heat()..mergeFromBuffer(data, registry);
  factory Heat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Heat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Heat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Heat.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'number')
    ..aI(2, _omitFieldNames ? '' : 'ageGroupIndex')
    ..aE<$0.Gender>(3, _omitFieldNames ? '' : 'gender',
        enumValues: $0.Gender.values)
    ..pPM<LaneAssignment>(4, _omitFieldNames ? '' : 'lanes',
        subBuilder: LaneAssignment.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Heat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Heat copyWith(void Function(Heat) updates) =>
      super.copyWith((message) => updates(message as Heat)) as Heat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Heat() / Heat.new instead')
  static Heat create() => Heat._();
  static $pb.GeneratedMessage $_createMessage() => Heat._();
  @$core.override
  Heat createEmptyInstance() => Heat._();
  @$core.pragma('dart2js:noInline')
  static Heat getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Heat>(Heat.$_createMessage);
  static Heat? _defaultInstance;

  /// 1-based position within the discipline. Set by the server from the order
  /// of the list; ignored in requests.
  @$pb.TagNumber(1)
  $core.int get number => $_getIZ(0);
  @$pb.TagNumber(1)
  set number($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNumber() => $_has(0);
  @$pb.TagNumber(1)
  void clearNumber() => $_clearField(1);

  /// The heat's category. Index into Competition.age_groups; 0 if the
  /// competition has no age groups (one open group).
  @$pb.TagNumber(2)
  $core.int get ageGroupIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set ageGroupIndex($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAgeGroupIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearAgeGroupIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $0.Gender get gender => $_getN(2);
  @$pb.TagNumber(3)
  set gender($0.Gender value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasGender() => $_has(2);
  @$pb.TagNumber(3)
  void clearGender() => $_clearField(3);

  /// Occupied lanes, sorted by lane. Free lanes are not listed.
  @$pb.TagNumber(4)
  $pb.PbList<LaneAssignment> get lanes => $_getList(3);
}

class LaneAssignment extends $pb.GeneratedMessage {
  factory LaneAssignment({
    $core.int? lane,
    $fixnum.Int64? participantId,
  }) {
    final result = LaneAssignment._();
    if (lane != null) result.lane = lane;
    if (participantId != null) result.participantId = participantId;
    return result;
  }

  LaneAssignment._();

  factory LaneAssignment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LaneAssignment()..mergeFromBuffer(data, registry);
  factory LaneAssignment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LaneAssignment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LaneAssignment',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: LaneAssignment.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'lane')
    ..aInt64(2, _omitFieldNames ? '' : 'participantId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LaneAssignment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LaneAssignment copyWith(void Function(LaneAssignment) updates) =>
      super.copyWith((message) => updates(message as LaneAssignment))
          as LaneAssignment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LaneAssignment() / LaneAssignment.new instead')
  static LaneAssignment create() => LaneAssignment._();
  static $pb.GeneratedMessage $_createMessage() => LaneAssignment._();
  @$core.override
  LaneAssignment createEmptyInstance() => LaneAssignment._();
  @$core.pragma('dart2js:noInline')
  static LaneAssignment getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LaneAssignment>(
          LaneAssignment.$_createMessage);
  static LaneAssignment? _defaultInstance;

  /// 1 .. Discipline.lane_count.
  @$pb.TagNumber(1)
  $core.int get lane => $_getIZ(0);
  @$pb.TagNumber(1)
  set lane($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLane() => $_has(0);
  @$pb.TagNumber(1)
  void clearLane() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get participantId => $_getI64(1);
  @$pb.TagNumber(2)
  set participantId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasParticipantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearParticipantId() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
