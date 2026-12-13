// This is a generated file - do not edit.
//
// Generated from tempo/v1/result.proto.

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

@$core.Deprecated('Use resultStatusDescriptor instead')
const ResultStatus$json = {
  '1': 'ResultStatus',
  '2': [
    {'1': 'RESULT_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'RESULT_STATUS_OK', '2': 1},
    {'1': 'RESULT_STATUS_DNS', '2': 2},
    {'1': 'RESULT_STATUS_DNF', '2': 3},
    {'1': 'RESULT_STATUS_DSQ', '2': 4},
  ],
};

/// Descriptor for `ResultStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List resultStatusDescriptor = $convert.base64Decode(
    'CgxSZXN1bHRTdGF0dXMSHQoZUkVTVUxUX1NUQVRVU19VTlNQRUNJRklFRBAAEhQKEFJFU1VMVF'
    '9TVEFUVVNfT0sQARIVChFSRVNVTFRfU1RBVFVTX0ROUxACEhUKEVJFU1VMVF9TVEFUVVNfRE5G'
    'EAMSFQoRUkVTVUxUX1NUQVRVU19EU1EQBA==');

@$core.Deprecated('Use resultDescriptor instead')
const Result$json = {
  '1': 'Result',
  '2': [
    {'1': 'competition_id', '3': 1, '4': 1, '5': 3, '10': 'competitionId'},
    {'1': 'discipline_id', '3': 2, '4': 1, '5': 3, '10': 'disciplineId'},
    {'1': 'participant_id', '3': 3, '4': 1, '5': 3, '10': 'participantId'},
    {
      '1': 'status',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.tempo.v1.ResultStatus',
      '10': 'status'
    },
    {'1': 'time_ms', '3': 5, '4': 1, '5': 5, '10': 'timeMs'},
    {'1': 'dsq_reason', '3': 6, '4': 1, '5': 9, '10': 'dsqReason'},
    {'1': 'revision', '3': 7, '4': 1, '5': 3, '10': 'revision'},
  ],
};

/// Descriptor for `Result`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resultDescriptor = $convert.base64Decode(
    'CgZSZXN1bHQSJQoOY29tcGV0aXRpb25faWQYASABKANSDWNvbXBldGl0aW9uSWQSIwoNZGlzY2'
    'lwbGluZV9pZBgCIAEoA1IMZGlzY2lwbGluZUlkEiUKDnBhcnRpY2lwYW50X2lkGAMgASgDUg1w'
    'YXJ0aWNpcGFudElkEi4KBnN0YXR1cxgEIAEoDjIWLnRlbXBvLnYxLlJlc3VsdFN0YXR1c1IGc3'
    'RhdHVzEhcKB3RpbWVfbXMYBSABKAVSBnRpbWVNcxIdCgpkc3FfcmVhc29uGAYgASgJUglkc3FS'
    'ZWFzb24SGgoIcmV2aXNpb24YByABKANSCHJldmlzaW9u');
