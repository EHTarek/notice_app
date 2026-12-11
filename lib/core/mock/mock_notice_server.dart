import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../debug/debug_switches.dart';

part 'mock_notice_server.g.dart';

/// How slow the fake backend is.
///
/// Loads wait 5 s (the brief asks for the skeleton to be visible for 5 s).
/// Saves are much quicker because they're optimistic anyway: the UI has
/// already changed, the delay only decides how soon a rollback could happen.
class MockServerConfig {
  const MockServerConfig({
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 700),
    this.assetPath = 'assets/mock/notices.json',
  });

  final Duration loadDelay;
  final Duration saveDelay;
  final String assetPath;
}

/// Hooks the debug switches into the server without the server knowing
/// about Riverpod.
class MockServerControls {
  const MockServerControls({
    required this.takeFailNextLoad,
    required this.takeFailNextSave,
    required this.takeEmptyNextLoad,
  });

  /// Never fails, never empties. Handy for tests.
  MockServerControls.none()
    : takeFailNextLoad = _no,
      takeFailNextSave = _no,
      takeEmptyNextLoad = _no;

  static bool _no() => false;

  final bool Function() takeFailNextLoad;
  final bool Function() takeFailNextSave;
  final bool Function() takeEmptyNextLoad;
}

/// A tiny in-process "backend" that plugs into Dio as its transport.
///
/// It serves the four endpoints from the brief:
///
/// | Call                         | Returns                          |
/// |------------------------------|----------------------------------|
/// | `GET /notices`               | `{ server_time, notices: [...] }`|
/// | `GET /notices?filter=unread` | same shape, unread only          |
/// | `POST /notices/{id}/read`    | `{ id, is_read: true }`          |
/// | `POST /notices/read-all`     | `{ updated: <count> }`           |
///
/// plus `POST /notices/{id}/unread` for swipe + undo.
///
/// Read flags live in memory, so after a successful save the next `GET`
/// returns the new state, just like a real server. (The client also keeps
/// them in local storage so they survive a restart; this memory does not.)
class MockNoticeServer implements HttpClientAdapter {
  MockNoticeServer({
    this.config = const MockServerConfig(),
    MockServerControls? controls,
    AssetBundle? bundle,
    DateTime Function()? clock,
  }) : _controls = controls ?? MockServerControls.none(),
       _bundle = bundle ?? rootBundle,
       _clock = clock ?? DateTime.now;

  final MockServerConfig config;
  final MockServerControls _controls;
  final AssetBundle _bundle;
  final DateTime Function() _clock;

  /// The "database": raw notice rows, loaded once from the JSON asset.
  List<Map<String, dynamic>>? _rows;

  static final RegExp _singleNoticePath = RegExp(
    r'^/notices/([^/]+)/(read|unread)$',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      return _getNotices(options.uri.queryParameters['filter']);
    }
    if (method == 'POST' && path == '/notices/read-all') {
      return _markAllRead();
    }
    final match = _singleNoticePath.firstMatch(path);
    if (method == 'POST' && match != null) {
      return _setRead(match.group(1)!, isRead: match.group(2) == 'read');
    }
    return _json({'message': 'Not found'}, 404);
  }

  Future<ResponseBody> _getNotices(String? filter) async {
    await Future<void>.delayed(config.loadDelay);
    if (_controls.takeFailNextLoad()) {
      return _json({'message': 'Service unavailable'}, 503);
    }

    final rows = await _loadRows();
    final emptyRequested = _controls.takeEmptyNextLoad();

    final notices = <Map<String, dynamic>>[
      // ── Empty state ────────────────────────────────────────────────────
      // Comment out the next line to get an empty response (or flip
      // "Return no notices on the next load" in the in-app Debug tools).
      if (!emptyRequested) ...rows.where(_matches(filter)),
    ];

    return _json({
      'server_time': _clock().toUtc().toIso8601String(),
      'notices': notices,
    }, 200);
  }

  static bool Function(Map<String, dynamic>) _matches(String? filter) =>
      (row) => filter != 'unread' || row['is_read'] != true;

  Future<ResponseBody> _setRead(String id, {required bool isRead}) async {
    await Future<void>.delayed(config.saveDelay);
    if (_controls.takeFailNextSave()) {
      return _json({'message': 'Could not save'}, 503);
    }
    final rows = await _loadRows();
    final row = rows.where((n) => n['id'] == id).firstOrNull;
    if (row == null) return _json({'message': 'Notice not found'}, 404);
    row['is_read'] = isRead;
    return _json({'id': id, 'is_read': isRead}, 200);
  }

  Future<ResponseBody> _markAllRead() async {
    await Future<void>.delayed(config.saveDelay);
    if (_controls.takeFailNextSave()) {
      return _json({'message': 'Could not save'}, 503);
    }
    final rows = await _loadRows();
    var updated = 0;
    for (final row in rows) {
      if (row['is_read'] != true) {
        row['is_read'] = true;
        updated++;
      }
    }
    return _json({'updated': updated}, 200);
  }

  /// Loads the JSON once and shifts every `published_at` so the dataset's
  /// `server_time` lines up with *now*.
  ///
  /// Without this, "2 h ago" in the fixture would turn into "12 Dec" a week
  /// later and the demo would stop looking like the wireframe.
  Future<List<Map<String, dynamic>>> _loadRows() async {
    final cached = _rows;
    if (cached != null) return cached;

    final raw = jsonDecode(await _bundle.loadString(config.assetPath));
    final data = raw as Map<String, dynamic>;
    final anchor = DateTime.parse(data['server_time'] as String);
    final shift = _clock().difference(anchor);

    final rows = [
      for (final item in data['notices'] as List<dynamic>)
        {
          ...item as Map<String, dynamic>,
          'published_at': DateTime.parse(item['published_at'] as String)
              .add(shift)
              .toUtc()
              .toIso8601String(),
        },
    ];
    return _rows = rows;
  }

  ResponseBody _json(Object body, int status) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

@Riverpod(keepAlive: true)
MockServerConfig mockServerConfig(Ref ref) => const MockServerConfig();

@Riverpod(keepAlive: true)
MockNoticeServer mockNoticeServer(Ref ref) {
  final switches = ref.read(debugSwitchesProvider.notifier);
  return MockNoticeServer(
    config: ref.watch(mockServerConfigProvider),
    controls: MockServerControls(
      takeFailNextLoad: switches.takeFailNextLoad,
      takeFailNextSave: switches.takeFailNextSave,
      takeEmptyNextLoad: switches.takeEmptyNextLoad,
    ),
  );
}
