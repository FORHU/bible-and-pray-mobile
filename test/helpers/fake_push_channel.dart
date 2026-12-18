import 'dart:async';

import 'package:biblenprayer/features/notifications/push/push_channel.dart';

/// A phone where push works, controlled by tests.
class FakePushChannel implements PushChannel {
  FakePushChannel({
    this.available = true,
    this.currentToken = 'token-1',
    this.zone = 'Asia/Manila',
    this.granted = false,
    this.grantOnRequest = true,
    this.launch,
  });

  bool available;
  String? currentToken;
  String? zone;
  bool granted;
  bool grantOnRequest;
  Map<String, String>? launch;
  int permissionRequests = 0;
  int tokenDeletes = 0;

  final _refreshes = StreamController<String>.broadcast();
  final _taps = StreamController<Map<String, String>>.broadcast();

  void refreshToken(String token) {
    currentToken = token;
    _refreshes.add(token);
  }

  void tap(Map<String, String> data) => _taps.add(data);

  @override
  Future<bool> start() async => available;

  @override
  Future<String?> token() async => available ? currentToken : null;

  @override
  Stream<String> get tokenRefreshes => _refreshes.stream;

  @override
  Future<void> deleteToken() async {
    tokenDeletes++;
    currentToken = 'token-${tokenDeletes + 1}';
  }

  @override
  Future<PushPermission> permission() async => granted ? PushPermission.granted : PushPermission.denied;

  @override
  Future<PushPermission> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) granted = true;
    return permission();
  }

  @override
  Future<Map<String, String>?> takeLaunchNotification() async {
    final data = launch;
    launch = null;
    return data;
  }

  @override
  Stream<Map<String, String>> get taps => _taps.stream;

  @override
  Future<String?> timeZone() async => zone;

  int renames = 0;

  @override
  Future<void> renameChannels() async => renames++;
}
