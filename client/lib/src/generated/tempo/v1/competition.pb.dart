// This is a generated file - do not edit.
//
// Generated from tempo/v1/competition.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'competition.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'competition.pbenum.dart';

/// A competition (meet).
class Competition extends $pb.GeneratedMessage {
  factory Competition({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? date,
    $core.String? location,
    $fixnum.Int64? revision,
    $core.Iterable<AgeGroup>? ageGroups,
    $core.bool? started,
    $core.bool? wasStarted,
  }) {
    final result = Competition._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (date != null) result.date = date;
    if (location != null) result.location = location;
    if (revision != null) result.revision = revision;
    if (ageGroups != null) result.ageGroups.addAll(ageGroups);
    if (started != null) result.started = started;
    if (wasStarted != null) result.wasStarted = wasStarted;
    return result;
  }

  Competition._();

  factory Competition.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Competition()..mergeFromBuffer(data, registry);
  factory Competition.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Competition()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Competition',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Competition.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'date')
    ..aOS(4, _omitFieldNames ? '' : 'location')
    ..aInt64(5, _omitFieldNames ? '' : 'revision')
    ..pPM<AgeGroup>(6, _omitFieldNames ? '' : 'ageGroups',
        subBuilder: AgeGroup.$_createMessage)
    ..aOB(7, _omitFieldNames ? '' : 'started')
    ..aOB(8, _omitFieldNames ? '' : 'wasStarted')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Competition clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Competition copyWith(void Function(Competition) updates) =>
      super.copyWith((message) => updates(message as Competition))
          as Competition;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Competition() / Competition.new instead')
  static Competition create() => Competition._();
  static $pb.GeneratedMessage $_createMessage() => Competition._();
  @$core.override
  Competition createEmptyInstance() => Competition._();
  @$core.pragma('dart2js:noInline')
  static Competition getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Competition>(
          Competition.$_createMessage);
  static Competition? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  /// ISO date, e.g. "2027-03-14". Empty if not set yet. Its year is the
  /// reference year for ages (age = year - birth year).
  @$pb.TagNumber(3)
  $core.String get date => $_getSZ(2);
  @$pb.TagNumber(3)
  set date($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDate() => $_has(2);
  @$pb.TagNumber(3)
  void clearDate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get location => $_getSZ(3);
  @$pb.TagNumber(4)
  set location($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLocation() => $_has(3);
  @$pb.TagNumber(4)
  void clearLocation() => $_clearField(4);

  /// Revision of the last change to this competition (incl. age groups).
  @$pb.TagNumber(5)
  $fixnum.Int64 get revision => $_getI64(4);
  @$pb.TagNumber(5)
  set revision($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRevision() => $_has(4);
  @$pb.TagNumber(5)
  void clearRevision() => $_clearField(5);

  /// Age groups, ordered from youngest to oldest. Each group is ranked
  /// separately per gender, i.e. a category is (age group, gender).
  /// Empty: everybody competes in one open group.
  @$pb.TagNumber(6)
  $pb.PbList<AgeGroup> get ageGroups => $_getList(5);

  /// False while the competition is set up: everything can be changed, and no
  /// results can be entered. True once it is running: the setup is locked
  /// (see api.proto).
  @$pb.TagNumber(7)
  $core.bool get started => $_getBF(6);
  @$pb.TagNumber(7)
  set started($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStarted() => $_has(6);
  @$pb.TagNumber(7)
  void clearStarted() => $_clearField(7);

  /// True once the competition has been started at least once; stays true after
  /// going back to setup. Tells "not started yet" from "paused for setup changes".
  @$pb.TagNumber(8)
  $core.bool get wasStarted => $_getBF(7);
  @$pb.TagNumber(8)
  set wasStarted($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasWasStarted() => $_has(7);
  @$pb.TagNumber(8)
  void clearWasStarted() => $_clearField(8);
}

/// Age range in years, both bounds inclusive. A missing bound means open.
class AgeGroup extends $pb.GeneratedMessage {
  factory AgeGroup({
    $core.int? minAge,
    $core.int? maxAge,
  }) {
    final result = AgeGroup._();
    if (minAge != null) result.minAge = minAge;
    if (maxAge != null) result.maxAge = maxAge;
    return result;
  }

  AgeGroup._();

  factory AgeGroup.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgeGroup()..mergeFromBuffer(data, registry);
  factory AgeGroup.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgeGroup()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AgeGroup',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: AgeGroup.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'minAge')
    ..aI(2, _omitFieldNames ? '' : 'maxAge')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgeGroup clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgeGroup copyWith(void Function(AgeGroup) updates) =>
      super.copyWith((message) => updates(message as AgeGroup)) as AgeGroup;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AgeGroup() / AgeGroup.new instead')
  static AgeGroup create() => AgeGroup._();
  static $pb.GeneratedMessage $_createMessage() => AgeGroup._();
  @$core.override
  AgeGroup createEmptyInstance() => AgeGroup._();
  @$core.pragma('dart2js:noInline')
  static AgeGroup getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AgeGroup>(AgeGroup.$_createMessage);
  static AgeGroup? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get minAge => $_getIZ(0);
  @$pb.TagNumber(1)
  set minAge($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMinAge() => $_has(0);
  @$pb.TagNumber(1)
  void clearMinAge() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get maxAge => $_getIZ(1);
  @$pb.TagNumber(2)
  set maxAge($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMaxAge() => $_has(1);
  @$pb.TagNumber(2)
  void clearMaxAge() => $_clearField(2);
}

/// One discipline of a competition, e.g. 50 m freestyle.
class Discipline extends $pb.GeneratedMessage {
  factory Discipline({
    $fixnum.Int64? id,
    $fixnum.Int64? competitionId,
    $core.int? distanceM,
    Stroke? stroke,
    $core.int? laneCount,
    $core.int? position,
    $fixnum.Int64? revision,
  }) {
    final result = Discipline._();
    if (id != null) result.id = id;
    if (competitionId != null) result.competitionId = competitionId;
    if (distanceM != null) result.distanceM = distanceM;
    if (stroke != null) result.stroke = stroke;
    if (laneCount != null) result.laneCount = laneCount;
    if (position != null) result.position = position;
    if (revision != null) result.revision = revision;
    return result;
  }

  Discipline._();

  factory Discipline.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Discipline()..mergeFromBuffer(data, registry);
  factory Discipline.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Discipline()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Discipline',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Discipline.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'competitionId')
    ..aI(3, _omitFieldNames ? '' : 'distanceM')
    ..aE<Stroke>(4, _omitFieldNames ? '' : 'stroke', enumValues: Stroke.values)
    ..aI(5, _omitFieldNames ? '' : 'laneCount')
    ..aI(6, _omitFieldNames ? '' : 'position')
    ..aInt64(7, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Discipline clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Discipline copyWith(void Function(Discipline) updates) =>
      super.copyWith((message) => updates(message as Discipline)) as Discipline;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Discipline() / Discipline.new instead')
  static Discipline create() => Discipline._();
  static $pb.GeneratedMessage $_createMessage() => Discipline._();
  @$core.override
  Discipline createEmptyInstance() => Discipline._();
  @$core.pragma('dart2js:noInline')
  static Discipline getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Discipline>(Discipline.$_createMessage);
  static Discipline? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get competitionId => $_getI64(1);
  @$pb.TagNumber(2)
  set competitionId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCompetitionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearCompetitionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get distanceM => $_getIZ(2);
  @$pb.TagNumber(3)
  set distanceM($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDistanceM() => $_has(2);
  @$pb.TagNumber(3)
  void clearDistanceM() => $_clearField(3);

  @$pb.TagNumber(4)
  Stroke get stroke => $_getN(3);
  @$pb.TagNumber(4)
  set stroke(Stroke value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasStroke() => $_has(3);
  @$pb.TagNumber(4)
  void clearStroke() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get laneCount => $_getIZ(4);
  @$pb.TagNumber(5)
  set laneCount($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLaneCount() => $_has(4);
  @$pb.TagNumber(5)
  void clearLaneCount() => $_clearField(5);

  /// Running order within the competition, starting at 0.
  @$pb.TagNumber(6)
  $core.int get position => $_getIZ(5);
  @$pb.TagNumber(6)
  set position($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPosition() => $_has(5);
  @$pb.TagNumber(6)
  void clearPosition() => $_clearField(6);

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
