import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../config.dart';

class ApiService {
  static String get baseUrl => '$apiBaseUrl$apiPrefix';

  static String? _token;
  static String _lang = 'en';

  static void setToken(String? token) {
    _token = token;
  }

  static void setLang(String lang) {
    _lang = (lang == 'es') ? 'es' : 'en';
  }

  static String get lang => _lang;

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Accept-Language': _lang,
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  /// POST /api/auth/register
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? role,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        if (role != null) 'role': role,
      }),
    );
    return _parseJson(r);
  }

  /// POST /api/auth/login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _parseJson(r);
  }

  /// GET /api/auth/me
  static Future<Map<String, dynamic>> me() async {
    final r = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: _headers,
    );
    return _parseJson(r);
  }

  /// POST /api/scans (multipart: thermal, rgb)
  static Future<Map<String, dynamic>> uploadScan({
    required List<int> rgbBytes,
    List<int>? thermalBytes,
    String? source,
    String? scanType,
  }) async {
    final uri = Uri.parse('$baseUrl/scans');
    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $_token';
    request.headers['Accept'] = 'application/json';
    request.headers['Accept-Language'] = _lang;
    request.fields['lang'] = _lang;

    final imageJpeg = MediaType('image', 'jpeg');
    request.files.add(http.MultipartFile.fromBytes(
      'rgb',
      rgbBytes,
      filename: 'rgb.jpg',
      contentType: imageJpeg,
    ));
    if (thermalBytes != null && thermalBytes.isNotEmpty) {
      request.files.add(http.MultipartFile.fromBytes(
        'thermal',
        thermalBytes,
        filename: 'thermal.jpg',
        contentType: imageJpeg,
      ));
    } else {
      request.files.add(http.MultipartFile.fromBytes(
        'thermal',
        rgbBytes,
        filename: 'thermal.jpg',
        contentType: imageJpeg,
      ));
    }
    if (source != null) request.fields['source'] = source;
    if (scanType != null) request.fields['scanType'] = scanType;

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _parseJson(response);
  }

  /// GET /api/scans
  static Future<Map<String, dynamic>> getScans() async {
    final r = await http.get(
      Uri.parse('$baseUrl/scans'),
      headers: _headers,
    );
    return _parseJson(r);
  }

  /// GET /api/scans/:id
  static Future<Map<String, dynamic>> getScan(String id) async {
    final r = await http.get(
      Uri.parse('$baseUrl/scans/$id'),
      headers: _headers,
    );
    return _parseJson(r);
  }

  /// PATCH /api/scans/:id/review
  static Future<Map<String, dynamic>> reviewScan(
    String id, {
    required String verdict,
    String? notes,
  }) async {
    final r = await http.patch(
      Uri.parse('$baseUrl/scans/$id/review'),
      headers: _headers,
      body: jsonEncode({
        'verdict': verdict,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );
    return _parseJson(r);
  }

  // ---------- Administración ----------

  static Future<Map<String, dynamic>> adminOverview() async {
    final r = await http.get(Uri.parse('$baseUrl/admin/overview'), headers: _headers);
    return _parseJson(r);
  }

  static Future<Map<String, dynamic>> adminSamples() async {
    final r = await http.get(Uri.parse('$baseUrl/admin/samples'), headers: _headers);
    return _parseJson(r);
  }

  /// POST /api/admin/samples (multipart: images[], video, label, bodyRegion, notes, everySeconds)
  static Future<Map<String, dynamic>> adminUploadSamples({
    required List<({List<int> bytes, String name})> images,
    ({List<int> bytes, String name})? video,
    required String label,
    required String bodyRegion,
    String? notes,
    int everySeconds = 2,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/samples'));
    request.headers['Authorization'] = 'Bearer $_token';
    request.headers['Accept'] = 'application/json';
    request.fields['label'] = label;
    request.fields['bodyRegion'] = bodyRegion;
    request.fields['everySeconds'] = '$everySeconds';
    if (notes != null && notes.isNotEmpty) request.fields['notes'] = notes;
    for (final img in images) {
      request.files.add(http.MultipartFile.fromBytes(
        'images',
        img.bytes,
        filename: img.name,
        contentType: MediaType('image', 'jpeg'),
      ));
    }
    if (video != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'video',
        video.bytes,
        filename: video.name,
        contentType: MediaType('video', 'mp4'),
      ));
    }
    final response = await http.Response.fromStream(await request.send());
    return _parseJson(response);
  }

  static Future<Map<String, dynamic>> adminDeleteSample(String id) async {
    final r = await http.delete(Uri.parse('$baseUrl/admin/samples/$id'), headers: _headers);
    return _parseJson(r);
  }

  static Future<String?> adminExportCsv() async {
    final r = await http.get(Uri.parse('$baseUrl/admin/samples/export'), headers: _headers);
    return r.statusCode == 200 ? utf8.decode(r.bodyBytes) : null;
  }

  static Future<Map<String, dynamic>> adminReviewedScans() async {
    final r = await http.get(Uri.parse('$baseUrl/admin/reviewed-scans'), headers: _headers);
    return _parseJson(r);
  }

  static Future<Map<String, dynamic>> adminScanToTraining(
    String scanId, {
    required String label,
    required String bodyRegion,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/admin/scans/$scanId/training'),
      headers: _headers,
      body: jsonEncode({'label': label, 'bodyRegion': bodyRegion}),
    );
    return _parseJson(r);
  }

  static Future<Map<String, dynamic>> adminSetLesionModel(String model) async {
    final r = await http.put(
      Uri.parse('$baseUrl/admin/lesion-model'),
      headers: _headers,
      body: jsonEncode({'model': model}),
    );
    return _parseJson(r);
  }

  static Future<Map<String, dynamic>> adminList() async {
    final r = await http.get(Uri.parse('$baseUrl/admin/admins'), headers: _headers);
    return _parseJson(r);
  }

  static Future<Map<String, dynamic>> adminAdd(String email) async {
    final r = await http.post(
      Uri.parse('$baseUrl/admin/admins'),
      headers: _headers,
      body: jsonEncode({'email': email}),
    );
    return _parseJson(r);
  }

  static Future<Map<String, dynamic>> adminRemove(String id) async {
    final r = await http.delete(Uri.parse('$baseUrl/admin/admins/$id'), headers: _headers);
    return _parseJson(r);
  }

  static Map<String, dynamic> _parseJson(http.Response r) {
    final body = r.body;
    if (body.isEmpty) return {'_status': r.statusCode};
    try {
      final map = jsonDecode(body) as Map<String, dynamic>;
      map['_status'] = r.statusCode;
      return map;
    } catch (_) {
      return {'_status': r.statusCode, 'message': body};
    }
  }
}
