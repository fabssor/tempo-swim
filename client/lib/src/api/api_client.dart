import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:http/http.dart' as http;
import 'package:protobuf/protobuf.dart';

import '../generated/tempo/v1/api.pb.dart';
import '../generated/tempo/v1/competition.pb.dart';
import '../generated/tempo/v1/heat.pb.dart';
import '../generated/tempo/v1/participant.pb.dart';
import '../generated/tempo/v1/result.pb.dart';

/// Error returned by the server (or a network failure).
class ApiException implements Exception {
  ApiException(this.message, {this.code = 'network', this.statusCode, this.address});

  /// The server's code (see ErrorResponse in api.proto), or one set by the
  /// client: "network" (no answer) or "unknown_endpoint" (outdated server).
  final String code;
  final String message;
  final int? statusCode;

  /// The server's host and port, for messages about reaching it.
  final String? address;

  @override
  String toString() => message;
}

/// REST client for the Tempo server (`/api/v1/...`).
///
/// Bodies use the proto3 JSON mapping of the messages in `protocol/`.
class ApiClient {
  ApiClient(this.baseUri, {required this.clientName, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final Uri baseUri;

  /// Sent as `X-Client-Name`; appears in the server's change log.
  final String clientName;

  final http.Client _http;

  static const _timeout = Duration(seconds: 5);

  /// Message of the server's 404 for routes it does not have (see
  /// ErrorResponse in api.proto). Means the server is older than this app.
  static const unknownEndpointMessage = 'unknown endpoint';

  Map<String, String> get headers => {
        'X-Client-Name': clientName,
        'Content-Type': 'application/json',
      };

  Uri uri(String path) => baseUri.resolve('/api/v1/$path');

  void close() => _http.close();

  // --- Server ---

  Future<ServerInfo> getInfo() => _send('GET', 'info', result: ServerInfo());

  /// Number of devices with an open live connection, this one included.
  Future<int> getConnectionCount() async =>
      (await _send('GET', 'connections', result: ConnectionCount())).count;

  // --- Competitions ---

  Future<List<Competition>> listCompetitions() async =>
      (await _send('GET', 'competitions', result: CompetitionList())).competitions;

  Future<CompetitionDetails> getCompetition(Int64 id) =>
      _send('GET', 'competitions/$id', result: CompetitionDetails());

  Future<Competition> createCompetition(CreateCompetitionRequest request) =>
      _send('POST', 'competitions', body: request, result: Competition());

  Future<Competition> updateCompetition(Int64 id, UpdateCompetitionRequest request) =>
      _send('PUT', 'competitions/$id', body: request, result: Competition());

  Future<void> deleteCompetition(Int64 id) => _send('DELETE', 'competitions/$id');

  Future<Competition> setAgeGroups(Int64 competitionId, List<AgeGroup> groups) => _send(
        'PUT',
        'competitions/$competitionId/age-groups',
        body: SetAgeGroupsRequest(ageGroups: groups),
        result: Competition(),
      );

  Future<Competition> setStarted(Int64 competitionId, {required bool started}) => _send(
        'PUT',
        'competitions/$competitionId/started',
        body: SetStartedRequest(started: started),
        result: Competition(),
      );

  // --- Disciplines ---

  Future<Discipline> createDiscipline(Int64 competitionId, CreateDisciplineRequest request) =>
      _send('POST', 'competitions/$competitionId/disciplines', body: request, result: Discipline());

  Future<Discipline> updateDiscipline(Int64 id, UpdateDisciplineRequest request) =>
      _send('PUT', 'disciplines/$id', body: request, result: Discipline());

  Future<void> deleteDiscipline(Int64 id) => _send('DELETE', 'disciplines/$id');

  Future<List<Discipline>> setDisciplineOrder(Int64 competitionId, List<Int64> disciplineIds) async =>
      (await _send(
        'PUT',
        'competitions/$competitionId/discipline-order',
        body: SetDisciplineOrderRequest(disciplineIds: disciplineIds),
        result: DisciplineList(),
      ))
          .disciplines;

  // --- Clubs ---

  Future<List<Club>> listClubs(Int64 competitionId) async =>
      (await _send('GET', 'competitions/$competitionId/clubs', result: ClubList())).clubs;

  Future<Club> createClub(Int64 competitionId, String name) => _send(
      'POST', 'competitions/$competitionId/clubs', body: CreateClubRequest(name: name), result: Club());

  Future<Club> updateClub(Int64 id, String name) =>
      _send('PUT', 'clubs/$id', body: UpdateClubRequest(name: name), result: Club());

  Future<void> deleteClub(Int64 id) => _send('DELETE', 'clubs/$id');

  // --- Participants and registration ---

  Future<List<Participant>> listParticipants(Int64 competitionId) async =>
      (await _send('GET', 'competitions/$competitionId/participants', result: ParticipantList()))
          .participants;

  Future<Participant> createParticipant(Int64 competitionId, CreateParticipantRequest request) =>
      _send('POST', 'competitions/$competitionId/participants', body: request, result: Participant());

  Future<Participant> updateParticipant(Int64 id, UpdateParticipantRequest request) =>
      _send('PUT', 'participants/$id', body: request, result: Participant());

  Future<void> deleteParticipant(Int64 id) => _send('DELETE', 'participants/$id');

  /// Replaces the participant's registrations.
  Future<Participant> setRegistrations(Int64 participantId, List<Int64> disciplineIds) => _send(
        'PUT',
        'participants/$participantId/disciplines',
        body: SetRegistrationsRequest(disciplineIds: disciplineIds),
        result: Participant(),
      );

  /// Copies participants (all if [participantIds] is empty) from another
  /// competition, without registrations.
  Future<ImportParticipantsResponse> importParticipants(Int64 competitionId,
          {required Int64 sourceCompetitionId, List<Int64> participantIds = const []}) =>
      _send(
        'POST',
        'competitions/$competitionId/participant-import',
        body: ImportParticipantsRequest(
            sourceCompetitionId: sourceCompetitionId, participantIds: participantIds),
        result: ImportParticipantsResponse(),
      );

  // --- Heats and lanes ---

  /// Heats of every discipline of the competition, in running order.
  Future<List<DisciplineHeats>> listHeats(Int64 competitionId) async =>
      (await _send('GET', 'competitions/$competitionId/heats', result: HeatsList())).disciplines;

  /// Replaces the discipline's heats with a random seeding.
  Future<DisciplineHeats> seedHeats(Int64 disciplineId) =>
      _send('POST', 'disciplines/$disciplineId/heats/seed', body: SeedHeatsRequest(), result: DisciplineHeats());

  /// Replaces the discipline's heats; an empty list clears them.
  Future<DisciplineHeats> setHeats(Int64 disciplineId, List<Heat> heats) => _send(
        'PUT',
        'disciplines/$disciplineId/heats',
        body: SetHeatsRequest(heats: heats),
        result: DisciplineHeats(),
      );

  // --- Results ---

  Future<List<Result>> listResults(Int64 competitionId) async =>
      (await _send('GET', 'competitions/$competitionId/results', result: ResultList())).results;

  Future<Result> setResult(Int64 disciplineId, Int64 participantId, SetResultRequest request) =>
      _send('PUT', 'disciplines/$disciplineId/results/$participantId', body: request, result: Result());

  Future<void> deleteResult(Int64 disciplineId, Int64 participantId) =>
      _send('DELETE', 'disciplines/$disciplineId/results/$participantId');

  // --- Transport ---

  /// Sends a request and decodes the response into [result] (if given).
  Future<T> _send<T extends GeneratedMessage?>(String method, String path,
      {GeneratedMessage? body, T? result}) async {
    final request = http.Request(method, uri(path))..headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body.toProto3Json());
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _http.send(request).timeout(_timeout));
    } catch (e) {
      throw ApiException('Server not reachable ($baseUri): $e', address: baseUri.authority);
    }

    // Something else answers at this address, e.g. another web server.
    ApiException foreign(Object problem) => ApiException(
        'Unexpected answer from $baseUri ($method $path, HTTP ${response.statusCode}): $problem',
        code: 'invalid_response',
        statusCode: response.statusCode,
        address: baseUri.authority);

    final String text;
    try {
      text = utf8.decode(response.bodyBytes);
    } on FormatException catch (e) {
      throw foreign(e);
    }
    if (response.statusCode >= 400) {
      final error = ErrorResponse();
      try {
        error.mergeFromProto3Json(jsonDecode(text), ignoreUnknownFields: true);
      } catch (e) {
        throw foreign(e);
      }
      if (response.statusCode == 404 && error.message == unknownEndpointMessage) {
        throw ApiException(
            'The server does not support this request ($method $path). It is probably older than this app: '
            'restart or update the server.',
            code: 'unknown_endpoint',
            statusCode: 404);
      }
      throw ApiException(error.message, code: error.code, statusCode: response.statusCode);
    }
    if (result != null && text.isNotEmpty) {
      try {
        result.mergeFromProto3Json(jsonDecode(text), ignoreUnknownFields: true);
      } catch (e) {
        throw foreign(e);
      }
    }
    return result as T;
  }
}
