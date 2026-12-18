// This is a generated file - do not edit.
//
// Generated from tempo/v1/competition.proto.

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

@$core.Deprecated('Use strokeDescriptor instead')
const Stroke$json = {
  '1': 'Stroke',
  '2': [
    {'1': 'STROKE_UNSPECIFIED', '2': 0},
    {'1': 'STROKE_FREESTYLE', '2': 1},
    {'1': 'STROKE_BACKSTROKE', '2': 2},
    {'1': 'STROKE_BREASTSTROKE', '2': 3},
    {'1': 'STROKE_BUTTERFLY', '2': 4},
    {'1': 'STROKE_MEDLEY', '2': 5},
  ],
};

/// Descriptor for `Stroke`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List strokeDescriptor = $convert.base64Decode(
    'CgZTdHJva2USFgoSU1RST0tFX1VOU1BFQ0lGSUVEEAASFAoQU1RST0tFX0ZSRUVTVFlMRRABEh'
    'UKEVNUUk9LRV9CQUNLU1RST0tFEAISFwoTU1RST0tFX0JSRUFTVFNUUk9LRRADEhQKEFNUUk9L'
    'RV9CVVRURVJGTFkQBBIRCg1TVFJPS0VfTUVETEVZEAU=');

@$core.Deprecated('Use competitionDescriptor instead')
const Competition$json = {
  '1': 'Competition',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'date', '3': 3, '4': 1, '5': 9, '10': 'date'},
    {'1': 'location', '3': 4, '4': 1, '5': 9, '10': 'location'},
    {'1': 'revision', '3': 5, '4': 1, '5': 3, '10': 'revision'},
    {
      '1': 'age_groups',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.tempo.v1.AgeGroup',
      '10': 'ageGroups'
    },
    {'1': 'started', '3': 7, '4': 1, '5': 8, '10': 'started'},
    {'1': 'was_started', '3': 8, '4': 1, '5': 8, '10': 'wasStarted'},
  ],
};

/// Descriptor for `Competition`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List competitionDescriptor = $convert.base64Decode(
    'CgtDb21wZXRpdGlvbhIOCgJpZBgBIAEoA1ICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZRISCgRkYX'
    'RlGAMgASgJUgRkYXRlEhoKCGxvY2F0aW9uGAQgASgJUghsb2NhdGlvbhIaCghyZXZpc2lvbhgF'
    'IAEoA1IIcmV2aXNpb24SMQoKYWdlX2dyb3VwcxgGIAMoCzISLnRlbXBvLnYxLkFnZUdyb3VwUg'
    'lhZ2VHcm91cHMSGAoHc3RhcnRlZBgHIAEoCFIHc3RhcnRlZBIfCgt3YXNfc3RhcnRlZBgIIAEo'
    'CFIKd2FzU3RhcnRlZA==');

@$core.Deprecated('Use ageGroupDescriptor instead')
const AgeGroup$json = {
  '1': 'AgeGroup',
  '2': [
    {
      '1': 'min_age',
      '3': 1,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'minAge',
      '17': true
    },
    {
      '1': 'max_age',
      '3': 2,
      '4': 1,
      '5': 5,
      '9': 1,
      '10': 'maxAge',
      '17': true
    },
  ],
  '8': [
    {'1': '_min_age'},
    {'1': '_max_age'},
  ],
};

/// Descriptor for `AgeGroup`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ageGroupDescriptor = $convert.base64Decode(
    'CghBZ2VHcm91cBIcCgdtaW5fYWdlGAEgASgFSABSBm1pbkFnZYgBARIcCgdtYXhfYWdlGAIgAS'
    'gFSAFSBm1heEFnZYgBAUIKCghfbWluX2FnZUIKCghfbWF4X2FnZQ==');

@$core.Deprecated('Use disciplineDescriptor instead')
const Discipline$json = {
  '1': 'Discipline',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'competition_id', '3': 2, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'distance_m', '3': 3, '4': 1, '5': 5, '10': 'distanceM'},
    {
      '1': 'stroke',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Stroke',
      '10': 'stroke'
    },
    {'1': 'lane_count', '3': 5, '4': 1, '5': 5, '10': 'laneCount'},
    {'1': 'position', '3': 6, '4': 1, '5': 5, '10': 'position'},
    {'1': 'revision', '3': 7, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `Discipline`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disciplineDescriptor = $convert.base64Decode(
    'CgpEaXNjaXBsaW5lEg4KAmlkGAEgASgDUgJpZBIlCg5jb21wZXRpdGlvbl9pZBgCIAEoA1INY2'
    '9tcGV0aXRpb25JZBIdCgpkaXN0YW5jZV9tGAMgASgFUglkaXN0YW5jZU0SKAoGc3Ryb2tlGAQg'
    'ASgOMhAudGVtcG8udjEuU3Ryb2tlUgZzdHJva2USHQoKbGFuZV9jb3VudBgFIAEoBVIJbGFuZU'
    'NvdW50EhoKCHBvc2l0aW9uGAYgASgFUghwb3NpdGlvbhIaCghyZXZpc2lvbhgHIAEoA1IIcmV2'
    'aXNpb24=');
