// This is a generated file - do not edit.
//
// Generated from tempo/v1/result.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class ResultStatus extends $pb.ProtobufEnum {
  static const ResultStatus RESULT_STATUS_UNSPECIFIED =
      ResultStatus._(0, _omitEnumNames ? '' : 'RESULT_STATUS_UNSPECIFIED');

  /// Finished; time_ms is the final time.
  static const ResultStatus RESULT_STATUS_OK =
      ResultStatus._(1, _omitEnumNames ? '' : 'RESULT_STATUS_OK');

  /// Did not start.
  static const ResultStatus RESULT_STATUS_DNS =
      ResultStatus._(2, _omitEnumNames ? '' : 'RESULT_STATUS_DNS');

  /// Did not finish.
  static const ResultStatus RESULT_STATUS_DNF =
      ResultStatus._(3, _omitEnumNames ? '' : 'RESULT_STATUS_DNF');

  /// Disqualified.
  static const ResultStatus RESULT_STATUS_DSQ =
      ResultStatus._(4, _omitEnumNames ? '' : 'RESULT_STATUS_DSQ');

  static const $core.List<ResultStatus> values = <ResultStatus>[
    RESULT_STATUS_UNSPECIFIED,
    RESULT_STATUS_OK,
    RESULT_STATUS_DNS,
    RESULT_STATUS_DNF,
    RESULT_STATUS_DSQ,
  ];

  static final $core.List<ResultStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static ResultStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ResultStatus._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
