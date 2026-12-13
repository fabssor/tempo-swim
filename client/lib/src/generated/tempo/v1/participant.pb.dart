// This is a generated file - do not edit.
//
// Generated from tempo/v1/participant.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'participant.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'participant.pbenum.dart';

/// A club of one competition. Names are unique per competition (ignoring case).
class Club extends $pb.GeneratedMessage {
  factory Club({
    $fixnum.Int64? id,
    $fixnum.Int64? competitionId,
    $core.String? name,
    $fixnum.Int64? revision,
  }) {
    final result = Club._();
    if (id != null) result.id = id;
    if (competitionId != null) result.competitionId = competitionId;
    if (name != null) result.name = name;
    if (revision != null) result.revision = revision;
    return result;
  }

  Club._();

  factory Club.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Club()..mergeFromBuffer(data, registry);
  factory Club.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Club()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Club',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Club.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'competitionId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aInt64(4, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Club clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Club copyWith(void Function(Club) updates) =>
      super.copyWith((message) => updates(message as Club)) as Club;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Club() / Club.new instead')
  static Club create() => Club._();
  static $pb.GeneratedMessage $_createMessage() => Club._();
  @$core.override
  Club createEmptyInstance() => Club._();
  @$core.pragma('dart2js:noInline')
  static Club getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Club>(Club.$_createMessage);
  static Club? _defaultInstance;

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
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get revision => $_getI64(3);
  @$pb.TagNumber(4)
  set revision($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevision() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevision() => $_clearField(4);
}

/// A swimmer of one competition. The category (age group, gender) is not
/// stored; clients derive it from birth year, gender and the age groups.
class Participant extends $pb.GeneratedMessage {
  factory Participant({
    $fixnum.Int64? id,
    $fixnum.Int64? competitionId,
    $core.String? firstName,
    $core.String? lastName,
    $core.int? birthYear,
    Gender? gender,
    $fixnum.Int64? clubId,
    $core.Iterable<$fixnum.Int64>? disciplineIds,
    $fixnum.Int64? revision,
  }) {
    final result = Participant._();
    if (id != null) result.id = id;
    if (competitionId != null) result.competitionId = competitionId;
    if (firstName != null) result.firstName = firstName;
    if (lastName != null) result.lastName = lastName;
    if (birthYear != null) result.birthYear = birthYear;
    if (gender != null) result.gender = gender;
    if (clubId != null) result.clubId = clubId;
    if (disciplineIds != null) result.disciplineIds.addAll(disciplineIds);
    if (revision != null) result.revision = revision;
    return result;
  }

  Participant._();

  factory Participant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Participant()..mergeFromBuffer(data, registry);
  factory Participant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Participant()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Participant',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Participant.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'competitionId')
    ..aOS(3, _omitFieldNames ? '' : 'firstName')
    ..aOS(4, _omitFieldNames ? '' : 'lastName')
    ..aI(5, _omitFieldNames ? '' : 'birthYear')
    ..aE<Gender>(6, _omitFieldNames ? '' : 'gender', enumValues: Gender.values)
    ..aInt64(7, _omitFieldNames ? '' : 'clubId')
    ..p<$fixnum.Int64>(
        8, _omitFieldNames ? '' : 'disciplineIds', $pb.PbFieldType.K6)
    ..aInt64(9, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Participant clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Participant copyWith(void Function(Participant) updates) =>
      super.copyWith((message) => updates(message as Participant))
          as Participant;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Participant() / Participant.new instead')
  static Participant create() => Participant._();
  static $pb.GeneratedMessage $_createMessage() => Participant._();
  @$core.override
  Participant createEmptyInstance() => Participant._();
  @$core.pragma('dart2js:noInline')
  static Participant getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Participant>(
          Participant.$_createMessage);
  static Participant? _defaultInstance;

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
  $core.String get firstName => $_getSZ(2);
  @$pb.TagNumber(3)
  set firstName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFirstName() => $_has(2);
  @$pb.TagNumber(3)
  void clearFirstName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get lastName => $_getSZ(3);
  @$pb.TagNumber(4)
  set lastName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLastName() => $_has(3);
  @$pb.TagNumber(4)
  void clearLastName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get birthYear => $_getIZ(4);
  @$pb.TagNumber(5)
  set birthYear($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBirthYear() => $_has(4);
  @$pb.TagNumber(5)
  void clearBirthYear() => $_clearField(5);

  @$pb.TagNumber(6)
  Gender get gender => $_getN(5);
  @$pb.TagNumber(6)
  set gender(Gender value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasGender() => $_has(5);
  @$pb.TagNumber(6)
  void clearGender() => $_clearField(6);

  /// 0: no club.
  @$pb.TagNumber(7)
  $fixnum.Int64 get clubId => $_getI64(6);
  @$pb.TagNumber(7)
  set clubId($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasClubId() => $_has(6);
  @$pb.TagNumber(7)
  void clearClubId() => $_clearField(7);

  /// Disciplines the participant is registered for, in running order.
  @$pb.TagNumber(8)
  $pb.PbList<$fixnum.Int64> get disciplineIds => $_getList(7);

  @$pb.TagNumber(9)
  $fixnum.Int64 get revision => $_getI64(8);
  @$pb.TagNumber(9)
  set revision($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasRevision() => $_has(8);
  @$pb.TagNumber(9)
  void clearRevision() => $_clearField(9);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
