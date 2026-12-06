import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import 'models.dart';

class ApiException implements Exception {
  final int status;
  final String message;

  ApiException(this.status, this.message);

  @override
  String toString() => message;
}

/// Thrown when the server cannot be reached at all (no network, server down).
class OfflineException implements Exception {}

class PhotoUpload {
  final String path;
  final String bodyArea;

  PhotoUpload(this.path, this.bodyArea);

  Map<String, dynamic> toJson() => {'path': path, 'body_area': bodyArea};

  factory PhotoUpload.fromJson(Map<String, dynamic> j) => PhotoUpload(j['path'], j['body_area']);
}

class Api {
  Api._();
  static final instance = Api._();

  final _client = http.Client();
  static const _timeout = Duration(seconds: 30);

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${AppConfig.apiUrl}$path').replace(queryParameters: query);

  Map<String, String> _headers({bool json = false}) {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    return {
      if (token != null) 'Authorization': 'Bearer $token',
      if (json) 'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response r;
    try {
      r = await request().timeout(_timeout);
    } on SocketException {
      throw OfflineException();
    } on http.ClientException {
      throw OfflineException();
    } on TimeoutException {
      throw OfflineException();
    }
    return _decode(r.statusCode, r.bodyBytes);
  }

  dynamic _decode(int status, List<int> bytes) {
    final body = bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes));
    if (status >= 200 && status < 300) return body;
    var message = 'Error $status';
    if (body is Map && body['detail'] != null) {
      final d = body['detail'];
      message = d is String ? d : (d is List && d.isNotEmpty ? (d.first['msg'] ?? message).toString() : message);
    }
    throw ApiException(status, message);
  }

  Future<dynamic> get(String path, [Map<String, String>? query]) =>
      _send(() => _client.get(_uri(path, query), headers: _headers()));

  Future<dynamic> post(String path, [Object? body]) =>
      _send(() => _client.post(_uri(path), headers: _headers(json: true), body: jsonEncode(body ?? {})));

  Future<dynamic> patch(String path, Object body) =>
      _send(() => _client.patch(_uri(path), headers: _headers(json: true), body: jsonEncode(body)));

  Future<dynamic> delete(String path) => _send(() => _client.delete(_uri(path), headers: _headers()));

  Future<dynamic> _multipart(String path, Map<String, String> fields, List<http.MultipartFile> files) async {
    final req = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll(_headers())
      ..fields.addAll(fields)
      ..files.addAll(files);
    try {
      final streamed = await req.send().timeout(const Duration(seconds: 120));
      final bytes = await streamed.stream.toBytes();
      return _decode(streamed.statusCode, bytes);
    } on SocketException {
      throw OfflineException();
    } on http.ClientException {
      throw OfflineException();
    } on TimeoutException {
      throw OfflineException();
    }
  }

  static MediaType _imageType(String path) {
    final p = path.toLowerCase();
    if (p.endsWith('.png')) return MediaType('image', 'png');
    if (p.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }

  // Profile and reference data

  Future<Profile> me() async => Profile.fromJson(await get('/me'));

  Future<Profile> updateMe(Map<String, dynamic> fields) async => Profile.fromJson(await patch('/me', fields));

  Future<List<Symptom>> symptoms() async =>
      ((await get('/symptoms')) as List).map((e) => Symptom.fromJson(e)).toList();

  Future<List<Disease>> diseases() async =>
      ((await get('/diseases')) as List).map((e) => Disease.fromJson(e)).toList();

  // Animals

  Future<List<Animal>> animals() async => ((await get('/animals')) as List).map((e) => Animal.fromJson(e)).toList();

  Future<Animal> createAnimal(Map<String, dynamic> body) async => Animal.fromJson(await post('/animals', body));

  Future<Animal> updateAnimal(String id, Map<String, dynamic> body) async =>
      Animal.fromJson(await patch('/animals/$id', body));

  Future<void> deleteAnimal(String id) => delete('/animals/$id');

  Future<Animal> uploadAnimalPhoto(String id, String filePath) async => Animal.fromJson(await _multipart(
        '/animals/$id/photo',
        {},
        [await http.MultipartFile.fromPath('photo', filePath, contentType: _imageType(filePath))],
      ));

  Future<HealthRecord> healthRecord(String animalId) async =>
      HealthRecord.fromJson(await get('/animals/$animalId/records'));

  Future<void> addVaccination(String animalId, Map<String, dynamic> body) =>
      post('/animals/$animalId/vaccinations', body);

  // Cases

  Future<CaseDetail> submitCase({
    required String animalId,
    required List<String> symptoms,
    required List<PhotoUpload> photos,
    String? duration,
    String? notes,
    String? voicePath,
    double? lat,
    double? lon,
  }) async {
    final fields = <String, String>{
      'animal_id': animalId,
      if (symptoms.isNotEmpty) 'symptoms': symptoms.join(','),
      if (photos.isNotEmpty) 'photo_areas': photos.map((p) => p.bodyArea).join(','),
      'duration': ?duration,
      if ((notes ?? '').trim().isNotEmpty) 'notes': notes!.trim(),
      if (lat != null && lon != null) 'lat': lat.toString(),
      if (lat != null && lon != null) 'lon': lon.toString(),
    };
    final files = <http.MultipartFile>[
      for (final p in photos) await http.MultipartFile.fromPath('photos', p.path, contentType: _imageType(p.path)),
      if (voicePath != null)
        await http.MultipartFile.fromPath('voice', voicePath, contentType: MediaType('audio', 'mp4')),
    ];
    return CaseDetail.fromJson(await _multipart('/cases', fields, files));
  }

  Future<List<CaseSummary>> cases() async =>
      ((await get('/cases')) as List).map((e) => CaseSummary.fromJson(e)).toList();

  Future<CaseDetail> caseDetail(String id) async => CaseDetail.fromJson(await get('/cases/$id'));

  Future<CaseDetail> requestReview(String id) async => CaseDetail.fromJson(await post('/cases/$id/request-review'));

  // Alerts

  Future<List<Alert>> alerts() async => ((await get('/alerts')) as List).map((e) => Alert.fromJson(e)).toList();
}
