// This is a generated file - do not edit.
//
// Generated from tempo/v1/api.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'competition.pb.dart' as $0;
import 'heat.pb.dart' as $2;
import 'participant.pb.dart' as $1;
import 'result.pb.dart' as $3;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// GET /api/v1/info
class ServerInfo extends $pb.GeneratedMessage {
  factory ServerInfo({
    $core.String? serverName,
    $core.String? version,
    $core.String? instanceId,
    $fixnum.Int64? revision,
  }) {
    final result = ServerInfo._();
    if (serverName != null) result.serverName = serverName;
    if (version != null) result.version = version;
    if (instanceId != null) result.instanceId = instanceId;
    if (revision != null) result.revision = revision;
    return result;
  }

  ServerInfo._();

  factory ServerInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerInfo()..mergeFromBuffer(data, registry);
  factory ServerInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ServerInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'serverName')
    ..aOS(2, _omitFieldNames ? '' : 'version')
    ..aOS(3, _omitFieldNames ? '' : 'instanceId')
    ..aInt64(4, _omitFieldNames ? '' : 'revision')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerInfo copyWith(void Function(ServerInfo) updates) =>
      super.copyWith((message) => updates(message as ServerInfo)) as ServerInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServerInfo() / ServerInfo.new instead')
  static ServerInfo create() => ServerInfo._();
  static $pb.GeneratedMessage $_createMessage() => ServerInfo._();
  @$core.override
  ServerInfo createEmptyInstance() => ServerInfo._();
  @$core.pragma('dart2js:noInline')
  static ServerInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerInfo>(ServerInfo.$_createMessage);
  static ServerInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get serverName => $_getSZ(0);
  @$pb.TagNumber(1)
  set serverName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasServerName() => $_has(0);
  @$pb.TagNumber(1)
  void clearServerName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get version => $_getSZ(1);
  @$pb.TagNumber(2)
  set version($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearVersion() => $_clearField(2);

  /// Random id that changes on every server start. Clients use it to detect a
  /// restarted server and reload their data.
  @$pb.TagNumber(3)
  $core.String get instanceId => $_getSZ(2);
  @$pb.TagNumber(3)
  set instanceId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasInstanceId() => $_has(2);
  @$pb.TagNumber(3)
  void clearInstanceId() => $_clearField(3);

  /// Current global revision (incremented by every change).
  @$pb.TagNumber(4)
  $fixnum.Int64 get revision => $_getI64(3);
  @$pb.TagNumber(4)
  set revision($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevision() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevision() => $_clearField(4);
}

/// GET /api/v1/connections
class ConnectionCount extends $pb.GeneratedMessage {
  factory ConnectionCount({
    $core.int? count,
  }) {
    final result = ConnectionCount._();
    if (count != null) result.count = count;
    return result;
  }

  ConnectionCount._();

  factory ConnectionCount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectionCount()..mergeFromBuffer(data, registry);
  factory ConnectionCount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectionCount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectionCount',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ConnectionCount.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectionCount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectionCount copyWith(void Function(ConnectionCount) updates) =>
      super.copyWith((message) => updates(message as ConnectionCount))
          as ConnectionCount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConnectionCount() / ConnectionCount.new instead')
  static ConnectionCount create() => ConnectionCount._();
  static $pb.GeneratedMessage $_createMessage() => ConnectionCount._();
  @$core.override
  ConnectionCount createEmptyInstance() => ConnectionCount._();
  @$core.pragma('dart2js:noInline')
  static ConnectionCount getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConnectionCount>(
          ConnectionCount.$_createMessage);
  static ConnectionCount? _defaultInstance;

  /// Open live event streams, one per connected device, including the caller's
  /// own. Not a data change, so it has no revision.
  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

/// GET /api/v1/competitions
class CompetitionList extends $pb.GeneratedMessage {
  factory CompetitionList({
    $core.Iterable<$0.Competition>? competitions,
  }) {
    final result = CompetitionList._();
    if (competitions != null) result.competitions.addAll(competitions);
    return result;
  }

  CompetitionList._();

  factory CompetitionList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionList()..mergeFromBuffer(data, registry);
  factory CompetitionList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompetitionList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CompetitionList.$_createMessage)
    ..pPM<$0.Competition>(1, _omitFieldNames ? '' : 'competitions',
        subBuilder: $0.Competition.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionList copyWith(void Function(CompetitionList) updates) =>
      super.copyWith((message) => updates(message as CompetitionList))
          as CompetitionList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CompetitionList() / CompetitionList.new instead')
  static CompetitionList create() => CompetitionList._();
  static $pb.GeneratedMessage $_createMessage() => CompetitionList._();
  @$core.override
  CompetitionList createEmptyInstance() => CompetitionList._();
  @$core.pragma('dart2js:noInline')
  static CompetitionList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CompetitionList>(
          CompetitionList.$_createMessage);
  static CompetitionList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$0.Competition> get competitions => $_getList(0);
}

/// GET /api/v1/competitions/{id}
class CompetitionDetails extends $pb.GeneratedMessage {
  factory CompetitionDetails({
    $0.Competition? competition,
    $core.Iterable<$0.Discipline>? disciplines,
  }) {
    final result = CompetitionDetails._();
    if (competition != null) result.competition = competition;
    if (disciplines != null) result.disciplines.addAll(disciplines);
    return result;
  }

  CompetitionDetails._();

  factory CompetitionDetails.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionDetails()..mergeFromBuffer(data, registry);
  factory CompetitionDetails.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompetitionDetails()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompetitionDetails',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CompetitionDetails.$_createMessage)
    ..aOM<$0.Competition>(1, _omitFieldNames ? '' : 'competition',
        subBuilder: $0.Competition.$_createMessage)
    ..pPM<$0.Discipline>(2, _omitFieldNames ? '' : 'disciplines',
        subBuilder: $0.Discipline.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionDetails clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompetitionDetails copyWith(void Function(CompetitionDetails) updates) =>
      super.copyWith((message) => updates(message as CompetitionDetails))
          as CompetitionDetails;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CompetitionDetails() / CompetitionDetails.new instead')
  static CompetitionDetails create() => CompetitionDetails._();
  static $pb.GeneratedMessage $_createMessage() => CompetitionDetails._();
  @$core.override
  CompetitionDetails createEmptyInstance() => CompetitionDetails._();
  @$core.pragma('dart2js:noInline')
  static CompetitionDetails getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompetitionDetails>(
          CompetitionDetails.$_createMessage);
  static CompetitionDetails? _defaultInstance;

  @$pb.TagNumber(1)
  $0.Competition get competition => $_getN(0);
  @$pb.TagNumber(1)
  set competition($0.Competition value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCompetition() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompetition() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.Competition ensureCompetition() => $_ensure(0);

  /// In running order.
  @$pb.TagNumber(2)
  $pb.PbList<$0.Discipline> get disciplines => $_getList(1);
}

/// POST /api/v1/competitions
class CreateCompetitionRequest extends $pb.GeneratedMessage {
  factory CreateCompetitionRequest({
    $core.String? name,
    $core.String? date,
    $core.String? location,
  }) {
    final result = CreateCompetitionRequest._();
    if (name != null) result.name = name;
    if (date != null) result.date = date;
    if (location != null) result.location = location;
    return result;
  }

  CreateCompetitionRequest._();

  factory CreateCompetitionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCompetitionRequest()..mergeFromBuffer(data, registry);
  factory CreateCompetitionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCompetitionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCompetitionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CreateCompetitionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..aOS(3, _omitFieldNames ? '' : 'location')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCompetitionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCompetitionRequest copyWith(
          void Function(CreateCompetitionRequest) updates) =>
      super.copyWith((message) => updates(message as CreateCompetitionRequest))
          as CreateCompetitionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCompetitionRequest() / CreateCompetitionRequest.new instead')
  static CreateCompetitionRequest create() => CreateCompetitionRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateCompetitionRequest._();
  @$core.override
  CreateCompetitionRequest createEmptyInstance() =>
      CreateCompetitionRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateCompetitionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCompetitionRequest>(
          CreateCompetitionRequest.$_createMessage);
  static CreateCompetitionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get location => $_getSZ(2);
  @$pb.TagNumber(3)
  set location($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLocation() => $_has(2);
  @$pb.TagNumber(3)
  void clearLocation() => $_clearField(3);
}

/// PUT /api/v1/competitions/{id}  (returns Competition)
class UpdateCompetitionRequest extends $pb.GeneratedMessage {
  factory UpdateCompetitionRequest({
    $core.String? name,
    $core.String? date,
    $core.String? location,
  }) {
    final result = UpdateCompetitionRequest._();
    if (name != null) result.name = name;
    if (date != null) result.date = date;
    if (location != null) result.location = location;
    return result;
  }

  UpdateCompetitionRequest._();

  factory UpdateCompetitionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCompetitionRequest()..mergeFromBuffer(data, registry);
  factory UpdateCompetitionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateCompetitionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateCompetitionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: UpdateCompetitionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..aOS(3, _omitFieldNames ? '' : 'location')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCompetitionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCompetitionRequest copyWith(
          void Function(UpdateCompetitionRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateCompetitionRequest))
          as UpdateCompetitionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateCompetitionRequest() / UpdateCompetitionRequest.new instead')
  static UpdateCompetitionRequest create() => UpdateCompetitionRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateCompetitionRequest._();
  @$core.override
  UpdateCompetitionRequest createEmptyInstance() =>
      UpdateCompetitionRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateCompetitionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateCompetitionRequest>(
          UpdateCompetitionRequest.$_createMessage);
  static UpdateCompetitionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get location => $_getSZ(2);
  @$pb.TagNumber(3)
  set location($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLocation() => $_has(2);
  @$pb.TagNumber(3)
  void clearLocation() => $_clearField(3);
}

/// PUT /api/v1/competitions/{id}/age-groups  (returns Competition)
/// Replaces all age groups. Groups must not overlap.
class SetAgeGroupsRequest extends $pb.GeneratedMessage {
  factory SetAgeGroupsRequest({
    $core.Iterable<$0.AgeGroup>? ageGroups,
  }) {
    final result = SetAgeGroupsRequest._();
    if (ageGroups != null) result.ageGroups.addAll(ageGroups);
    return result;
  }

  SetAgeGroupsRequest._();

  factory SetAgeGroupsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAgeGroupsRequest()..mergeFromBuffer(data, registry);
  factory SetAgeGroupsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAgeGroupsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAgeGroupsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SetAgeGroupsRequest.$_createMessage)
    ..pPM<$0.AgeGroup>(1, _omitFieldNames ? '' : 'ageGroups',
        subBuilder: $0.AgeGroup.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAgeGroupsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAgeGroupsRequest copyWith(void Function(SetAgeGroupsRequest) updates) =>
      super.copyWith((message) => updates(message as SetAgeGroupsRequest))
          as SetAgeGroupsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SetAgeGroupsRequest() / SetAgeGroupsRequest.new instead')
  static SetAgeGroupsRequest create() => SetAgeGroupsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetAgeGroupsRequest._();
  @$core.override
  SetAgeGroupsRequest createEmptyInstance() => SetAgeGroupsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetAgeGroupsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetAgeGroupsRequest>(
          SetAgeGroupsRequest.$_createMessage);
  static SetAgeGroupsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$0.AgeGroup> get ageGroups => $_getList(0);
}

/// PUT /api/v1/competitions/{id}/started  (returns Competition)
/// Starts the competition (locks the setup) or goes back to setup, which is
/// only possible while no result has been entered.
///
/// While a competition is running these are rejected: creating, changing,
/// deleting or reordering disciplines; changing the age groups or the year of
/// the date; reseeding or clearing heats; and deleting, unregistering or
/// moving into another category a swimmer who has a lane or a result there.
/// Before that, such changes remove the lanes that no longer fit.
class SetStartedRequest extends $pb.GeneratedMessage {
  factory SetStartedRequest({
    $core.bool? started,
  }) {
    final result = SetStartedRequest._();
    if (started != null) result.started = started;
    return result;
  }

  SetStartedRequest._();

  factory SetStartedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetStartedRequest()..mergeFromBuffer(data, registry);
  factory SetStartedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetStartedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetStartedRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SetStartedRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'started')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetStartedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetStartedRequest copyWith(void Function(SetStartedRequest) updates) =>
      super.copyWith((message) => updates(message as SetStartedRequest))
          as SetStartedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetStartedRequest() / SetStartedRequest.new instead')
  static SetStartedRequest create() => SetStartedRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetStartedRequest._();
  @$core.override
  SetStartedRequest createEmptyInstance() => SetStartedRequest._();
  @$core.pragma('dart2js:noInline')
  static SetStartedRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetStartedRequest>(
          SetStartedRequest.$_createMessage);
  static SetStartedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get started => $_getBF(0);
  @$pb.TagNumber(1)
  set started($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStarted() => $_has(0);
  @$pb.TagNumber(1)
  void clearStarted() => $_clearField(1);
}

/// POST /api/v1/competitions/{id}/disciplines  (returns Discipline)
/// The new discipline is appended at the end of the running order.
class CreateDisciplineRequest extends $pb.GeneratedMessage {
  factory CreateDisciplineRequest({
    $core.int? distanceM,
    $0.Stroke? stroke,
    $core.int? laneCount,
  }) {
    final result = CreateDisciplineRequest._();
    if (distanceM != null) result.distanceM = distanceM;
    if (stroke != null) result.stroke = stroke;
    if (laneCount != null) result.laneCount = laneCount;
    return result;
  }

  CreateDisciplineRequest._();

  factory CreateDisciplineRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDisciplineRequest()..mergeFromBuffer(data, registry);
  factory CreateDisciplineRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDisciplineRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDisciplineRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CreateDisciplineRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'distanceM')
    ..aE<$0.Stroke>(2, _omitFieldNames ? '' : 'stroke',
        enumValues: $0.Stroke.values)
    ..aI(3, _omitFieldNames ? '' : 'laneCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDisciplineRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDisciplineRequest copyWith(
          void Function(CreateDisciplineRequest) updates) =>
      super.copyWith((message) => updates(message as CreateDisciplineRequest))
          as CreateDisciplineRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateDisciplineRequest() / CreateDisciplineRequest.new instead')
  static CreateDisciplineRequest create() => CreateDisciplineRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateDisciplineRequest._();
  @$core.override
  CreateDisciplineRequest createEmptyInstance() => CreateDisciplineRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateDisciplineRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDisciplineRequest>(
          CreateDisciplineRequest.$_createMessage);
  static CreateDisciplineRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get distanceM => $_getIZ(0);
  @$pb.TagNumber(1)
  set distanceM($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDistanceM() => $_has(0);
  @$pb.TagNumber(1)
  void clearDistanceM() => $_clearField(1);

  @$pb.TagNumber(2)
  $0.Stroke get stroke => $_getN(1);
  @$pb.TagNumber(2)
  set stroke($0.Stroke value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStroke() => $_has(1);
  @$pb.TagNumber(2)
  void clearStroke() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get laneCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set laneCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLaneCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearLaneCount() => $_clearField(3);
}

/// PUT /api/v1/disciplines/{id}  (returns Discipline)
class UpdateDisciplineRequest extends $pb.GeneratedMessage {
  factory UpdateDisciplineRequest({
    $core.int? distanceM,
    $0.Stroke? stroke,
    $core.int? laneCount,
  }) {
    final result = UpdateDisciplineRequest._();
    if (distanceM != null) result.distanceM = distanceM;
    if (stroke != null) result.stroke = stroke;
    if (laneCount != null) result.laneCount = laneCount;
    return result;
  }

  UpdateDisciplineRequest._();

  factory UpdateDisciplineRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateDisciplineRequest()..mergeFromBuffer(data, registry);
  factory UpdateDisciplineRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateDisciplineRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateDisciplineRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: UpdateDisciplineRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'distanceM')
    ..aE<$0.Stroke>(2, _omitFieldNames ? '' : 'stroke',
        enumValues: $0.Stroke.values)
    ..aI(3, _omitFieldNames ? '' : 'laneCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateDisciplineRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateDisciplineRequest copyWith(
          void Function(UpdateDisciplineRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateDisciplineRequest))
          as UpdateDisciplineRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateDisciplineRequest() / UpdateDisciplineRequest.new instead')
  static UpdateDisciplineRequest create() => UpdateDisciplineRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateDisciplineRequest._();
  @$core.override
  UpdateDisciplineRequest createEmptyInstance() => UpdateDisciplineRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateDisciplineRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateDisciplineRequest>(
          UpdateDisciplineRequest.$_createMessage);
  static UpdateDisciplineRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get distanceM => $_getIZ(0);
  @$pb.TagNumber(1)
  set distanceM($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDistanceM() => $_has(0);
  @$pb.TagNumber(1)
  void clearDistanceM() => $_clearField(1);

  @$pb.TagNumber(2)
  $0.Stroke get stroke => $_getN(1);
  @$pb.TagNumber(2)
  set stroke($0.Stroke value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStroke() => $_has(1);
  @$pb.TagNumber(2)
  void clearStroke() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get laneCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set laneCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLaneCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearLaneCount() => $_clearField(3);
}

/// PUT /api/v1/competitions/{id}/discipline-order  (returns DisciplineList)
/// Must contain every discipline of the competition exactly once.
class SetDisciplineOrderRequest extends $pb.GeneratedMessage {
  factory SetDisciplineOrderRequest({
    $core.Iterable<$fixnum.Int64>? disciplineIds,
  }) {
    final result = SetDisciplineOrderRequest._();
    if (disciplineIds != null) result.disciplineIds.addAll(disciplineIds);
    return result;
  }

  SetDisciplineOrderRequest._();

  factory SetDisciplineOrderRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDisciplineOrderRequest()..mergeFromBuffer(data, registry);
  factory SetDisciplineOrderRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDisciplineOrderRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDisciplineOrderRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SetDisciplineOrderRequest.$_createMessage)
    ..p<$fixnum.Int64>(
        1, _omitFieldNames ? '' : 'disciplineIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDisciplineOrderRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDisciplineOrderRequest copyWith(
          void Function(SetDisciplineOrderRequest) updates) =>
      super.copyWith((message) => updates(message as SetDisciplineOrderRequest))
          as SetDisciplineOrderRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDisciplineOrderRequest() / SetDisciplineOrderRequest.new instead')
  static SetDisciplineOrderRequest create() => SetDisciplineOrderRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetDisciplineOrderRequest._();
  @$core.override
  SetDisciplineOrderRequest createEmptyInstance() =>
      SetDisciplineOrderRequest._();
  @$core.pragma('dart2js:noInline')
  static SetDisciplineOrderRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDisciplineOrderRequest>(
          SetDisciplineOrderRequest.$_createMessage);
  static SetDisciplineOrderRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$fixnum.Int64> get disciplineIds => $_getList(0);
}

class DisciplineList extends $pb.GeneratedMessage {
  factory DisciplineList({
    $core.Iterable<$0.Discipline>? disciplines,
  }) {
    final result = DisciplineList._();
    if (disciplines != null) result.disciplines.addAll(disciplines);
    return result;
  }

  DisciplineList._();

  factory DisciplineList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineList()..mergeFromBuffer(data, registry);
  factory DisciplineList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisciplineList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisciplineList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: DisciplineList.$_createMessage)
    ..pPM<$0.Discipline>(1, _omitFieldNames ? '' : 'disciplines',
        subBuilder: $0.Discipline.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisciplineList copyWith(void Function(DisciplineList) updates) =>
      super.copyWith((message) => updates(message as DisciplineList))
          as DisciplineList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisciplineList() / DisciplineList.new instead')
  static DisciplineList create() => DisciplineList._();
  static $pb.GeneratedMessage $_createMessage() => DisciplineList._();
  @$core.override
  DisciplineList createEmptyInstance() => DisciplineList._();
  @$core.pragma('dart2js:noInline')
  static DisciplineList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DisciplineList>(
          DisciplineList.$_createMessage);
  static DisciplineList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$0.Discipline> get disciplines => $_getList(0);
}

/// GET /api/v1/competitions/{id}/clubs  (sorted by name)
class ClubList extends $pb.GeneratedMessage {
  factory ClubList({
    $core.Iterable<$1.Club>? clubs,
  }) {
    final result = ClubList._();
    if (clubs != null) result.clubs.addAll(clubs);
    return result;
  }

  ClubList._();

  factory ClubList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClubList()..mergeFromBuffer(data, registry);
  factory ClubList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClubList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClubList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ClubList.$_createMessage)
    ..pPM<$1.Club>(1, _omitFieldNames ? '' : 'clubs',
        subBuilder: $1.Club.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClubList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClubList copyWith(void Function(ClubList) updates) =>
      super.copyWith((message) => updates(message as ClubList)) as ClubList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClubList() / ClubList.new instead')
  static ClubList create() => ClubList._();
  static $pb.GeneratedMessage $_createMessage() => ClubList._();
  @$core.override
  ClubList createEmptyInstance() => ClubList._();
  @$core.pragma('dart2js:noInline')
  static ClubList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClubList>(ClubList.$_createMessage);
  static ClubList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$1.Club> get clubs => $_getList(0);
}

/// POST /api/v1/competitions/{id}/clubs  (returns Club)
class CreateClubRequest extends $pb.GeneratedMessage {
  factory CreateClubRequest({
    $core.String? name,
  }) {
    final result = CreateClubRequest._();
    if (name != null) result.name = name;
    return result;
  }

  CreateClubRequest._();

  factory CreateClubRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateClubRequest()..mergeFromBuffer(data, registry);
  factory CreateClubRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateClubRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateClubRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CreateClubRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateClubRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateClubRequest copyWith(void Function(CreateClubRequest) updates) =>
      super.copyWith((message) => updates(message as CreateClubRequest))
          as CreateClubRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateClubRequest() / CreateClubRequest.new instead')
  static CreateClubRequest create() => CreateClubRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateClubRequest._();
  @$core.override
  CreateClubRequest createEmptyInstance() => CreateClubRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateClubRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateClubRequest>(
          CreateClubRequest.$_createMessage);
  static CreateClubRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

/// PUT /api/v1/clubs/{id}  (returns Club)
/// DELETE /api/v1/clubs/{id} is rejected while the club has participants.
class UpdateClubRequest extends $pb.GeneratedMessage {
  factory UpdateClubRequest({
    $core.String? name,
  }) {
    final result = UpdateClubRequest._();
    if (name != null) result.name = name;
    return result;
  }

  UpdateClubRequest._();

  factory UpdateClubRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateClubRequest()..mergeFromBuffer(data, registry);
  factory UpdateClubRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateClubRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateClubRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: UpdateClubRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateClubRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateClubRequest copyWith(void Function(UpdateClubRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateClubRequest))
          as UpdateClubRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateClubRequest() / UpdateClubRequest.new instead')
  static UpdateClubRequest create() => UpdateClubRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateClubRequest._();
  @$core.override
  UpdateClubRequest createEmptyInstance() => UpdateClubRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateClubRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateClubRequest>(
          UpdateClubRequest.$_createMessage);
  static UpdateClubRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

/// GET /api/v1/competitions/{id}/participants  (sorted by last, first name)
class ParticipantList extends $pb.GeneratedMessage {
  factory ParticipantList({
    $core.Iterable<$1.Participant>? participants,
  }) {
    final result = ParticipantList._();
    if (participants != null) result.participants.addAll(participants);
    return result;
  }

  ParticipantList._();

  factory ParticipantList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantList()..mergeFromBuffer(data, registry);
  factory ParticipantList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ParticipantList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ParticipantList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ParticipantList.$_createMessage)
    ..pPM<$1.Participant>(1, _omitFieldNames ? '' : 'participants',
        subBuilder: $1.Participant.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ParticipantList copyWith(void Function(ParticipantList) updates) =>
      super.copyWith((message) => updates(message as ParticipantList))
          as ParticipantList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ParticipantList() / ParticipantList.new instead')
  static ParticipantList create() => ParticipantList._();
  static $pb.GeneratedMessage $_createMessage() => ParticipantList._();
  @$core.override
  ParticipantList createEmptyInstance() => ParticipantList._();
  @$core.pragma('dart2js:noInline')
  static ParticipantList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ParticipantList>(
          ParticipantList.$_createMessage);
  static ParticipantList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$1.Participant> get participants => $_getList(0);
}

/// POST /api/v1/competitions/{id}/participants  (returns Participant)
/// The same person (first name, last name, birth year; ignoring case) can
/// exist only once per competition.
class CreateParticipantRequest extends $pb.GeneratedMessage {
  factory CreateParticipantRequest({
    $core.String? firstName,
    $core.String? lastName,
    $core.int? birthYear,
    $1.Gender? gender,
    $fixnum.Int64? clubId,
    $core.Iterable<$fixnum.Int64>? disciplineIds,
  }) {
    final result = CreateParticipantRequest._();
    if (firstName != null) result.firstName = firstName;
    if (lastName != null) result.lastName = lastName;
    if (birthYear != null) result.birthYear = birthYear;
    if (gender != null) result.gender = gender;
    if (clubId != null) result.clubId = clubId;
    if (disciplineIds != null) result.disciplineIds.addAll(disciplineIds);
    return result;
  }

  CreateParticipantRequest._();

  factory CreateParticipantRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateParticipantRequest()..mergeFromBuffer(data, registry);
  factory CreateParticipantRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateParticipantRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateParticipantRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: CreateParticipantRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'firstName')
    ..aOS(2, _omitFieldNames ? '' : 'lastName')
    ..aI(3, _omitFieldNames ? '' : 'birthYear')
    ..aE<$1.Gender>(4, _omitFieldNames ? '' : 'gender',
        enumValues: $1.Gender.values)
    ..aInt64(5, _omitFieldNames ? '' : 'clubId')
    ..p<$fixnum.Int64>(
        6, _omitFieldNames ? '' : 'disciplineIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateParticipantRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateParticipantRequest copyWith(
          void Function(CreateParticipantRequest) updates) =>
      super.copyWith((message) => updates(message as CreateParticipantRequest))
          as CreateParticipantRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateParticipantRequest() / CreateParticipantRequest.new instead')
  static CreateParticipantRequest create() => CreateParticipantRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateParticipantRequest._();
  @$core.override
  CreateParticipantRequest createEmptyInstance() =>
      CreateParticipantRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateParticipantRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateParticipantRequest>(
          CreateParticipantRequest.$_createMessage);
  static CreateParticipantRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get firstName => $_getSZ(0);
  @$pb.TagNumber(1)
  set firstName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFirstName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFirstName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get lastName => $_getSZ(1);
  @$pb.TagNumber(2)
  set lastName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastName() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get birthYear => $_getIZ(2);
  @$pb.TagNumber(3)
  set birthYear($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBirthYear() => $_has(2);
  @$pb.TagNumber(3)
  void clearBirthYear() => $_clearField(3);

  @$pb.TagNumber(4)
  $1.Gender get gender => $_getN(3);
  @$pb.TagNumber(4)
  set gender($1.Gender value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasGender() => $_has(3);
  @$pb.TagNumber(4)
  void clearGender() => $_clearField(4);

  /// 0: no club.
  @$pb.TagNumber(5)
  $fixnum.Int64 get clubId => $_getI64(4);
  @$pb.TagNumber(5)
  set clubId($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasClubId() => $_has(4);
  @$pb.TagNumber(5)
  void clearClubId() => $_clearField(5);

  /// Disciplines to register for right away (may be empty).
  @$pb.TagNumber(6)
  $pb.PbList<$fixnum.Int64> get disciplineIds => $_getList(5);
}

/// PUT /api/v1/participants/{id}  (returns Participant)
/// Personal data only; registrations are set with SetRegistrationsRequest.
class UpdateParticipantRequest extends $pb.GeneratedMessage {
  factory UpdateParticipantRequest({
    $core.String? firstName,
    $core.String? lastName,
    $core.int? birthYear,
    $1.Gender? gender,
    $fixnum.Int64? clubId,
  }) {
    final result = UpdateParticipantRequest._();
    if (firstName != null) result.firstName = firstName;
    if (lastName != null) result.lastName = lastName;
    if (birthYear != null) result.birthYear = birthYear;
    if (gender != null) result.gender = gender;
    if (clubId != null) result.clubId = clubId;
    return result;
  }

  UpdateParticipantRequest._();

  factory UpdateParticipantRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateParticipantRequest()..mergeFromBuffer(data, registry);
  factory UpdateParticipantRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateParticipantRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateParticipantRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: UpdateParticipantRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'firstName')
    ..aOS(2, _omitFieldNames ? '' : 'lastName')
    ..aI(3, _omitFieldNames ? '' : 'birthYear')
    ..aE<$1.Gender>(4, _omitFieldNames ? '' : 'gender',
        enumValues: $1.Gender.values)
    ..aInt64(5, _omitFieldNames ? '' : 'clubId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateParticipantRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateParticipantRequest copyWith(
          void Function(UpdateParticipantRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateParticipantRequest))
          as UpdateParticipantRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateParticipantRequest() / UpdateParticipantRequest.new instead')
  static UpdateParticipantRequest create() => UpdateParticipantRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateParticipantRequest._();
  @$core.override
  UpdateParticipantRequest createEmptyInstance() =>
      UpdateParticipantRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateParticipantRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateParticipantRequest>(
          UpdateParticipantRequest.$_createMessage);
  static UpdateParticipantRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get firstName => $_getSZ(0);
  @$pb.TagNumber(1)
  set firstName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFirstName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFirstName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get lastName => $_getSZ(1);
  @$pb.TagNumber(2)
  set lastName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastName() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get birthYear => $_getIZ(2);
  @$pb.TagNumber(3)
  set birthYear($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBirthYear() => $_has(2);
  @$pb.TagNumber(3)
  void clearBirthYear() => $_clearField(3);

  @$pb.TagNumber(4)
  $1.Gender get gender => $_getN(3);
  @$pb.TagNumber(4)
  set gender($1.Gender value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasGender() => $_has(3);
  @$pb.TagNumber(4)
  void clearGender() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get clubId => $_getI64(4);
  @$pb.TagNumber(5)
  set clubId($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasClubId() => $_has(4);
  @$pb.TagNumber(5)
  void clearClubId() => $_clearField(5);
}

/// PUT /api/v1/participants/{id}/disciplines  (returns Participant)
/// Replaces the participant's registrations.
class SetRegistrationsRequest extends $pb.GeneratedMessage {
  factory SetRegistrationsRequest({
    $core.Iterable<$fixnum.Int64>? disciplineIds,
  }) {
    final result = SetRegistrationsRequest._();
    if (disciplineIds != null) result.disciplineIds.addAll(disciplineIds);
    return result;
  }

  SetRegistrationsRequest._();

  factory SetRegistrationsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRegistrationsRequest()..mergeFromBuffer(data, registry);
  factory SetRegistrationsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRegistrationsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetRegistrationsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SetRegistrationsRequest.$_createMessage)
    ..p<$fixnum.Int64>(
        1, _omitFieldNames ? '' : 'disciplineIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRegistrationsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRegistrationsRequest copyWith(
          void Function(SetRegistrationsRequest) updates) =>
      super.copyWith((message) => updates(message as SetRegistrationsRequest))
          as SetRegistrationsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetRegistrationsRequest() / SetRegistrationsRequest.new instead')
  static SetRegistrationsRequest create() => SetRegistrationsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetRegistrationsRequest._();
  @$core.override
  SetRegistrationsRequest createEmptyInstance() => SetRegistrationsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetRegistrationsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetRegistrationsRequest>(
          SetRegistrationsRequest.$_createMessage);
  static SetRegistrationsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$fixnum.Int64> get disciplineIds => $_getList(0);
}

/// POST /api/v1/competitions/{id}/participant-import
/// Copies participants (without registrations) from another competition.
/// Clubs are matched by name or created. Participants that already exist in
/// the target competition are skipped.
class ImportParticipantsRequest extends $pb.GeneratedMessage {
  factory ImportParticipantsRequest({
    $fixnum.Int64? sourceCompetitionId,
    $core.Iterable<$fixnum.Int64>? participantIds,
  }) {
    final result = ImportParticipantsRequest._();
    if (sourceCompetitionId != null)
      result.sourceCompetitionId = sourceCompetitionId;
    if (participantIds != null) result.participantIds.addAll(participantIds);
    return result;
  }

  ImportParticipantsRequest._();

  factory ImportParticipantsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportParticipantsRequest()..mergeFromBuffer(data, registry);
  factory ImportParticipantsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportParticipantsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportParticipantsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ImportParticipantsRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'sourceCompetitionId')
    ..p<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'participantIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportParticipantsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportParticipantsRequest copyWith(
          void Function(ImportParticipantsRequest) updates) =>
      super.copyWith((message) => updates(message as ImportParticipantsRequest))
          as ImportParticipantsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportParticipantsRequest() / ImportParticipantsRequest.new instead')
  static ImportParticipantsRequest create() => ImportParticipantsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ImportParticipantsRequest._();
  @$core.override
  ImportParticipantsRequest createEmptyInstance() =>
      ImportParticipantsRequest._();
  @$core.pragma('dart2js:noInline')
  static ImportParticipantsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportParticipantsRequest>(
          ImportParticipantsRequest.$_createMessage);
  static ImportParticipantsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get sourceCompetitionId => $_getI64(0);
  @$pb.TagNumber(1)
  set sourceCompetitionId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSourceCompetitionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSourceCompetitionId() => $_clearField(1);

  /// Participants of the source competition to copy; empty: all of them.
  @$pb.TagNumber(2)
  $pb.PbList<$fixnum.Int64> get participantIds => $_getList(1);
}

class ImportParticipantsResponse extends $pb.GeneratedMessage {
  factory ImportParticipantsResponse({
    $core.Iterable<$1.Club>? clubs,
    $core.Iterable<$1.Participant>? participants,
    $core.int? skipped,
  }) {
    final result = ImportParticipantsResponse._();
    if (clubs != null) result.clubs.addAll(clubs);
    if (participants != null) result.participants.addAll(participants);
    if (skipped != null) result.skipped = skipped;
    return result;
  }

  ImportParticipantsResponse._();

  factory ImportParticipantsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportParticipantsResponse()..mergeFromBuffer(data, registry);
  factory ImportParticipantsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImportParticipantsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImportParticipantsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ImportParticipantsResponse.$_createMessage)
    ..pPM<$1.Club>(1, _omitFieldNames ? '' : 'clubs',
        subBuilder: $1.Club.$_createMessage)
    ..pPM<$1.Participant>(2, _omitFieldNames ? '' : 'participants',
        subBuilder: $1.Participant.$_createMessage)
    ..aI(3, _omitFieldNames ? '' : 'skipped')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportParticipantsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImportParticipantsResponse copyWith(
          void Function(ImportParticipantsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ImportParticipantsResponse))
          as ImportParticipantsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImportParticipantsResponse() / ImportParticipantsResponse.new instead')
  static ImportParticipantsResponse create() => ImportParticipantsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ImportParticipantsResponse._();
  @$core.override
  ImportParticipantsResponse createEmptyInstance() =>
      ImportParticipantsResponse._();
  @$core.pragma('dart2js:noInline')
  static ImportParticipantsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImportParticipantsResponse>(
          ImportParticipantsResponse.$_createMessage);
  static ImportParticipantsResponse? _defaultInstance;

  /// Newly created clubs and participants.
  @$pb.TagNumber(1)
  $pb.PbList<$1.Club> get clubs => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$1.Participant> get participants => $_getList(1);

  /// Number of participants skipped because they already existed.
  @$pb.TagNumber(3)
  $core.int get skipped => $_getIZ(2);
  @$pb.TagNumber(3)
  set skipped($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSkipped() => $_has(2);
  @$pb.TagNumber(3)
  void clearSkipped() => $_clearField(3);
}

/// --- Heats and lanes ---
///
/// GET /api/v1/competitions/{id}/heats
/// Every discipline of the competition, in running order (heats empty if not
/// seeded).
class HeatsList extends $pb.GeneratedMessage {
  factory HeatsList({
    $core.Iterable<$2.DisciplineHeats>? disciplines,
  }) {
    final result = HeatsList._();
    if (disciplines != null) result.disciplines.addAll(disciplines);
    return result;
  }

  HeatsList._();

  factory HeatsList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HeatsList()..mergeFromBuffer(data, registry);
  factory HeatsList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HeatsList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HeatsList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: HeatsList.$_createMessage)
    ..pPM<$2.DisciplineHeats>(1, _omitFieldNames ? '' : 'disciplines',
        subBuilder: $2.DisciplineHeats.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeatsList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HeatsList copyWith(void Function(HeatsList) updates) =>
      super.copyWith((message) => updates(message as HeatsList)) as HeatsList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HeatsList() / HeatsList.new instead')
  static HeatsList create() => HeatsList._();
  static $pb.GeneratedMessage $_createMessage() => HeatsList._();
  @$core.override
  HeatsList createEmptyInstance() => HeatsList._();
  @$core.pragma('dart2js:noInline')
  static HeatsList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HeatsList>(HeatsList.$_createMessage);
  static HeatsList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$2.DisciplineHeats> get disciplines => $_getList(0);
}

/// POST /api/v1/disciplines/{id}/heats/seed  (returns DisciplineHeats)
/// Replaces all heats of the discipline with a random seeding: per category
/// (age groups youngest first, female before male), the registered swimmers
/// are shuffled and spread evenly over as few heats as possible, center
/// lanes first. Swimmers without a category (age in a gap) are left out.
class SeedHeatsRequest extends $pb.GeneratedMessage {
  factory SeedHeatsRequest() => SeedHeatsRequest._();

  SeedHeatsRequest._();

  factory SeedHeatsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SeedHeatsRequest()..mergeFromBuffer(data, registry);
  factory SeedHeatsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SeedHeatsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SeedHeatsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SeedHeatsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SeedHeatsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SeedHeatsRequest copyWith(void Function(SeedHeatsRequest) updates) =>
      super.copyWith((message) => updates(message as SeedHeatsRequest))
          as SeedHeatsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SeedHeatsRequest() / SeedHeatsRequest.new instead')
  static SeedHeatsRequest create() => SeedHeatsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SeedHeatsRequest._();
  @$core.override
  SeedHeatsRequest createEmptyInstance() => SeedHeatsRequest._();
  @$core.pragma('dart2js:noInline')
  static SeedHeatsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SeedHeatsRequest>(
          SeedHeatsRequest.$_createMessage);
  static SeedHeatsRequest? _defaultInstance;
}

/// PUT /api/v1/disciplines/{id}/heats  (returns DisciplineHeats)
/// Replaces all heats of the discipline (manual editing). Every swimmer must
/// be registered for the discipline, appear at most once and belong to the
/// heat's category; lanes must be within the discipline's lane count and
/// unique per heat. Empty heats are allowed. An empty list clears the heats.
class SetHeatsRequest extends $pb.GeneratedMessage {
  factory SetHeatsRequest({
    $core.Iterable<$2.Heat>? heats,
  }) {
    final result = SetHeatsRequest._();
    if (heats != null) result.heats.addAll(heats);
    return result;
  }

  SetHeatsRequest._();

  factory SetHeatsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetHeatsRequest()..mergeFromBuffer(data, registry);
  factory SetHeatsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetHeatsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetHeatsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SetHeatsRequest.$_createMessage)
    ..pPM<$2.Heat>(1, _omitFieldNames ? '' : 'heats',
        subBuilder: $2.Heat.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetHeatsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetHeatsRequest copyWith(void Function(SetHeatsRequest) updates) =>
      super.copyWith((message) => updates(message as SetHeatsRequest))
          as SetHeatsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetHeatsRequest() / SetHeatsRequest.new instead')
  static SetHeatsRequest create() => SetHeatsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetHeatsRequest._();
  @$core.override
  SetHeatsRequest createEmptyInstance() => SetHeatsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetHeatsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetHeatsRequest>(
          SetHeatsRequest.$_createMessage);
  static SetHeatsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$2.Heat> get heats => $_getList(0);
}

/// GET /api/v1/competitions/{id}/results
class ResultList extends $pb.GeneratedMessage {
  factory ResultList({
    $core.Iterable<$3.Result>? results,
  }) {
    final result = ResultList._();
    if (results != null) result.results.addAll(results);
    return result;
  }

  ResultList._();

  factory ResultList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResultList()..mergeFromBuffer(data, registry);
  factory ResultList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResultList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResultList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ResultList.$_createMessage)
    ..pPM<$3.Result>(1, _omitFieldNames ? '' : 'results',
        subBuilder: $3.Result.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResultList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResultList copyWith(void Function(ResultList) updates) =>
      super.copyWith((message) => updates(message as ResultList)) as ResultList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResultList() / ResultList.new instead')
  static ResultList create() => ResultList._();
  static $pb.GeneratedMessage $_createMessage() => ResultList._();
  @$core.override
  ResultList createEmptyInstance() => ResultList._();
  @$core.pragma('dart2js:noInline')
  static ResultList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResultList>(ResultList.$_createMessage);
  static ResultList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$3.Result> get results => $_getList(0);
}

/// PUT /api/v1/disciplines/{id}/results/{participant_id}  (returns Result)
/// Enters or overwrites the result. The participant must be registered for the
/// discipline. DELETE on the same path clears it.
class SetResultRequest extends $pb.GeneratedMessage {
  factory SetResultRequest({
    $3.ResultStatus? status,
    $core.int? timeMs,
    $core.String? dsqReason,
  }) {
    final result = SetResultRequest._();
    if (status != null) result.status = status;
    if (timeMs != null) result.timeMs = timeMs;
    if (dsqReason != null) result.dsqReason = dsqReason;
    return result;
  }

  SetResultRequest._();

  factory SetResultRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetResultRequest()..mergeFromBuffer(data, registry);
  factory SetResultRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetResultRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetResultRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: SetResultRequest.$_createMessage)
    ..aE<$3.ResultStatus>(1, _omitFieldNames ? '' : 'status',
        enumValues: $3.ResultStatus.values)
    ..aI(2, _omitFieldNames ? '' : 'timeMs')
    ..aOS(3, _omitFieldNames ? '' : 'dsqReason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetResultRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetResultRequest copyWith(void Function(SetResultRequest) updates) =>
      super.copyWith((message) => updates(message as SetResultRequest))
          as SetResultRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetResultRequest() / SetResultRequest.new instead')
  static SetResultRequest create() => SetResultRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetResultRequest._();
  @$core.override
  SetResultRequest createEmptyInstance() => SetResultRequest._();
  @$core.pragma('dart2js:noInline')
  static SetResultRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetResultRequest>(
          SetResultRequest.$_createMessage);
  static SetResultRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $3.ResultStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status($3.ResultStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  /// Required (and only allowed) with status OK.
  @$pb.TagNumber(2)
  $core.int get timeMs => $_getIZ(1);
  @$pb.TagNumber(2)
  set timeMs($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimeMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimeMs() => $_clearField(2);

  /// Only allowed with status DSQ.
  @$pb.TagNumber(3)
  $core.String get dsqReason => $_getSZ(2);
  @$pb.TagNumber(3)
  set dsqReason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDsqReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearDsqReason() => $_clearField(3);
}

/// Body of every 4xx/5xx response.
class ErrorResponse extends $pb.GeneratedMessage {
  factory ErrorResponse({
    $core.String? code,
    $core.String? message,
  }) {
    final result = ErrorResponse._();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  ErrorResponse._();

  factory ErrorResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ErrorResponse()..mergeFromBuffer(data, registry);
  factory ErrorResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ErrorResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ErrorResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'tempo.v1'),
      createEmptyInstance: ErrorResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ErrorResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ErrorResponse copyWith(void Function(ErrorResponse) updates) =>
      super.copyWith((message) => updates(message as ErrorResponse))
          as ErrorResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ErrorResponse() / ErrorResponse.new instead')
  static ErrorResponse create() => ErrorResponse._();
  static $pb.GeneratedMessage $_createMessage() => ErrorResponse._();
  @$core.override
  ErrorResponse createEmptyInstance() => ErrorResponse._();
  @$core.pragma('dart2js:noInline')
  static ErrorResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ErrorResponse>(
          ErrorResponse.$_createMessage);
  static ErrorResponse? _defaultInstance;

  /// Machine-readable code: "invalid_argument", "invalid_json", "not_found",
  /// "internal".
  /// A route the server does not have returns "not_found" with the message
  /// "unknown endpoint"; clients use it to recognize an outdated server, so
  /// keep that message unchanged (server/src/api/routes.cpp).
  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
