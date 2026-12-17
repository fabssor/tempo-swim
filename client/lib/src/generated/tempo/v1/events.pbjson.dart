// This is a generated file - do not edit.
//
// Generated from tempo/v1/events.proto.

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

@$core.Deprecated('Use eventDescriptor instead')
const Event$json = {
  '1': 'Event',
  '2': [
    {'1': 'revision', '3': 1, '4': 1, '5': 3, '10': 'revision'},
    {
      '1': 'heats',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.DisciplineHeats',
      '10': 'heats'
    },
    {
      '1': 'hello',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.Hello',
      '9': 0,
      '10': 'hello'
    },
    {
      '1': 'resync_required',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ResyncRequired',
      '9': 0,
      '10': 'resyncRequired'
    },
    {
      '1': 'competition_changed',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.CompetitionChanged',
      '9': 0,
      '10': 'competitionChanged'
    },
    {
      '1': 'competition_deleted',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.CompetitionDeleted',
      '9': 0,
      '10': 'competitionDeleted'
    },
    {
      '1': 'discipline_changed',
      '3': 30,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.DisciplineChanged',
      '9': 0,
      '10': 'disciplineChanged'
    },
    {
      '1': 'discipline_deleted',
      '3': 31,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.DisciplineDeleted',
      '9': 0,
      '10': 'disciplineDeleted'
    },
    {
      '1': 'disciplines_reordered',
      '3': 32,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.DisciplinesReordered',
      '9': 0,
      '10': 'disciplinesReordered'
    },
    {
      '1': 'club_changed',
      '3': 40,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ClubChanged',
      '9': 0,
      '10': 'clubChanged'
    },
    {
      '1': 'club_deleted',
      '3': 41,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ClubDeleted',
      '9': 0,
      '10': 'clubDeleted'
    },
    {
      '1': 'participant_changed',
      '3': 50,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ParticipantChanged',
      '9': 0,
      '10': 'participantChanged'
    },
    {
      '1': 'participant_deleted',
      '3': 51,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ParticipantDeleted',
      '9': 0,
      '10': 'participantDeleted'
    },
    {
      '1': 'participants_imported',
      '3': 52,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ParticipantsImported',
      '9': 0,
      '10': 'participantsImported'
    },
    {
      '1': 'heats_changed',
      '3': 60,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.HeatsChanged',
      '9': 0,
      '10': 'heatsChanged'
    },
    {
      '1': 'result_changed',
      '3': 70,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ResultChanged',
      '9': 0,
      '10': 'resultChanged'
    },
    {
      '1': 'result_deleted',
      '3': 71,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.ResultDeleted',
      '9': 0,
      '10': 'resultDeleted'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `Event`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventDescriptor = $convert.base64Decode(
    'CgVFdmVudBIaCghyZXZpc2lvbhgBIAEoA1IIcmV2aXNpb24SLwoFaGVhdHMYAiADKAsyGS50ZW'
    '1wby52MS5EaXNjaXBsaW5lSGVhdHNSBWhlYXRzEicKBWhlbGxvGAogASgLMg8udGVtcG8udjEu'
    'SGVsbG9IAFIFaGVsbG8SQwoPcmVzeW5jX3JlcXVpcmVkGAsgASgLMhgudGVtcG8udjEuUmVzeW'
    '5jUmVxdWlyZWRIAFIOcmVzeW5jUmVxdWlyZWQSTwoTY29tcGV0aXRpb25fY2hhbmdlZBgUIAEo'
    'CzIcLnRlbXBvLnYxLkNvbXBldGl0aW9uQ2hhbmdlZEgAUhJjb21wZXRpdGlvbkNoYW5nZWQSTw'
    'oTY29tcGV0aXRpb25fZGVsZXRlZBgVIAEoCzIcLnRlbXBvLnYxLkNvbXBldGl0aW9uRGVsZXRl'
    'ZEgAUhJjb21wZXRpdGlvbkRlbGV0ZWQSTAoSZGlzY2lwbGluZV9jaGFuZ2VkGB4gASgLMhsudG'
    'VtcG8udjEuRGlzY2lwbGluZUNoYW5nZWRIAFIRZGlzY2lwbGluZUNoYW5nZWQSTAoSZGlzY2lw'
    'bGluZV9kZWxldGVkGB8gASgLMhsudGVtcG8udjEuRGlzY2lwbGluZURlbGV0ZWRIAFIRZGlzY2'
    'lwbGluZURlbGV0ZWQSVQoVZGlzY2lwbGluZXNfcmVvcmRlcmVkGCAgASgLMh4udGVtcG8udjEu'
    'RGlzY2lwbGluZXNSZW9yZGVyZWRIAFIUZGlzY2lwbGluZXNSZW9yZGVyZWQSOgoMY2x1Yl9jaG'
    'FuZ2VkGCggASgLMhUudGVtcG8udjEuQ2x1YkNoYW5nZWRIAFILY2x1YkNoYW5nZWQSOgoMY2x1'
    'Yl9kZWxldGVkGCkgASgLMhUudGVtcG8udjEuQ2x1YkRlbGV0ZWRIAFILY2x1YkRlbGV0ZWQSTw'
    'oTcGFydGljaXBhbnRfY2hhbmdlZBgyIAEoCzIcLnRlbXBvLnYxLlBhcnRpY2lwYW50Q2hhbmdl'
    'ZEgAUhJwYXJ0aWNpcGFudENoYW5nZWQSTwoTcGFydGljaXBhbnRfZGVsZXRlZBgzIAEoCzIcLn'
    'RlbXBvLnYxLlBhcnRpY2lwYW50RGVsZXRlZEgAUhJwYXJ0aWNpcGFudERlbGV0ZWQSVQoVcGFy'
    'dGljaXBhbnRzX2ltcG9ydGVkGDQgASgLMh4udGVtcG8udjEuUGFydGljaXBhbnRzSW1wb3J0ZW'
    'RIAFIUcGFydGljaXBhbnRzSW1wb3J0ZWQSPQoNaGVhdHNfY2hhbmdlZBg8IAEoCzIWLnRlbXBv'
    'LnYxLkhlYXRzQ2hhbmdlZEgAUgxoZWF0c0NoYW5nZWQSQAoOcmVzdWx0X2NoYW5nZWQYRiABKA'
    'syFy50ZW1wby52MS5SZXN1bHRDaGFuZ2VkSABSDXJlc3VsdENoYW5nZWQSQAoOcmVzdWx0X2Rl'
    'bGV0ZWQYRyABKAsyFy50ZW1wby52MS5SZXN1bHREZWxldGVkSABSDXJlc3VsdERlbGV0ZWRCCQ'
    'oHcGF5bG9hZA==');

@$core.Deprecated('Use helloDescriptor instead')
const Hello$json = {
  '1': 'Hello',
  '2': [
    {'1': 'instance_id', '3': 1, '4': 1, '5': 9, '10': 'instanceId'},
    {'1': 'revision', '3': 2, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `Hello`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List helloDescriptor = $convert.base64Decode(
    'CgVIZWxsbxIfCgtpbnN0YW5jZV9pZBgBIAEoCVIKaW5zdGFuY2VJZBIaCghyZXZpc2lvbhgCIA'
    'EoA1IIcmV2aXNpb24=');

@$core.Deprecated('Use resyncRequiredDescriptor instead')
const ResyncRequired$json = {
  '1': 'ResyncRequired',
};

/// Descriptor for `ResyncRequired`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resyncRequiredDescriptor =
    $convert.base64Decode('Cg5SZXN5bmNSZXF1aXJlZA==');

@$core.Deprecated('Use competitionChangedDescriptor instead')
const CompetitionChanged$json = {
  '1': 'CompetitionChanged',
  '2': [
    {
      '1': 'competition',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.Competition',
      '10': 'competition'
    },
  ],
};

/// Descriptor for `CompetitionChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List competitionChangedDescriptor = $convert.base64Decode(
    'ChJDb21wZXRpdGlvbkNoYW5nZWQSNwoLY29tcGV0aXRpb24YASABKAsyFS50ZW1wby52MS5Db2'
    '1wZXRpdGlvblILY29tcGV0aXRpb24=');

@$core.Deprecated('Use competitionDeletedDescriptor instead')
const CompetitionDeleted$json = {
  '1': 'CompetitionDeleted',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
  ],
};

/// Descriptor for `CompetitionDeleted`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List competitionDeletedDescriptor = $convert.base64Decode(
    'ChJDb21wZXRpdGlvbkRlbGV0ZWQSJQoOY29tcGV0aXRpb25faWQYASABKANSDWNvbXBldGl0aW'
    '9uSWQ=');

@$core.Deprecated('Use disciplineChangedDescriptor instead')
const DisciplineChanged$json = {
  '1': 'DisciplineChanged',
  '2': [
    {
      '1': 'discipline',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.Discipline',
      '10': 'discipline'
    },
  ],
};

/// Descriptor for `DisciplineChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplineChangedDescriptor = $convert.base64Decode(
    'ChFEaXNjaXBsaW5lQ2hhbmdlZBI0CgpkaXNjaXBsaW5lGAEgASgLMhQudGVtcG8udjEuRGlzY2'
    'lwbGluZVIKZGlzY2lwbGluZQ==');

@$core.Deprecated('Use disciplineDeletedDescriptor instead')
const DisciplineDeleted$json = {
  '1': 'DisciplineDeleted',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'discipline_id', '3': 2, '4': 1, '5': 3, '10': 'disciplineId'},
  ],
};

/// Descriptor for `DisciplineDeleted`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplineDeletedDescriptor = $convert.base64Decode(
    'ChFEaXNjaXBsaW5lRGVsZXRlZBIlCg5jb21wZXRpdGlvbl9pZBgBIAEoA1INY29tcGV0aXRpb2'
    '5JZBIjCg1kaXNjaXBsaW5lX2lkGAIgASgDUgxkaXNjaXBsaW5lSWQ=');

@$core.Deprecated('Use disciplinesReorderedDescriptor instead')
const DisciplinesReordered$json = {
  '1': 'DisciplinesReordered',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'discipline_ids', '3': 2, '4': 3, '5': 3, '10': 'disciplineIds'},
  ],
};

/// Descriptor for `DisciplinesReordered`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplinesReorderedDescriptor = $convert.base64Decode(
    'ChREaXNjaXBsaW5lc1Jlb3JkZXJlZBIlCg5jb21wZXRpdGlvbl9pZBgBIAEoA1INY29tcGV0aX'
    'Rpb25JZBIlCg5kaXNjaXBsaW5lX2lkcxgCIAMoA1INZGlzY2lwbGluZUlkcw==');

@$core.Deprecated('Use clubChangedDescriptor instead')
const ClubChanged$json = {
  '1': 'ClubChanged',
  '2': [
    {'1': 'club', '3': 1, '4': 1, '5': 11, '6': '.tempo.v1.Club', '10': 'club'},
  ],
};

/// Descriptor for `ClubChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clubChangedDescriptor = $convert.base64Decode(
    'CgtDbHViQ2hhbmdlZBIiCgRjbHViGAEgASgLMg4udGVtcG8udjEuQ2x1YlIEY2x1Yg==');

@$core.Deprecated('Use clubDeletedDescriptor instead')
const ClubDeleted$json = {
  '1': 'ClubDeleted',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'club_id', '3': 2, '4': 1, '5': 3, '10': 'clubId'},
  ],
};

/// Descriptor for `ClubDeleted`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clubDeletedDescriptor = $convert.base64Decode(
    'CgtDbHViRGVsZXRlZBIlCg5jb21wZXRpdGlvbl9pZBgBIAEoA1INY29tcGV0aXRpb25JZBIXCg'
    'djbHViX2lkGAIgASgDUgZjbHViSWQ=');

@$core.Deprecated('Use participantChangedDescriptor instead')
const ParticipantChanged$json = {
  '1': 'ParticipantChanged',
  '2': [
    {
      '1': 'participant',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.Participant',
      '10': 'participant'
    },
  ],
};

/// Descriptor for `ParticipantChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantChangedDescriptor = $convert.base64Decode(
    'ChJQYXJ0aWNpcGFudENoYW5nZWQSNwoLcGFydGljaXBhbnQYASABKAsyFS50ZW1wby52MS5QYX'
    'J0aWNpcGFudFILcGFydGljaXBhbnQ=');

@$core.Deprecated('Use participantDeletedDescriptor instead')
const ParticipantDeleted$json = {
  '1': 'ParticipantDeleted',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'participant_id', '3': 2, '4': 1, '5': 3, '10': 'participantId'},
  ],
};

/// Descriptor for `ParticipantDeleted`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantDeletedDescriptor = $convert.base64Decode(
    'ChJQYXJ0aWNpcGFudERlbGV0ZWQSJQoOY29tcGV0aXRpb25faWQYASABKANSDWNvbXBldGl0aW'
    '9uSWQSJQoOcGFydGljaXBhbnRfaWQYAiABKANSDXBhcnRpY2lwYW50SWQ=');

@$core.Deprecated('Use participantsImportedDescriptor instead')
const ParticipantsImported$json = {
  '1': 'ParticipantsImported',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {
      '1': 'clubs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Club',
      '10': 'clubs'
    },
    {
      '1': 'participants',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Participant',
      '10': 'participants'
    },
  ],
};

/// Descriptor for `ParticipantsImported`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantsImportedDescriptor = $convert.base64Decode(
    'ChRQYXJ0aWNpcGFudHNJbXBvcnRlZBIlCg5jb21wZXRpdGlvbl9pZBgBIAEoA1INY29tcGV0aX'
    'Rpb25JZBIkCgVjbHVicxgCIAMoCzIOLnRlbXBvLnYxLkNsdWJSBWNsdWJzEjkKDHBhcnRpY2lw'
    'YW50cxgDIAMoCzIVLnRlbXBvLnYxLlBhcnRpY2lwYW50UgxwYXJ0aWNpcGFudHM=');

@$core.Deprecated('Use heatsChangedDescriptor instead')
const HeatsChanged$json = {
  '1': 'HeatsChanged',
  '2': [
    {
      '1': 'heats',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.DisciplineHeats',
      '10': 'heats'
    },
  ],
};

/// Descriptor for `HeatsChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heatsChangedDescriptor = $convert.base64Decode(
    'CgxIZWF0c0NoYW5nZWQSLwoFaGVhdHMYASABKAsyGS50ZW1wby52MS5EaXNjaXBsaW5lSGVhdH'
    'NSBWhlYXRz');

@$core.Deprecated('Use resultChangedDescriptor instead')
const ResultChanged$json = {
  '1': 'ResultChanged',
  '2': [
    {
      '1': 'result',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.tempo.v1.Result',
      '10': 'result'
    },
  ],
};

/// Descriptor for `ResultChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resultChangedDescriptor = $convert.base64Decode(
    'Cg1SZXN1bHRDaGFuZ2VkEigKBnJlc3VsdBgBIAEoCzIQLnRlbXBvLnYxLlJlc3VsdFIGcmVzdW'
    'x0');

@$core.Deprecated('Use resultDeletedDescriptor instead')
const ResultDeleted$json = {
  '1': 'ResultDeleted',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'discipline_id', '3': 2, '4': 1, '5': 3, '10': 'disciplineId'},
    {'1': 'participant_id', '3': 3, '4': 1, '5': 3, '10': 'participantId'},
  ],
};

/// Descriptor for `ResultDeleted`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resultDeletedDescriptor = $convert.base64Decode(
    'Cg1SZXN1bHREZWxldGVkEiUKDmNvbXBldGl0aW9uX2lkGAEgASgDUg1jb21wZXRpdGlvbklkEi'
    'MKDWRpc2NpcGxpbmVfaWQYAiABKANSDGRpc2NpcGxpbmVJZBIlCg5wYXJ0aWNpcGFudF9pZBgD'
    'IAEoA1INcGFydGljaXBhbnRJZA==');
