// This is a generated file - do not edit.
//
// Generated from tempo/v1/participant.proto.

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

@$core.Deprecated('Use genderDescriptor instead')
const Gender$json = {
  '1': 'Gender',
  '2': [
    {'1': 'GENDER_UNSPECIFIED', '2': 0},
    {'1': 'GENDER_MALE', '2': 1},
    {'1': 'GENDER_FEMALE', '2': 2},
  ],
};

/// Descriptor for `Gender`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List genderDescriptor = $convert.base64Decode(
    'CgZHZW5kZXISFgoSR0VOREVSX1VOU1BFQ0lGSUVEEAASDwoLR0VOREVSX01BTEUQARIRCg1HRU'
    '5ERVJfRkVNQUxFEAI=');

@$core.Deprecated('Use clubDescriptor instead')
const Club$json = {
  '1': 'Club',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'competition_id', '3': 2, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'revision', '3': 4, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `Club`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clubDescriptor = $convert.base64Decode(
    'CgRDbHViEg4KAmlkGAEgASgDUgJpZBIlCg5jb21wZXRpdGlvbl9pZBgCIAEoA1INY29tcGV0aX'
    'Rpb25JZBISCgRuYW1lGAMgASgJUgRuYW1lEhoKCHJldmlzaW9uGAQgASgDUghyZXZpc2lvbg==');

@$core.Deprecated('Use participantDescriptor instead')
const Participant$json = {
  '1': 'Participant',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'competition_id', '3': 2, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'first_name', '3': 3, '4': 1, '5': 9, '10': 'firstName'},
    {'1': 'last_name', '3': 4, '4': 1, '5': 9, '10': 'lastName'},
    {'1': 'birth_year', '3': 5, '4': 1, '5': 5, '10': 'birthYear'},
    {
      '1': 'gender',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.Gender',
      '10': 'gender'
    },
    {'1': 'club_id', '3': 7, '4': 1, '5': 3, '10': 'clubId'},
    {'1': 'discipline_ids', '3': 8, '4': 3, '5': 3, '10': 'disciplineIds'},
    {'1': 'revision', '3': 9, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `Participant`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List participantDescriptor = $convert.base64Decode(
    'CgtQYXJ0aWNpcGFudBIOCgJpZBgBIAEoA1ICaWQSJQoOY29tcGV0aXRpb25faWQYAiABKANSDW'
    'NvbXBldGl0aW9uSWQSHQoKZmlyc3RfbmFtZRgDIAEoCVIJZmlyc3ROYW1lEhsKCWxhc3RfbmFt'
    'ZRgEIAEoCVIIbGFzdE5hbWUSHQoKYmlydGhfeWVhchgFIAEoBVIJYmlydGhZZWFyEigKBmdlbm'
    'RlchgGIAEoDjIQLnRlbXBvLnYxLkdlbmRlclIGZ2VuZGVyEhcKB2NsdWJfaWQYByABKANSBmNs'
    'dWJJZBIlCg5kaXNjaXBsaW5lX2lkcxgIIAMoA1INZGlzY2lwbGluZUlkcxIaCghyZXZpc2lvbh'
    'gJIAEoA1IIcmV2aXNpb24=');
