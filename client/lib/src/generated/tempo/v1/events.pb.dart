// This is a generated file - do not edit.
//
// Generated from tempo/v1/events.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'competition.pb.dart' as $1;
import 'heat.pb.dart' as $0;
import 'participant.pb.dart' as $2;
import 'result.pb.dart' as $3;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

enum Event_Payload {
  hello,
  resyncRequired,
  competitionChanged,
  competitionDeleted,
  disciplineChanged,
  disciplineDeleted,
  disciplinesReordered,
  clubChanged,
  clubDeleted,
  participantChanged,
  participantDeleted,
  participantsImported,
  heatsChanged,
  resultChanged,
  resultDeleted,
  notSet
}

/// Live events sent over server-sent events (GET /api/v1/events).
///
/// Each SSE message carries one Event as proto3 JSON in its `data:` field.
/// Every change (one database transaction) produces exactly one event with a
/// new revision, sent as the SSE `id:`, so a reconnecting client can resume
/// with the `Last-Event-ID` header (or the `?since=<revision>` parameter).
class Event extends $pb.GeneratedMessage {
  factory Event({
    $fixnum.Int64? revision,
    $core.Iterable<$0.DisciplineHeats>? heats,
    Hello? hello,
    ResyncRequired? resyncRequired,
    CompetitionChanged? competitionChanged,
    CompetitionDeleted? competitionDeleted,
    DisciplineChanged? disciplineChanged,
    DisciplineDeleted? disciplineDeleted,
    DisciplinesReordered? disciplinesReordered,
    ClubChanged? clubChanged,
    ClubDeleted? clubDeleted,
    ParticipantChanged? participantChanged,
    ParticipantDeleted? participantDeleted,
    ParticipantsImported? participantsImported,
    HeatsChanged? heatsChanged,
    ResultChanged? resultChanged,
    ResultDeleted? resultDeleted,
  }) {
    final result = Event._();
    if (revision != null) result.revision = revision;
    if (heats != null) result.heats.addAll(heats);
    if (hello != null) result.hello = hello;
    if (resyncRequired != null) result.resyncRequired = resyncRequired;
    if (competitionChanged != null)
      result.competitionChanged = competitionChanged;
    if (competitionDeleted != null)
      result.competitionDeleted = competitionDeleted;
    if (disciplineChanged != null) result.disciplineChanged = disciplineChanged;
    if (disciplineDeleted != null) result.disciplineDeleted = disciplineDeleted;
    if (disciplinesReordered != null)
      result.disciplinesReordered = disciplinesReordered;
    if (clubChanged != null) result.clubChanged = clubChanged;
    if (clubDeleted != null) result.clubDeleted = clubDeleted;
    if (participantChanged != null)
      result.participantChanged = participantChanged;
    if (participantDeleted != null)
      result.participantDeleted = participantDeleted;
    if (participantsImported != null)
      result.participantsImported = participantsImported;
    if (heatsChanged != null) result.heatsChanged = heatsChanged;
    if (resultChanged != null) result.resultChanged = resultChanged;
    if (resultDeleted != null) result.resultDeleted = resultDeleted;
    return result;
  }

  Event._();

  factory Event.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Event()..mergeFromBuffer(data, registry);
  factory Event.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Event()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, Event_Payload> _Event_PayloadByTag = {
    10: Event_Payload.hello,
    11: Event_Payload.resyncRequired,
    20: Event_Payload.competitionChanged,
    21: Event_Payload.competitionDeleted,
    30: Event_Payload.disciplineChanged,
    31: Event_Payload.disciplineDeleted,
    32: Event_Payload.disciplinesReordered,
    40: Event_Payload.clubChanged,
    41: Event_Payload.clubDeleted,
    50: Event_Payload.participantChanged,
    51: Event_Payload.participantDeleted,
    52: Event_Payload.participantsImported,
    60: Event_Payload.heatsChanged,
    70: Event_Payload.resultChanged,
    71: Event_Payload.resultDeleted,
    0: Event_Payload.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Event',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Event.$_createMessage)
    ..oo(0, [10, 11, 20, 21, 30, 31, 32, 40, 41, 50, 51, 52, 60, 70, 71])
    ..aInt64(1, _omitFieldNames ? '' : 'revision')
    ..pPM<$0.DisciplineHeats>(2, _omitFieldNames ? '' : 'heats',
        subBuilder: $0.DisciplineHeats.$_createMessage)
    ..aOM<Hello>(10, _omitFieldNames ? '' : 'hello',
        subBuilder: Hello.$_createMessage)
    ..aOM<ResyncRequired>(11, _omitFieldNames ? '' : 'resyncRequired',
        subBuilder: ResyncRequired.$_createMessage)
    ..aOM<CompetitionChanged>(20, _omitFieldNames ? '' : 'competitionChanged',
        subBuilder: CompetitionChanged.$_createMessage)
    ..aOM<CompetitionDeleted>(21, _omitFieldNames ? '' : 'competitionDeleted',
        subBuilder: CompetitionDeleted.$_createMessage)
    ..aOM<DisciplineChanged>(30, _omitFieldNames ? '' : 'disciplineChanged',
        subBuilder: DisciplineChanged.$_createMessage)
    ..aOM<DisciplineDeleted>(31, _omitFieldNames ? '' : 'disciplineDeleted',
        subBuilder: DisciplineDeleted.$_createMessage)
    ..aOM<DisciplinesReordered>(
        32, _omitFieldNames ? '' : 'disciplinesReordered',
        subBuilder: DisciplinesReordered.$_createMessage)
    ..aOM<ClubChanged>(40, _omitFieldNames ? '' : 'clubChanged',
        subBuilder: ClubChanged.$_createMessage)
    ..aOM<ClubDeleted>(41, _omitFieldNames ? '' : 'clubDeleted',
        subBuilder: ClubDeleted.$_createMessage)
    ..aOM<ParticipantChanged>(50, _omitFieldNames ? '' : 'participantChanged',
        subBuilder: ParticipantChanged.$_createMessage)
    ..aOM<ParticipantDeleted>(51, _omitFieldNames ? '' : 'participantDeleted',
        subBuilder: ParticipantDeleted.$_createMessage)
    ..aOM<ParticipantsImported>(
        52, _omitFieldNames ? '' : 'participantsImported',
        subBuilder: ParticipantsImported.$_createMessage)
    ..aOM<HeatsChanged>(60, _omitFieldNames ? '' : 'heatsChanged',
        subBuilder: HeatsChanged.$_createMessage)
    ..aOM<ResultChanged>(70, _omitFieldNames ? '' : 'resultChanged',
        subBuilder: ResultChanged.$_createMessage)
    ..aOM<ResultDeleted>(71, _omitFieldNames ? '' : 'resultDeleted',
        subBuilder: ResultDeleted.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Event clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Event copyWith(void Function(Event) updates) =>
      super.copyWith((message) => updates(message as Event)) as Event;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Event() / Event.new instead')
  static Event create() => Event._();
  static $pb.GeneratedMessage $_createMessage() => Event._();
  @$core.override
  Event createEmptyInstance() => Event._();
  @$core.pragma('dart2js:noInline')
  static Event getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Event>(Event.$_createMessage);
  static Event? _defaultInstance;

  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(20)
  @$pb.TagNumber(21)
  @$pb.TagNumber(30)
  @$pb.TagNumber(31)
  @$pb.TagNumber(32)
  @$pb.TagNumber(40)
  @$pb.TagNumber(41)
  @$pb.TagNumber(50)
  @$pb.TagNumber(51)
  @$pb.TagNumber(52)
  @$pb.TagNumber(60)
  @$pb.TagNumber(70)
  @$pb.TagNumber(71)
  Event_Payload whichPayload() => _Event_PayloadByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(20)
  @$pb.TagNumber(21)
  @$pb.TagNumber(30)
  @$pb.TagNumber(31)
  @$pb.TagNumber(32)
  @$pb.TagNumber(40)
  @$pb.TagNumber(41)
  @$pb.TagNumber(50)
  @$pb.TagNumber(51)
  @$pb.TagNumber(52)
  @$pb.TagNumber(60)
  @$pb.TagNumber(70)
  @$pb.TagNumber(71)
  void clearPayload() => $_clearField($_whichOneof(0));

  /// Revision created by this change. 0 for meta events (hello, resync).
  @$pb.TagNumber(1)
  $fixnum.Int64 get revision => $_getI64(0);
  @$pb.TagNumber(1)
  set revision($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRevision() => $_has(0);
  @$pb.TagNumber(1)
  void clearRevision() => $_clearField(1);

  /// Heats that this change rewrote on the side, in full: e.g. a swimmer was
  /// deleted and lost their lanes. Apply them together with the payload.
  /// (HeatsChanged carries its heats in the payload.)
  @$pb.TagNumber(2)
  $pb.PbList<$0.DisciplineHeats> get heats => $_getList(1);

  /// Meta events
  @$pb.TagNumber(10)
  Hello get hello => $_getN(2);
  @$pb.TagNumber(10)
  set hello(Hello value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasHello() => $_has(2);
  @$pb.TagNumber(10)
  void clearHello() => $_clearField(10);
  @$pb.TagNumber(10)
  Hello ensureHello() => $_ensure(2);

  @$pb.TagNumber(11)
  ResyncRequired get resyncRequired => $_getN(3);
  @$pb.TagNumber(11)
  set resyncRequired(ResyncRequired value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasResyncRequired() => $_has(3);
  @$pb.TagNumber(11)
  void clearResyncRequired() => $_clearField(11);
  @$pb.TagNumber(11)
  ResyncRequired ensureResyncRequired() => $_ensure(3);

  /// Data change events
  @$pb.TagNumber(20)
  CompetitionChanged get competitionChanged => $_getN(4);
  @$pb.TagNumber(20)
  set competitionChanged(CompetitionChanged value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasCompetitionChanged() => $_has(4);
  @$pb.TagNumber(20)
  void clearCompetitionChanged() => $_clearField(20);
  @$pb.TagNumber(20)
  CompetitionChanged ensureCompetitionChanged() => $_ensure(4);

  @$pb.TagNumber(21)
  CompetitionDeleted get competitionDeleted => $_getN(5);
  @$pb.TagNumber(21)
  set competitionDeleted(CompetitionDeleted value) => $_setField(21, value);
  @$pb.TagNumber(21)
  $core.bool hasCompetitionDeleted() => $_has(5);
  @$pb.TagNumber(21)
  void clearCompetitionDeleted() => $_clearField(21);
  @$pb.TagNumber(21)
  CompetitionDeleted ensureCompetitionDeleted() => $_ensure(5);

  @$pb.TagNumber(30)
  DisciplineChanged get disciplineChanged => $_getN(6);
  @$pb.TagNumber(30)
  set disciplineChanged(DisciplineChanged value) => $_setField(30, value);
  @$pb.TagNumber(30)
  $core.bool hasDisciplineChanged() => $_has(6);
  @$pb.TagNumber(30)
  void clearDisciplineChanged() => $_clearField(30);
  @$pb.TagNumber(30)
  DisciplineChanged ensureDisciplineChanged() => $_ensure(6);

  @$pb.TagNumber(31)
  DisciplineDeleted get disciplineDeleted => $_getN(7);
  @$pb.TagNumber(31)
  set disciplineDeleted(DisciplineDeleted value) => $_setField(31, value);
  @$pb.TagNumber(31)
  $core.bool hasDisciplineDeleted() => $_has(7);
  @$pb.TagNumber(31)
  void clearDisciplineDeleted() => $_clearField(31);
  @$pb.TagNumber(31)
  DisciplineDeleted ensureDisciplineDeleted() => $_ensure(7);

  @$pb.TagNumber(32)
  DisciplinesReordered get disciplinesReordered => $_getN(8);
  @$pb.TagNumber(32)
  set disciplinesReordered(DisciplinesReordered value) => $_setField(32, value);
  @$pb.TagNumber(32)
  $core.bool hasDisciplinesReordered() => $_has(8);
  @$pb.TagNumber(32)
  void clearDisciplinesReordered() => $_clearField(32);
  @$pb.TagNumber(32)
  DisciplinesReordered ensureDisciplinesReordered() => $_ensure(8);

  @$pb.TagNumber(40)
  ClubChanged get clubChanged => $_getN(9);
  @$pb.TagNumber(40)
  set clubChanged(ClubChanged value) => $_setField(40, value);
  @$pb.TagNumber(40)
  $core.bool hasClubChanged() => $_has(9);
  @$pb.TagNumber(40)
  void clearClubChanged() => $_clearField(40);
  @$pb.TagNumber(40)
  ClubChanged ensureClubChanged() => $_ensure(9);

  @$pb.TagNumber(41)
  ClubDeleted get clubDeleted => $_getN(10);
  @$pb.TagNumber(41)
  set clubDeleted(ClubDeleted value) => $_setField(41, value);
  @$pb.TagNumber(41)
  $core.bool hasClubDeleted() => $_has(10);
  @$pb.TagNumber(41)
  void clearClubDeleted() => $_clearField(41);
  @$pb.TagNumber(41)
  ClubDeleted ensureClubDeleted() => $_ensure(10);

  @$pb.TagNumber(50)
  ParticipantChanged get participantChanged => $_getN(11);
  @$pb.TagNumber(50)
  set participantChanged(ParticipantChanged value) => $_setField(50, value);
  @$pb.TagNumber(50)
  $core.bool hasParticipantChanged() => $_has(11);
  @$pb.TagNumber(50)
  void clearParticipantChanged() => $_clearField(50);
  @$pb.TagNumber(50)
  ParticipantChanged ensureParticipantChanged() => $_ensure(11);

  @$pb.TagNumber(51)
  ParticipantDeleted get participantDeleted => $_getN(12);
  @$pb.TagNumber(51)
  set participantDeleted(ParticipantDeleted value) => $_setField(51, value);
  @$pb.TagNumber(51)
  $core.bool hasParticipantDeleted() => $_has(12);
  @$pb.TagNumber(51)
  void clearParticipantDeleted() => $_clearField(51);
  @$pb.TagNumber(51)
  ParticipantDeleted ensureParticipantDeleted() => $_ensure(12);

  @$pb.TagNumber(52)
  ParticipantsImported get participantsImported => $_getN(13);
  @$pb.TagNumber(52)
  set participantsImported(ParticipantsImported value) => $_setField(52, value);
  @$pb.TagNumber(52)
  $core.bool hasParticipantsImported() => $_has(13);
  @$pb.TagNumber(52)
  void clearParticipantsImported() => $_clearField(52);
  @$pb.TagNumber(52)
  ParticipantsImported ensureParticipantsImported() => $_ensure(13);

  @$pb.TagNumber(60)
  HeatsChanged get heatsChanged => $_getN(14);
  @$pb.TagNumber(60)
  set heatsChanged(HeatsChanged value) => $_setField(60, value);
  @$pb.TagNumber(60)
  $core.bool hasHeatsChanged() => $_has(14);
  @$pb.TagNumber(60)
  void clearHeatsChanged() => $_clearField(60);
  @$pb.TagNumber(60)
  HeatsChanged ensureHeatsChanged() => $_ensure(14);

  @$pb.TagNumber(70)
  ResultChanged get resultChanged => $_getN(15);
  @$pb.TagNumber(70)
  set resultChanged(ResultChanged value) => $_setField(70, value);
  @$pb.TagNumber(70)
  $core.bool hasResultChanged() => $_has(15);
  @$pb.TagNumber(70)
  void clearResultChanged() => $_clearField(70);
  @$pb.TagNumber(70)
  ResultChanged ensureResultChanged() => $_ensure(15);

  @$pb.TagNumber(71)
  ResultDeleted get resultDeleted => $_getN(16);
  @$pb.TagNumber(71)
  set resultDeleted(ResultDeleted value) => $_setField(71, value);
  @$pb.TagNumber(71)
  $core.bool hasResultDeleted() => $_has(16);
  @$pb.TagNumber(71)
  void clearResultDeleted() => $_clearField(71);
  @$pb.TagNumber(71)
  ResultDeleted ensureResultDeleted() => $_ensure(16);
}

/// First event on every new stream.
class Hello extends $pb.GeneratedMessage {
  factory Hello({
    $core.String? instanceId,
    $fixnum.Int64? revision,
  }) {
    final result = Hello._();
    if (instanceId != null) result.instanceId = instanceId;
    if (revision != null) result.revision = revision;
    return result;
  }

  Hello._();

  factory Hello.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Hello()..mergeFromBuffer(data, registry);
  factory Hello.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Hello()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Hello',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: Hello.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'instanceId')
    ..aInt64(2, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Hello clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Hello copyWith(void Function(Hello) updates) =>
      super.copyWith((message) => updates(message as Hello)) as Hello;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Hello() / Hello.new instead')
  static Hello create() => Hello._();
  static $pb.GeneratedMessage $_createMessage() => Hello._();
  @$core.override
  Hello createEmptyInstance() => Hello._();
  @$core.pragma('dart2js:noInline')
  static Hello getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Hello>(Hello.$_createMessage);
  static Hello? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get instanceId => $_getSZ(0);
  @$pb.TagNumber(1)
  set instanceId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInstanceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInstanceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get revision => $_getI64(1);
  @$pb.TagNumber(2)
  set revision($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRevision() => $_has(1);
  @$pb.TagNumber(2)
  void clearRevision() => $_clearField(2);
}

/// The server cannot replay all events since the client's last revision
/// (too old, or a different server instance). Reload all data.
class ResyncRequired extends $pb.GeneratedMessage {
  factory ResyncRequired() => ResyncRequired._();

  ResyncRequired._();

  factory ResyncRequired.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResyncRequired()..mergeFromBuffer(data, registry);
  factory ResyncRequired.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResyncRequired()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResyncRequired',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ResyncRequired.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResyncRequired clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResyncRequired copyWith(void Function(ResyncRequired) updates) =>
      super.copyWith((message) => updates(message as ResyncRequired))
          as ResyncRequired;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResyncRequired() / ResyncRequired.new instead')
  static ResyncRequired create() => ResyncRequired._();
  static $pb.GeneratedMessage $_createMessage() => ResyncRequired._();
  @$core.override
  ResyncRequired createEmptyInstance() => ResyncRequired._();
  @$core.pragma('dart2js:noInline')
  static ResyncRequired getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResyncRequired>(
          ResyncRequired.$_createMessage);
  static ResyncRequired? _defaultInstance;
}

/// A competition (or its age groups) was created or updated. Full new state.
class CompetitionChanged extends $pb.GeneratedMessage {
  factory CompetitionChanged({
    $1.Competition? competition,
  }) {
    final result = CompetitionChanged._();
    if (competition != null) result.competition = competition;
    return result;
  }

  CompetitionChanged._();

  factory CompetitionChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionChanged()..mergeFromBuffer(data, registry);
  factory CompetitionChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompetitionChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CompetitionChanged.$_createMessage)
    ..aOM<$1.Competition>(1, _omitFieldNames ? '' : 'competition',
        subBuilder: $1.Competition.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionChanged copyWith(void Function(CompetitionChanged) updates) =>
      super.copyWith((message) => updates(message as CompetitionChanged))
          as CompetitionChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CompetitionChanged() / CompetitionChanged.new instead')
  static CompetitionChanged create() => CompetitionChanged._();
  static $pb.GeneratedMessage $_createMessage() => CompetitionChanged._();
  @$core.override
  CompetitionChanged createEmptyInstance() => CompetitionChanged._();
  @$core.pragma('dart2js:noInline')
  static CompetitionChanged getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompetitionChanged>(
          CompetitionChanged.$_createMessage);
  static CompetitionChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $1.Competition get competition => $_getN(0);
  @$pb.TagNumber(1)
  set competition($1.Competition value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetition() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetition() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.Competition ensureCompetition() => $_ensure(0);
}

/// A competition and everything in it was deleted.
class CompetitionDeleted extends $pb.GeneratedMessage {
  factory CompetitionDeleted({
    $fixnum.Int64? competitionId,
  }) {
    final result = CompetitionDeleted._();
    if (competitionId != null) result.competitionId = competitionId;
    return result;
  }

  CompetitionDeleted._();

  factory CompetitionDeleted.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionDeleted()..mergeFromBuffer(data, registry);
  factory CompetitionDeleted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionDeleted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompetitionDeleted',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CompetitionDeleted.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionDeleted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionDeleted copyWith(void Function(CompetitionDeleted) updates) =>
      super.copyWith((message) => updates(message as CompetitionDeleted))
          as CompetitionDeleted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CompetitionDeleted() / CompetitionDeleted.new instead')
  static CompetitionDeleted create() => CompetitionDeleted._();
  static $pb.GeneratedMessage $_createMessage() => CompetitionDeleted._();
  @$core.override
  CompetitionDeleted createEmptyInstance() => CompetitionDeleted._();
  @$core.pragma('dart2js:noInline')
  static CompetitionDeleted getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompetitionDeleted>(
          CompetitionDeleted.$_createMessage);
  static CompetitionDeleted? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get competitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set competitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetitionId() => $_clearField(1);
}

/// A discipline was created or updated. Full new state.
class DisciplineChanged extends $pb.GeneratedMessage {
  factory DisciplineChanged({
    $1.Discipline? discipline,
  }) {
    final result = DisciplineChanged._();
    if (discipline != null) result.discipline = discipline;
    return result;
  }

  DisciplineChanged._();

  factory DisciplineChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineChanged()..mergeFromBuffer(data, registry);
  factory DisciplineChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisciplineChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: DisciplineChanged.$_createMessage)
    ..aOM<$1.Discipline>(1, _omitFieldNames ? '' : 'discipline',
        subBuilder: $1.Discipline.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineChanged copyWith(void Function(DisciplineChanged) updates) =>
      super.copyWith((message) => updates(message as DisciplineChanged))
          as DisciplineChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisciplineChanged() / DisciplineChanged.new instead')
  static DisciplineChanged create() => DisciplineChanged._();
  static $pb.GeneratedMessage $_createMessage() => DisciplineChanged._();
  @$core.override
  DisciplineChanged createEmptyInstance() => DisciplineChanged._();
  @$core.pragma('dart2js:noInline')
  static DisciplineChanged getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DisciplineChanged>(
          DisciplineChanged.$_createMessage);
  static DisciplineChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $1.Discipline get discipline => $_getN(0);
  @$pb.TagNumber(1)
  set discipline($1.Discipline value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDiscipline() => $_has(0);
  @$pb.TagNumber(1)
  void clearDiscipline() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.Discipline ensureDiscipline() => $_ensure(0);
}

class DisciplineDeleted extends $pb.GeneratedMessage {
  factory DisciplineDeleted({
    $fixnum.Int64? competitionId,
    $fixnum.Int64? disciplineId,
  }) {
    final result = DisciplineDeleted._();
    if (competitionId != null) result.competitionId = competitionId;
    if (disciplineId != null) result.disciplineId = disciplineId;
    return result;
  }

  DisciplineDeleted._();

  factory DisciplineDeleted.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineDeleted()..mergeFromBuffer(data, registry);
  factory DisciplineDeleted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineDeleted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisciplineDeleted',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: DisciplineDeleted.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..aInt64(2, _omitFieldNames ? '' : 'disciplineId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineDeleted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineDeleted copyWith(void Function(DisciplineDeleted) updates) =>
      super.copyWith((message) => updates(message as DisciplineDeleted))
          as DisciplineDeleted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisciplineDeleted() / DisciplineDeleted.new instead')
  static DisciplineDeleted create() => DisciplineDeleted._();
  static $pb.GeneratedMessage $_createMessage() => DisciplineDeleted._();
  @$core.override
  DisciplineDeleted createEmptyInstance() => DisciplineDeleted._();
  @$core.pragma('dart2js:noInline')
  static DisciplineDeleted getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DisciplineDeleted>(
          DisciplineDeleted.$_createMessage);
  static DisciplineDeleted? _defaultInstance;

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
}

/// New running order; positions follow the order of discipline_ids.
class DisciplinesReordered extends $pb.GeneratedMessage {
  factory DisciplinesReordered({
    $fixnum.Int64? competitionId,
    $core.Iterable<$fixnum.Int64>? disciplineIds,
  }) {
    final result = DisciplinesReordered._();
    if (competitionId != null) result.competitionId = competitionId;
    if (disciplineIds != null) result.disciplineIds.addAll(disciplineIds);
    return result;
  }

  DisciplinesReordered._();

  factory DisciplinesReordered.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplinesReordered()..mergeFromBuffer(data, registry);
  factory DisciplinesReordered.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplinesReordered()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisciplinesReordered',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: DisciplinesReordered.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..p<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'disciplineIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplinesReordered clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplinesReordered copyWith(void Function(DisciplinesReordered) updates) =>
      super.copyWith((message) => updates(message as DisciplinesReordered))
          as DisciplinesReordered;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DisciplinesReordered() / DisciplinesReordered.new instead')
  static DisciplinesReordered create() => DisciplinesReordered._();
  static $pb.GeneratedMessage $_createMessage() => DisciplinesReordered._();
  @$core.override
  DisciplinesReordered createEmptyInstance() => DisciplinesReordered._();
  @$core.pragma('dart2js:noInline')
  static DisciplinesReordered getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DisciplinesReordered>(
          DisciplinesReordered.$_createMessage);
  static DisciplinesReordered? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get competitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set competitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetitionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$fixnum.Int64> get disciplineIds => $_getList(1);
}

/// A club was created or renamed. Full new state.
class ClubChanged extends $pb.GeneratedMessage {
  factory ClubChanged({
    $2.Club? club,
  }) {
    final result = ClubChanged._();
    if (club != null) result.club = club;
    return result;
  }

  ClubChanged._();

  factory ClubChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClubChanged()..mergeFromBuffer(data, registry);
  factory ClubChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClubChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClubChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ClubChanged.$_createMessage)
    ..aOM<$2.Club>(1, _omitFieldNames ? '' : 'club',
        subBuilder: $2.Club.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClubChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClubChanged copyWith(void Function(ClubChanged) updates) =>
      super.copyWith((message) => updates(message as ClubChanged))
          as ClubChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClubChanged() / ClubChanged.new instead')
  static ClubChanged create() => ClubChanged._();
  static $pb.GeneratedMessage $_createMessage() => ClubChanged._();
  @$core.override
  ClubChanged createEmptyInstance() => ClubChanged._();
  @$core.pragma('dart2js:noInline')
  static ClubChanged getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ClubChanged>(
          ClubChanged.$_createMessage);
  static ClubChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $2.Club get club => $_getN(0);
  @$pb.TagNumber(1)
  set club($2.Club value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasClub() => $_has(0);
  @$pb.TagNumber(1)
  void clearClub() => $_clearField(1);
  @$pb.TagNumber(1)
  $2.Club ensureClub() => $_ensure(0);
}

class ClubDeleted extends $pb.GeneratedMessage {
  factory ClubDeleted({
    $fixnum.Int64? competitionId,
    $fixnum.Int64? clubId,
  }) {
    final result = ClubDeleted._();
    if (competitionId != null) result.competitionId = competitionId;
    if (clubId != null) result.clubId = clubId;
    return result;
  }

  ClubDeleted._();

  factory ClubDeleted.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClubDeleted()..mergeFromBuffer(data, registry);
  factory ClubDeleted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClubDeleted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClubDeleted',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ClubDeleted.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..aInt64(2, _omitFieldNames ? '' : 'clubId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClubDeleted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClubDeleted copyWith(void Function(ClubDeleted) updates) =>
      super.copyWith((message) => updates(message as ClubDeleted))
          as ClubDeleted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClubDeleted() / ClubDeleted.new instead')
  static ClubDeleted create() => ClubDeleted._();
  static $pb.GeneratedMessage $_createMessage() => ClubDeleted._();
  @$core.override
  ClubDeleted createEmptyInstance() => ClubDeleted._();
  @$core.pragma('dart2js:noInline')
  static ClubDeleted getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ClubDeleted>(
          ClubDeleted.$_createMessage);
  static ClubDeleted? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get competitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set competitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetitionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get clubId => $_getI64(1);
  @$pb.TagNumber(2)
  set clubId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClubId() => $_has(1);
  @$pb.TagNumber(2)
  void clearClubId() => $_clearField(2);
}

/// A participant was created, updated or (un)registered. Full new state.
class ParticipantChanged extends $pb.GeneratedMessage {
  factory ParticipantChanged({
    $2.Participant? participant,
  }) {
    final result = ParticipantChanged._();
    if (participant != null) result.participant = participant;
    return result;
  }

  ParticipantChanged._();

  factory ParticipantChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantChanged()..mergeFromBuffer(data, registry);
  factory ParticipantChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParticipantChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ParticipantChanged.$_createMessage)
    ..aOM<$2.Participant>(1, _omitFieldNames ? '' : 'participant',
        subBuilder: $2.Participant.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantChanged copyWith(void Function(ParticipantChanged) updates) =>
      super.copyWith((message) => updates(message as ParticipantChanged))
          as ParticipantChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ParticipantChanged() / ParticipantChanged.new instead')
  static ParticipantChanged create() => ParticipantChanged._();
  static $pb.GeneratedMessage $_createMessage() => ParticipantChanged._();
  @$core.override
  ParticipantChanged createEmptyInstance() => ParticipantChanged._();
  @$core.pragma('dart2js:noInline')
  static ParticipantChanged getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ParticipantChanged>(
          ParticipantChanged.$_createMessage);
  static ParticipantChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $2.Participant get participant => $_getN(0);
  @$pb.TagNumber(1)
  set participant($2.Participant value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasParticipant() => $_has(0);
  @$pb.TagNumber(1)
  void clearParticipant() => $_clearField(1);
  @$pb.TagNumber(1)
  $2.Participant ensureParticipant() => $_ensure(0);
}

class ParticipantDeleted extends $pb.GeneratedMessage {
  factory ParticipantDeleted({
    $fixnum.Int64? competitionId,
    $fixnum.Int64? participantId,
  }) {
    final result = ParticipantDeleted._();
    if (competitionId != null) result.competitionId = competitionId;
    if (participantId != null) result.participantId = participantId;
    return result;
  }

  ParticipantDeleted._();

  factory ParticipantDeleted.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantDeleted()..mergeFromBuffer(data, registry);
  factory ParticipantDeleted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantDeleted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParticipantDeleted',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ParticipantDeleted.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..aInt64(2, _omitFieldNames ? '' : 'participantId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantDeleted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantDeleted copyWith(void Function(ParticipantDeleted) updates) =>
      super.copyWith((message) => updates(message as ParticipantDeleted))
          as ParticipantDeleted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ParticipantDeleted() / ParticipantDeleted.new instead')
  static ParticipantDeleted create() => ParticipantDeleted._();
  static $pb.GeneratedMessage $_createMessage() => ParticipantDeleted._();
  @$core.override
  ParticipantDeleted createEmptyInstance() => ParticipantDeleted._();
  @$core.pragma('dart2js:noInline')
  static ParticipantDeleted getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ParticipantDeleted>(
          ParticipantDeleted.$_createMessage);
  static ParticipantDeleted? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get competitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set competitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetitionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get participantId => $_getI64(1);
  @$pb.TagNumber(2)
  set participantId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasParticipantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearParticipantId() => $_clearField(2);
}

/// Participants copied from another competition, with the clubs created for
/// them. One event for the whole import.
class ParticipantsImported extends $pb.GeneratedMessage {
  factory ParticipantsImported({
    $fixnum.Int64? competitionId,
    $core.Iterable<$2.Club>? clubs,
    $core.Iterable<$2.Participant>? participants,
  }) {
    final result = ParticipantsImported._();
    if (competitionId != null) result.competitionId = competitionId;
    if (clubs != null) result.clubs.addAll(clubs);
    if (participants != null) result.participants.addAll(participants);
    return result;
  }

  ParticipantsImported._();

  factory ParticipantsImported.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantsImported()..mergeFromBuffer(data, registry);
  factory ParticipantsImported.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantsImported()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParticipantsImported',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ParticipantsImported.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..pPM<$2.Club>(2, _omitFieldNames ? '' : 'clubs',
        subBuilder: $2.Club.$_createMessage)
    ..pPM<$2.Participant>(3, _omitFieldNames ? '' : 'participants',
        subBuilder: $2.Participant.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantsImported clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantsImported copyWith(void Function(ParticipantsImported) updates) =>
      super.copyWith((message) => updates(message as ParticipantsImported))
          as ParticipantsImported;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ParticipantsImported() / ParticipantsImported.new instead')
  static ParticipantsImported create() => ParticipantsImported._();
  static $pb.GeneratedMessage $_createMessage() => ParticipantsImported._();
  @$core.override
  ParticipantsImported createEmptyInstance() => ParticipantsImported._();
  @$core.pragma('dart2js:noInline')
  static ParticipantsImported getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ParticipantsImported>(
          ParticipantsImported.$_createMessage);
  static ParticipantsImported? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get competitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set competitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetitionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$2.Club> get clubs => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$2.Participant> get participants => $_getList(2);
}

/// The heats of a discipline were seeded, edited or cleared. Full new state.
class HeatsChanged extends $pb.GeneratedMessage {
  factory HeatsChanged({
    $0.DisciplineHeats? heats,
  }) {
    final result = HeatsChanged._();
    if (heats != null) result.heats = heats;
    return result;
  }

  HeatsChanged._();

  factory HeatsChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HeatsChanged()..mergeFromBuffer(data, registry);
  factory HeatsChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HeatsChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HeatsChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: HeatsChanged.$_createMessage)
    ..aOM<$0.DisciplineHeats>(1, _omitFieldNames ? '' : 'heats',
        subBuilder: $0.DisciplineHeats.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeatsChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeatsChanged copyWith(void Function(HeatsChanged) updates) =>
      super.copyWith((message) => updates(message as HeatsChanged))
          as HeatsChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HeatsChanged() / HeatsChanged.new instead')
  static HeatsChanged create() => HeatsChanged._();
  static $pb.GeneratedMessage $_createMessage() => HeatsChanged._();
  @$core.override
  HeatsChanged createEmptyInstance() => HeatsChanged._();
  @$core.pragma('dart2js:noInline')
  static HeatsChanged getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HeatsChanged>(
          HeatsChanged.$_createMessage);
  static HeatsChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $0.DisciplineHeats get heats => $_getN(0);
  @$pb.TagNumber(1)
  set heats($0.DisciplineHeats value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHeats() => $_has(0);
  @$pb.TagNumber(1)
  void clearHeats() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.DisciplineHeats ensureHeats() => $_ensure(0);
}

/// A result was entered or overwritten. Full new state.
class ResultChanged extends $pb.GeneratedMessage {
  factory ResultChanged({
    $3.Result? result,
  }) {
    final result$ = ResultChanged._();
    if (result != null) result$.result = result;
    return result$;
  }

  ResultChanged._();

  factory ResultChanged.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResultChanged()..mergeFromBuffer(data, registry);
  factory ResultChanged.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResultChanged()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResultChanged',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ResultChanged.$_createMessage)
    ..aOM<$3.Result>(1, _omitFieldNames ? '' : 'result',
        subBuilder: $3.Result.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResultChanged clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResultChanged copyWith(void Function(ResultChanged) updates) =>
      super.copyWith((message) => updates(message as ResultChanged))
          as ResultChanged;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResultChanged() / ResultChanged.new instead')
  static ResultChanged create() => ResultChanged._();
  static $pb.GeneratedMessage $_createMessage() => ResultChanged._();
  @$core.override
  ResultChanged createEmptyInstance() => ResultChanged._();
  @$core.pragma('dart2js:noInline')
  static ResultChanged getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResultChanged>(
          ResultChanged.$_createMessage);
  static ResultChanged? _defaultInstance;

  @$pb.TagNumber(1)
  $3.Result get result => $_getN(0);
  @$pb.TagNumber(1)
  set result($3.Result value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasResult() => $_has(0);
  @$pb.TagNumber(1)
  void clearResult() => $_clearField(1);
  @$pb.TagNumber(1)
  $3.Result ensureResult() => $_ensure(0);
}

/// A result was cleared.
class ResultDeleted extends $pb.GeneratedMessage {
  factory ResultDeleted({
    $fixnum.Int64? competitionId,
    $fixnum.Int64? disciplineId,
    $fixnum.Int64? participantId,
  }) {
    final result = ResultDeleted._();
    if (competitionId != null) result.competitionId = competitionId;
    if (disciplineId != null) result.disciplineId = disciplineId;
    if (participantId != null) result.participantId = participantId;
    return result;
  }

  ResultDeleted._();

  factory ResultDeleted.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResultDeleted()..mergeFromBuffer(data, registry);
  factory ResultDeleted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResultDeleted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResultDeleted',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ResultDeleted.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'competitionId')
    ..aInt64(2, _omitFieldNames ? '' : 'disciplineId')
    ..aInt64(3, _omitFieldNames ? '' : 'participantId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResultDeleted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResultDeleted copyWith(void Function(ResultDeleted) updates) =>
      super.copyWith((message) => updates(message as ResultDeleted))
          as ResultDeleted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResultDeleted() / ResultDeleted.new instead')
  static ResultDeleted create() => ResultDeleted._();
  static $pb.GeneratedMessage $_createMessage() => ResultDeleted._();
  @$core.override
  ResultDeleted createEmptyInstance() => ResultDeleted._();
  @$core.pragma('dart2js:noInline')
  static ResultDeleted getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResultDeleted>(
          ResultDeleted.$_createMessage);
  static ResultDeleted? _defaultInstance;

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
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
