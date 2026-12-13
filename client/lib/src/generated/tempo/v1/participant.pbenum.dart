// This is a generated file - do not edit.
//
// Generated from tempo/v1/participant.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class Gender extends $pb.ProtobufEnum {
  static const Gender GENDER_UNSPECIFIED =
      Gender._(0, _omitEnumNames ? '' : 'GENDER_UNSPECIFIED');
  static const Gender GENDER_MALE =
      Gender._(1, _omitEnumNames ? '' : 'GENDER_MALE');
  static const Gender GENDER_FEMALE =
      Gender._(2, _omitEnumNames ? '' : 'GENDER_FEMALE');

  static const $core.List<Gender> values = <Gender>[
    GENDER_UNSPECIFIED,
    GENDER_MALE,
    GENDER_FEMALE,
  ];

  static final $core.List<Gender?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static Gender? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Gender._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
