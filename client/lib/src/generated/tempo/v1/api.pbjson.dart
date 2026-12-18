// This is a generated file - do not edit.
//
// Generated from tempo/v1/api.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use serverInfoDescriptor instead')
const ServerInfo$json = {
  '1': 'ServerInfo',
  '2': [
    {'1': 'server_name', '3': 1, '4': 1, '5': 9, '10': 'serverName'},
    {'1': 'version', '3': 2, '4': 1, '5': 9, '10': 'version'},
    {'1': 'instance_id', '3': 3, '4': 1, '5': 9, '10': 'instanceId'},
    {'1': 'revision', '3': 4, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `ServerInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverInfoDescriptor = $convert.base64Decode(
    'CgpTZXJ2ZXJJbmZvEh8KC3NlcnZlcl9uYW1lGAEgASgJUgpzZXJ2ZXJOYW1lEhgKB3ZlcnNpb2'
    '4YAiABKAlSB3ZlcnNpb24SHwoLaW5zdGFuY2VfaWQYAyABKAlSCmluc3RhbmNlSWQSGgoIcmV2'
    'aXNpb24YBCABKANSCHJldmlzaW9u');

@$core.Deprecated('Use connectionCountDescriptor instead')
const ConnectionCount$json = {
  '1': 'ConnectionCount',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `ConnectionCount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectionCountDescriptor = $convert
    .base64Decode('Cg9Db25uZWN0aW9uQ291bnQSFAoFY291bnQYASABKAVSBWNvdW50');

@$core.Deprecated('Use competitionListDescriptor instead')
const CompetitionList$json = {
  '1': 'CompetitionList',
  '2': [
    {
      '1': 'competitions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Competition',
      '10': 'competitions'
    },
  ],
};

/// Descriptor for `CompetitionList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List competitionListDescriptor = $convert.base64Decode(
    'Cg9Db21wZXRpdGlvbkxpc3QSOQoMY29tcGV0aXRpb25zGAEgAygLMhUudGVtcG8udjEuQ29tcG'
    'V0aXRpb25SDGNvbXBldGl0aW9ucw==');

@$core.Deprecated('Use competitionDetailsDescriptor instead')
const CompetitionDetails$json = {
  '1': 'CompetitionDetails',
  '2': [
    {
      '1': 'competition',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.Competition',
      '10': 'competition'
    },
    {
      '1': 'disciplines',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Discipline',
      '10': 'disciplines'
    },
  ],
};

/// Descriptor for `CompetitionDetails`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List competitionDetailsDescriptor = $convert.base64Decode(
    'ChJDb21wZXRpdGlvbkRldGFpbHMSNwoLY29tcGV0aXRpb24YASABKAsyFS50ZW1wby52MS5Db2'
    '1wZXRpdGlvblILY29tcGV0aXRpb24SNgoLZGlzY2lwbGluZXMYAiADKAsyFC50ZW1wby52MS5E'
    'aXNjaXBsaW5lUgtkaXNjaXBsaW5lcw==');

@$core.Deprecated('Use createCompetitionRequestDescriptor instead')
const CreateCompetitionRequest$json = {
  '1': 'CreateCompetitionRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'location', '3': 3, '4': 1, '5': 9, '10': 'location'},
  ],
};

/// Descriptor for `CreateCompetitionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCompetitionRequestDescriptor =
    $convert.base64Decode(
        'ChhDcmVhdGVDb21wZXRpdGlvblJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRISCgRkYXRlGA'
        'IgASgJUgRkYXRlEhoKCGxvY2F0aW9uGAMgASgJUghsb2NhdGlvbg==');

@$core.Deprecated('Use updateCompetitionRequestDescriptor instead')
const UpdateCompetitionRequest$json = {
  '1': 'UpdateCompetitionRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'location', '3': 3, '4': 1, '5': 9, '10': 'location'},
  ],
};

/// Descriptor for `UpdateCompetitionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateCompetitionRequestDescriptor =
    $convert.base64Decode(
        'ChhVcGRhdGVDb21wZXRpdGlvblJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRISCgRkYXRlGA'
        'IgASgJUgRkYXRlEhoKCGxvY2F0aW9uGAMgASgJUghsb2NhdGlvbg==');

@$core.Deprecated('Use setAgeGroupsRequestDescriptor instead')
const SetAgeGroupsRequest$json = {
  '1': 'SetAgeGroupsRequest',
  '2': [
    {
      '1': 'age_groups',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.AgeGroup',
      '10': 'ageGroups'
    },
  ],
};

/// Descriptor for `SetAgeGroupsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setAgeGroupsRequestDescriptor = $convert.base64Decode(
    'ChNTZXRBZ2VHcm91cHNSZXF1ZXN0EjEKCmFnZV9ncm91cHMYASADKAsyEi50ZW1wby52MS5BZ2'
    'VHcm91cFIJYWdlR3JvdXBz');

@$core.Deprecated('Use setStartedRequestDescriptor instead')
const SetStartedRequest$json = {
  '1': 'SetStartedRequest',
  '2': [
    {'1': 'started', '3': 1, '4': 1, '5': 8, '10': 'started'},
  ],
};

/// Descriptor for `SetStartedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setStartedRequestDescriptor = $convert.base64Decode(
    'ChFTZXRTdGFydGVkUmVxdWVzdBIYCgdzdGFydGVkGAEgASgIUgdzdGFydGVk');

@$core.Deprecated('Use createDisciplineRequestDescriptor instead')
const CreateDisciplineRequest$json = {
  '1': 'CreateDisciplineRequest',
  '2': [
    {'1': 'distance_m', '3': 1, '4': 1, '5': 5, '10': 'distanceM'},
    {
      '1': 'stroke',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Stroke',
      '10': 'stroke'
    },
    {'1': 'lane_count', '3': 3, '4': 1, '5': 5, '10': 'laneCount'},
  ],
};

/// Descriptor for `CreateDisciplineRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createDisciplineRequestDescriptor = $convert.base64Decode(
    'ChdDcmVhdGVEaXNjaXBsaW5lUmVxdWVzdBIdCgpkaXN0YW5jZV9tGAEgASgFUglkaXN0YW5jZU'
    '0SKAoGc3Ryb2tlGAIgASgOMhAudGVtcG8udjEuU3Ryb2tlUgZzdHJva2USHQoKbGFuZV9jb3Vu'
    'dBgDIAEoBVIJbGFuZUNvdW50');

@$core.Deprecated('Use updateDisciplineRequestDescriptor instead')
const UpdateDisciplineRequest$json = {
  '1': 'UpdateDisciplineRequest',
  '2': [
    {'1': 'distance_m', '3': 1, '4': 1, '5': 5, '10': 'distanceM'},
    {
      '1': 'stroke',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Stroke',
      '10': 'stroke'
    },
    {'1': 'lane_count', '3': 3, '4': 1, '5': 5, '10': 'laneCount'},
  ],
};

/// Descriptor for `UpdateDisciplineRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateDisciplineRequestDescriptor = $convert.base64Decode(
    'ChdVcGRhdGVEaXNjaXBsaW5lUmVxdWVzdBIdCgpkaXN0YW5jZV9tGAEgASgFUglkaXN0YW5jZU'
    '0SKAoGc3Ryb2tlGAIgASgOMhAudGVtcG8udjEuU3Ryb2tlUgZzdHJva2USHQoKbGFuZV9jb3Vu'
    'dBgDIAEoBVIJbGFuZUNvdW50');

@$core.Deprecated('Use setDisciplineOrderRequestDescriptor instead')
const SetDisciplineOrderRequest$json = {
  '1': 'SetDisciplineOrderRequest',
  '2': [
    {'1': 'discipline_ids', '3': 1, '4': 3, '5': 3, '10': 'disciplineIds'},
  ],
};

/// Descriptor for `SetDisciplineOrderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDisciplineOrderRequestDescriptor =
    $convert.base64Decode(
        'ChlTZXREaXNjaXBsaW5lT3JkZXJSZXF1ZXN0EiUKDmRpc2NpcGxpbmVfaWRzGAEgAygDUg1kaX'
        'NjaXBsaW5lSWRz');

@$core.Deprecated('Use disciplineListDescriptor instead')
const DisciplineList$json = {
  '1': 'DisciplineList',
  '2': [
    {
      '1': 'disciplines',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Discipline',
      '10': 'disciplines'
    },
  ],
};

/// Descriptor for `DisciplineList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplineListDescriptor = $convert.base64Decode(
    'Cg5EaXNjaXBsaW5lTGlzdBI2CgtkaXNjaXBsaW5lcxgBIAMoCzIULnRlbXBvLnYxLkRpc2NpcG'
    'xpbmVSC2Rpc2NpcGxpbmVz');

@$core.Deprecated('Use clubListDescriptor instead')
const ClubList$json = {
  '1': 'ClubList',
  '2': [
    {
      '1': 'clubs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Club',
      '10': 'clubs'
    },
  ],
};

/// Descriptor for `ClubList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clubListDescriptor = $convert.base64Decode(
    'CghDbHViTGlzdBIkCgVjbHVicxgBIAMoCzIOLnRlbXBvLnYxLkNsdWJSBWNsdWJz');

@$core.Deprecated('Use createClubRequestDescriptor instead')
const CreateClubRequest$json = {
  '1': 'CreateClubRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `CreateClubRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createClubRequestDescriptor = $convert
    .base64Decode('ChFDcmVhdGVDbHViUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1l');

@$core.Deprecated('Use updateClubRequestDescriptor instead')
const UpdateClubRequest$json = {
  '1': 'UpdateClubRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `UpdateClubRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateClubRequestDescriptor = $convert
    .base64Decode('ChFVcGRhdGVDbHViUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1l');

@$core.Deprecated('Use participantListDescriptor instead')
const ParticipantList$json = {
  '1': 'ParticipantList',
  '2': [
    {
      '1': 'participants',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Participant',
      '10': 'participants'
    },
  ],
};

/// Descriptor for `ParticipantList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantListDescriptor = $convert.base64Decode(
    'Cg9QYXJ0aWNpcGFudExpc3QSOQoMcGFydGljaXBhbnRzGAEgAygLMhUudGVtcG8udjEuUGFydG'
    'ljaXBhbnRSDHBhcnRpY2lwYW50cw==');

@$core.Deprecated('Use createParticipantRequestDescriptor instead')
const CreateParticipantRequest$json = {
  '1': 'CreateParticipantRequest',
  '2': [
    {'1': 'first_name', '3': 1, '4': 1, '5': 9, '10': 'firstName'},
    {'1': 'last_name', '3': 2, '4': 1, '5': 9, '10': 'lastName'},
    {'1': 'birth_year', '3': 3, '4': 1, '5': 5, '10': 'birthYear'},
    {
      '1': 'gender',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Gender',
      '10': 'gender'
    },
    {'1': 'club_id', '3': 5, '4': 1, '5': 3, '10': 'clubId'},
    {'1': 'discipline_ids', '3': 6, '4': 3, '5': 3, '10': 'disciplineIds'},
  ],
};

/// Descriptor for `CreateParticipantRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createParticipantRequestDescriptor = $convert.base64Decode(
    'ChhDcmVhdGVQYXJ0aWNpcGFudFJlcXVlc3QSHQoKZmlyc3RfbmFtZRgBIAEoCVIJZmlyc3ROYW'
    '1lEhsKCWxhc3RfbmFtZRgCIAEoCVIIbGFzdE5hbWUSHQoKYmlydGhfeWVhchgDIAEoBVIJYmly'
    'dGhZZWFyEigKBmdlbmRlchgEIAEoDjIQLnRlbXBvLnYxLkdlbmRlclIGZ2VuZGVyEhcKB2NsdW'
    'JfaWQYBSABKANSBmNsdWJJZBIlCg5kaXNjaXBsaW5lX2lkcxgGIAMoA1INZGlzY2lwbGluZUlk'
    'cw==');

@$core.Deprecated('Use updateParticipantRequestDescriptor instead')
const UpdateParticipantRequest$json = {
  '1': 'UpdateParticipantRequest',
  '2': [
    {'1': 'first_name', '3': 1, '4': 1, '5': 9, '10': 'firstName'},
    {'1': 'last_name', '3': 2, '4': 1, '5': 9, '10': 'lastName'},
    {'1': 'birth_year', '3': 3, '4': 1, '5': 5, '10': 'birthYear'},
    {
      '1': 'gender',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Gender',
      '10': 'gender'
    },
    {'1': 'club_id', '3': 5, '4': 1, '5': 3, '10': 'clubId'},
  ],
};

/// Descriptor for `UpdateParticipantRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateParticipantRequestDescriptor = $convert.base64Decode(
    'ChhVcGRhdGVQYXJ0aWNpcGFudFJlcXVlc3QSHQoKZmlyc3RfbmFtZRgBIAEoCVIJZmlyc3ROYW'
    '1lEhsKCWxhc3RfbmFtZRgCIAEoCVIIbGFzdE5hbWUSHQoKYmlydGhfeWVhchgDIAEoBVIJYmly'
    'dGhZZWFyEigKBmdlbmRlchgEIAEoDjIQLnRlbXBvLnYxLkdlbmRlclIGZ2VuZGVyEhcKB2NsdW'
    'JfaWQYBSABKANSBmNsdWJJZA==');

@$core.Deprecated('Use setRegistrationsRequestDescriptor instead')
const SetRegistrationsRequest$json = {
  '1': 'SetRegistrationsRequest',
  '2': [
    {'1': 'discipline_ids', '3': 1, '4': 3, '5': 3, '10': 'disciplineIds'},
  ],
};

/// Descriptor for `SetRegistrationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setRegistrationsRequestDescriptor =
    $convert.base64Decode(
        'ChdTZXRSZWdpc3RyYXRpb25zUmVxdWVzdBIlCg5kaXNjaXBsaW5lX2lkcxgBIAMoA1INZGlzY2'
        'lwbGluZUlkcw==');

@$core.Deprecated('Use importParticipantsRequestDescriptor instead')
const ImportParticipantsRequest$json = {
  '1': 'ImportParticipantsRequest',
  '2': [
    {
      '1': 'source_competition_id',
      '3': 1,
      '4': 1,
      '5': 3,
      '10': 'sourceCompetitionId'
    },
    {'1': 'participant_ids', '3': 2, '4': 3, '5': 3, '10': 'participantIds'},
  ],
};

/// Descriptor for `ImportParticipantsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importParticipantsRequestDescriptor = $convert.base64Decode(
    'ChlJbXBvcnRQYXJ0aWNpcGFudHNSZXF1ZXN0EjIKFXNvdXJjZV9jb21wZXRpdGlvbl9pZBgBIA'
    'EoA1ITc291cmNlQ29tcGV0aXRpb25JZBInCg9wYXJ0aWNpcGFudF9pZHMYAiADKANSDnBhcnRp'
    'Y2lwYW50SWRz');

@$core.Deprecated('Use importParticipantsResponseDescriptor instead')
const ImportParticipantsResponse$json = {
  '1': 'ImportParticipantsResponse',
  '2': [
    {
      '1': 'clubs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Club',
      '10': 'clubs'
    },
    {
      '1': 'participants',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Participant',
      '10': 'participants'
    },
    {'1': 'skipped', '3': 3, '4': 1, '5': 5, '10': 'skipped'},
  ],
};

/// Descriptor for `ImportParticipantsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List importParticipantsResponseDescriptor =
    $convert.base64Decode(
        'ChpJbXBvcnRQYXJ0aWNpcGFudHNSZXNwb25zZRIkCgVjbHVicxgBIAMoCzIOLnRlbXBvLnYxLk'
        'NsdWJSBWNsdWJzEjkKDHBhcnRpY2lwYW50cxgCIAMoCzIVLnRlbXBvLnYxLlBhcnRpY2lwYW50'
        'UgxwYXJ0aWNpcGFudHMSGAoHc2tpcHBlZBgDIAEoBVIHc2tpcHBlZA==');

@$core.Deprecated('Use heatsListDescriptor instead')
const HeatsList$json = {
  '1': 'HeatsList',
  '2': [
    {
      '1': 'disciplines',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.DisciplineHeats',
      '10': 'disciplines'
    },
  ],
};

/// Descriptor for `HeatsList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heatsListDescriptor = $convert.base64Decode(
    'CglIZWF0c0xpc3QSOwoLZGlzY2lwbGluZXMYASADKAsyGS50ZW1wby52MS5EaXNjaXBsaW5lSG'
    'VhdHNSC2Rpc2NpcGxpbmVz');

@$core.Deprecated('Use seedHeatsRequestDescriptor instead')
const SeedHeatsRequest$json = {
  '1': 'SeedHeatsRequest',
};

/// Descriptor for `SeedHeatsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List seedHeatsRequestDescriptor =
    $convert.base64Decode('ChBTZWVkSGVhdHNSZXF1ZXN0');

@$core.Deprecated('Use setHeatsRequestDescriptor instead')
const SetHeatsRequest$json = {
  '1': 'SetHeatsRequest',
  '2': [
    {
      '1': 'heats',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Heat',
      '10': 'heats'
    },
  ],
};

/// Descriptor for `SetHeatsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setHeatsRequestDescriptor = $convert.base64Decode(
    'Cg9TZXRIZWF0c1JlcXVlc3QSJAoFaGVhdHMYASADKAsyDi50ZW1wby52MS5IZWF0UgVoZWF0cw'
    '==');

@$core.Deprecated('Use resultListDescriptor instead')
const ResultList$json = {
  '1': 'ResultList',
  '2': [
    {
      '1': 'results',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Result',
      '10': 'results'
    },
  ],
};

/// Descriptor for `ResultList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resultListDescriptor = $convert.base64Decode(
    'CgpSZXN1bHRMaXN0EioKB3Jlc3VsdHMYASADKAsyEC50ZW1wby52MS5SZXN1bHRSB3Jlc3VsdH'
    'M=');

@$core.Deprecated('Use setResultRequestDescriptor instead')
const SetResultRequest$json = {
  '1': 'SetResultRequest',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.ResultStatus',
      '10': 'status'
    },
    {'1': 'time_ms', '3': 2, '4': 1, '5': 5, '10': 'timeMs'},
    {'1': 'dsq_reason', '3': 3, '4': 1, '5': 9, '10': 'dsqReason'},
  ],
};

/// Descriptor for `SetResultRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setResultRequestDescriptor = $convert.base64Decode(
    'ChBTZXRSZXN1bHRSZXF1ZXN0Ei4KBnN0YXR1cxgBIAEoDjIWLnRlbXBvLnYxLlJlc3VsdFN0YX'
    'R1c1IGc3RhdHVzEhcKB3RpbWVfbXMYAiABKAVSBnRpbWVNcxIdCgpkc3FfcmVhc29uGAMgASgJ'
    'Uglkc3FSZWFzb24=');

@$core.Deprecated('Use errorResponseDescriptor instead')
const ErrorResponse$json = {
  '1': 'ErrorResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ErrorResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List errorResponseDescriptor = $convert.base64Decode(
    'Cg1FcnJvclJlc3BvbnNlEhIKBGNvZGUYASABKAlSBGNvZGUSGAoHbWVzc2FnZRgCIAEoCVIHbW'
    'Vzc2FnZQ==');
