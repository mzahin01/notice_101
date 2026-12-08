import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/debug/fault_switch.dart';
import 'read_state_store.dart';

/// How long the mock takes to answer a GET. Long on purpose, so the skeleton
/// can be checked by eye (the brief asks for 5 seconds).
const kMockGetDelay = Duration(seconds: 5);

/// How long the mock takes to answer a POST (the brief's "about half a second").
const kMockPostDelay = Duration(milliseconds: 500);

/// A fake notice backend that plugs into Dio as its [HttpClientAdapter].
///
/// Requests go through Dio's normal pipeline (interceptors, status checks,
/// JSON decoding), so the app code is the same as with a real server.
///
/// | Call                          | Returns                                |
/// |-------------------------------|----------------------------------------|
/// | GET  /notices[?filter=unread] | 200 `{server_time, notices}`           |
/// | POST /notices/{id}/read       | 200 `{id, is_read: true}`              |
/// | POST /notices/{id}/unread     | 200 `{id, is_read: false}` (extension) |
/// | POST /notices/read-all        | 200 `{updated}`                        |
///
/// Read flags live in memory. After a successful save they are also written
/// to [ReadStateStore]; at start-up the saved flags are laid over the JSON.
class MockNoticeApi implements HttpClientAdapter {
  MockNoticeApi({
    required this._loadSeed,
    required this._store,
    required this._faults,
    this.getDelay = kMockGetDelay,
    this.postDelay = kMockPostDelay,
  });

  final Future<String> Function() _loadSeed;
  final ReadStateStore _store;
  final FaultSwitch _faults;
  final Duration getDelay;
  final Duration postDelay;

  List<Map<String, dynamic>> _seed = const [];
  final Map<String, bool> _flags = {};
  Future<void>? _ready;

  static final _flagPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await _ensureLoaded();
    final method = options.method.toUpperCase();
    final path = options.uri.path;

    if (method == 'GET' && path == '/notices') {
      return _getNotices(options.uri.queryParameters['filter']);
    }
    if (method == 'POST' && path == '/notices/read-all') {
      return _readAll();
    }
    final flag = _flagPath.firstMatch(path);
    if (method == 'POST' && flag != null) {
      return _setFlag(flag[1]!, isRead: flag[2] == 'read');
    }
    return _json(404, {'error': 'not_found'});
  }

  /// Every notice with its current read flag, as the API would send it.
  List<Map<String, dynamic>> currentNotices() => [
    for (final notice in _seed) {...notice, 'is_read': _flags[notice['id']]},
  ];

  Future<ResponseBody> _getNotices(String? filter) async {
    final fail = _faults.takeLoadFault();
    await Future<void>.delayed(getDelay);
    if (fail) return _json(500, {'error': 'debug_failure'});

    var notices = <Map<String, dynamic>>[];
    // EMPTY STATE: comment out the next line to make the API return no notices.
    notices = currentNotices();

    if (filter == 'unread') {
      notices = notices.where((n) => n['is_read'] == false).toList();
    }
    return _json(200, {
      'server_time': DateTime.now().toUtc().toIso8601String(),
      'notices': notices,
    });
  }

  Future<ResponseBody> _setFlag(String id, {required bool isRead}) async {
    final fail = _faults.takeSaveFault();
    await Future<void>.delayed(postDelay);
    if (fail) return _json(500, {'error': 'debug_failure'});
    if (!_flags.containsKey(id)) return _json(404, {'error': 'not_found'});

    _flags[id] = isRead;
    await _store.save(_flags);
    return _json(200, {'id': id, 'is_read': isRead});
  }

  Future<ResponseBody> _readAll() async {
    final fail = _faults.takeSaveFault();
    await Future<void>.delayed(postDelay);
    if (fail) return _json(500, {'error': 'debug_failure'});

    final unread = _flags.entries.where((e) => !e.value).map((e) => e.key);
    final updated = unread.length;
    _flags.updateAll((_, _) => true);
    await _store.save(_flags);
    return _json(200, {'updated': updated});
  }

  Future<void> _ensureLoaded() => _ready ??= _load().catchError((Object e) {
    _ready = null; // let the next request try again
    throw e;
  });

  Future<void> _load() async {
    final decoded = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    _seed = (decoded['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .toList(growable: false);
    for (final notice in _seed) {
      _flags[notice['id'] as String] = notice['is_read'] as bool? ?? false;
    }
    for (final saved in _store.load().entries) {
      if (_flags.containsKey(saved.key)) _flags[saved.key] = saved.value;
    }
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
