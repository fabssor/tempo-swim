// This is a generated file - do not edit.
//
// Generated from swim/v1/events.proto.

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
      '1': 'hello',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.Hello',
      '9': 0,
      '10': 'hello'
    },
    {
      '1': 'resync_required',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.ResyncRequired',
      '9': 0,
      '10': 'resyncRequired'
    },
    {
      '1': 'competition_changed',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.CompetitionChanged',
      '9': 0,
      '10': 'competitionChanged'
    },
    {
      '1': 'competition_deleted',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.CompetitionDeleted',
      '9': 0,
      '10': 'competitionDeleted'
    },
    {
      '1': 'discipline_changed',
      '3': 30,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.DisciplineChanged',
      '9': 0,
      '10': 'disciplineChanged'
    },
    {
      '1': 'discipline_deleted',
      '3': 31,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.DisciplineDeleted',
      '9': 0,
      '10': 'disciplineDeleted'
    },
    {
      '1': 'disciplines_reordered',
      '3': 32,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.DisciplinesReordered',
      '9': 0,
      '10': 'disciplinesReordered'
    },
    {
      '1': 'club_changed',
      '3': 40,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.ClubChanged',
      '9': 0,
      '10': 'clubChanged'
    },
    {
      '1': 'club_deleted',
      '3': 41,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.ClubDeleted',
      '9': 0,
      '10': 'clubDeleted'
    },
    {
      '1': 'participant_changed',
      '3': 50,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.ParticipantChanged',
      '9': 0,
      '10': 'participantChanged'
    },
    {
      '1': 'participant_deleted',
      '3': 51,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.ParticipantDeleted',
      '9': 0,
      '10': 'participantDeleted'
    },
    {
      '1': 'participants_imported',
      '3': 52,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.ParticipantsImported',
      '9': 0,
      '10': 'participantsImported'
    },
    {
      '1': 'heats_changed',
      '3': 60,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.HeatsChanged',
      '9': 0,
      '10': 'heatsChanged'
    },
  ],
  '8': [
    {'1': 'payload'},
  ],
};

/// Descriptor for `Event`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventDescriptor = $convert.base64Decode(
    'CgVFdmVudBIaCghyZXZpc2lvbhgBIAEoA1IIcmV2aXNpb24SJgoFaGVsbG8YCiABKAsyDi5zd2'
    'ltLnYxLkhlbGxvSABSBWhlbGxvEkIKD3Jlc3luY19yZXF1aXJlZBgLIAEoCzIXLnN3aW0udjEu'
    'UmVzeW5jUmVxdWlyZWRIAFIOcmVzeW5jUmVxdWlyZWQSTgoTY29tcGV0aXRpb25fY2hhbmdlZB'
    'gUIAEoCzIbLnN3aW0udjEuQ29tcGV0aXRpb25DaGFuZ2VkSABSEmNvbXBldGl0aW9uQ2hhbmdl'
    'ZBJOChNjb21wZXRpdGlvbl9kZWxldGVkGBUgASgLMhsuc3dpbS52MS5Db21wZXRpdGlvbkRlbG'
    'V0ZWRIAFISY29tcGV0aXRpb25EZWxldGVkEksKEmRpc2NpcGxpbmVfY2hhbmdlZBgeIAEoCzIa'
    'LnN3aW0udjEuRGlzY2lwbGluZUNoYW5nZWRIAFIRZGlzY2lwbGluZUNoYW5nZWQSSwoSZGlzY2'
    'lwbGluZV9kZWxldGVkGB8gASgLMhouc3dpbS52MS5EaXNjaXBsaW5lRGVsZXRlZEgAUhFkaXNj'
    'aXBsaW5lRGVsZXRlZBJUChVkaXNjaXBsaW5lc19yZW9yZGVyZWQYICABKAsyHS5zd2ltLnYxLk'
    'Rpc2NpcGxpbmVzUmVvcmRlcmVkSABSFGRpc2NpcGxpbmVzUmVvcmRlcmVkEjkKDGNsdWJfY2hh'
    'bmdlZBgoIAEoCzIULnN3aW0udjEuQ2x1YkNoYW5nZWRIAFILY2x1YkNoYW5nZWQSOQoMY2x1Yl'
    '9kZWxldGVkGCkgASgLMhQuc3dpbS52MS5DbHViRGVsZXRlZEgAUgtjbHViRGVsZXRlZBJOChNw'
    'YXJ0aWNpcGFudF9jaGFuZ2VkGDIgASgLMhsuc3dpbS52MS5QYXJ0aWNpcGFudENoYW5nZWRIAF'
    'IScGFydGljaXBhbnRDaGFuZ2VkEk4KE3BhcnRpY2lwYW50X2RlbGV0ZWQYMyABKAsyGy5zd2lt'
    'LnYxLlBhcnRpY2lwYW50RGVsZXRlZEgAUhJwYXJ0aWNpcGFudERlbGV0ZWQSVAoVcGFydGljaX'
    'BhbnRzX2ltcG9ydGVkGDQgASgLMh0uc3dpbS52MS5QYXJ0aWNpcGFudHNJbXBvcnRlZEgAUhRw'
    'YXJ0aWNpcGFudHNJbXBvcnRlZBI8Cg1oZWF0c19jaGFuZ2VkGDwgASgLMhUuc3dpbS52MS5IZW'
    'F0c0NoYW5nZWRIAFIMaGVhdHNDaGFuZ2VkQgkKB3BheWxvYWQ=');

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
      '6': '.swim.v1.Competition',
      '10': 'competition'
    },
  ],
};

/// Descriptor for `CompetitionChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List competitionChangedDescriptor = $convert.base64Decode(
    'ChJDb21wZXRpdGlvbkNoYW5nZWQSNgoLY29tcGV0aXRpb24YASABKAsyFC5zd2ltLnYxLkNvbX'
    'BldGl0aW9uUgtjb21wZXRpdGlvbg==');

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
      '6': '.swim.v1.Discipline',
      '10': 'discipline'
    },
  ],
};

/// Descriptor for `DisciplineChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplineChangedDescriptor = $convert.base64Decode(
    'ChFEaXNjaXBsaW5lQ2hhbmdlZBIzCgpkaXNjaXBsaW5lGAEgASgLMhMuc3dpbS52MS5EaXNjaX'
    'BsaW5lUgpkaXNjaXBsaW5l');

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
    {'1': 'club', '3': 1, '4': 1, '5': 11, '6': '.swim.v1.Club', '10': 'club'},
  ],
};

/// Descriptor for `ClubChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clubChangedDescriptor = $convert.base64Decode(
    'CgtDbHViQ2hhbmdlZBIhCgRjbHViGAEgASgLMg0uc3dpbS52MS5DbHViUgRjbHVi');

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
      '6': '.swim.v1.Participant',
      '10': 'participant'
    },
  ],
};

/// Descriptor for `ParticipantChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantChangedDescriptor = $convert.base64Decode(
    'ChJQYXJ0aWNpcGFudENoYW5nZWQSNgoLcGFydGljaXBhbnQYASABKAsyFC5zd2ltLnYxLlBhcn'
    'RpY2lwYW50UgtwYXJ0aWNpcGFudA==');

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
      '6': '.swim.v1.Club',
      '10': 'clubs'
    },
    {
      '1': 'participants',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.swim.v1.Participant',
      '10': 'participants'
    },
  ],
};

/// Descriptor for `ParticipantsImported`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantsImportedDescriptor = $convert.base64Decode(
    'ChRQYXJ0aWNpcGFudHNJbXBvcnRlZBIlCg5jb21wZXRpdGlvbl9pZBgBIAEoA1INY29tcGV0aX'
    'Rpb25JZBIjCgVjbHVicxgCIAMoCzINLnN3aW0udjEuQ2x1YlIFY2x1YnMSOAoMcGFydGljaXBh'
    'bnRzGAMgAygLMhQuc3dpbS52MS5QYXJ0aWNpcGFudFIMcGFydGljaXBhbnRz');

@$core.Deprecated('Use heatsChangedDescriptor instead')
const HeatsChanged$json = {
  '1': 'HeatsChanged',
  '2': [
    {
      '1': 'heats',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.swim.v1.DisciplineHeats',
      '10': 'heats'
    },
  ],
};

/// Descriptor for `HeatsChanged`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heatsChangedDescriptor = $convert.base64Decode(
    'CgxIZWF0c0NoYW5nZWQSLgoFaGVhdHMYASABKAsyGC5zd2ltLnYxLkRpc2NpcGxpbmVIZWF0c1'
    'IFaGVhdHM=');
