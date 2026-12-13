// This is a generated file - do not edit.
//
// Generated from tempo/v1/heat.proto.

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

@$core.Deprecated('Use disciplineHeatsDescriptor instead')
const DisciplineHeats$json = {
  '1': 'DisciplineHeats',
  '2': [
    {'1': 'discipline_id', '3': 1, '4': 1, '5': 3, '10': 'disciplineId'},
    {'1': 'competition_id', '3': 2, '4': 1, '5': 3, '10': 'competitionId'},
    {
      '1': 'heats',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.Heat',
      '10': 'heats'
    },
    {'1': 'revision', '3': 4, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `DisciplineHeats`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplineHeatsDescriptor = $convert.base64Decode(
    'Cg9EaXNjaXBsaW5lSGVhdHMSIwoNZGlzY2lwbGluZV9pZBgBIAEoA1IMZGlzY2lwbGluZUlkEi'
    'UKDmNvbXBldGl0aW9uX2lkGAIgASgDUg1jb21wZXRpdGlvbklkEiQKBWhlYXRzGAMgAygLMg4u'
    'dGVtcG8udjEuSGVhdFIFaGVhdHMSGgoIcmV2aXNpb24YBCABKANSCHJldmlzaW9u');

@$core.Deprecated('Use heatDescriptor instead')
const Heat$json = {
  '1': 'Heat',
  '2': [
    {'1': 'number', '3': 1, '4': 1, '5': 5, '10': 'number'},
    {'1': 'age_group_index', '3': 2, '4': 1, '5': 5, '10': 'ageGroupIndex'},
    {
      '1': 'gender',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Gender',
      '10': 'gender'
    },
    {
      '1': 'lanes',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.LaneAssignment',
      '10': 'lanes'
    },
  ],
};

/// Descriptor for `Heat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heatDescriptor = $convert.base64Decode(
    'CgRIZWF0EhYKBm51bWJlchgBIAEoBVIGbnVtYmVyEiYKD2FnZV9ncm91cF9pbmRleBgCIAEoBV'
    'INYWdlR3JvdXBJbmRleBIoCgZnZW5kZXIYAyABKA4yEC50ZW1wby52MS5HZW5kZXJSBmdlbmRl'
    'chIuCgVsYW5lcxgEIAMoCzIYLnRlbXBvLnYxLkxhbmVBc3NpZ25tZW50UgVsYW5lcw==');

@$core.Deprecated('Use laneAssignmentDescriptor instead')
const LaneAssignment$json = {
  '1': 'LaneAssignment',
  '2': [
    {'1': 'lane', '3': 1, '4': 1, '5': 5, '10': 'lane'},
    {'1': 'participant_id', '3': 2, '4': 1, '5': 3, '10': 'participantId'},
  ],
};

/// Descriptor for `LaneAssignment`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List laneAssignmentDescriptor = $convert.base64Decode(
    'Cg5MYW5lQXNzaWdubWVudBISCgRsYW5lGAEgASgFUgRsYW5lEiUKDnBhcnRpY2lwYW50X2lkGA'
    'IgASgDUg1wYXJ0aWNpcGFudElk');
