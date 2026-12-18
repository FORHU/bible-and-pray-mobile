import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Dark status-bar icons: the app has one light look.
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  // Live by default. --dart-define=BIBLE_N_PRAYER_DEMO=true swaps in the hybrid demo, which keeps
  // accounts and the Bible on the real API and puts only Prayer on example data.
  services = kHybridDemo ? Services.demo() : Services.live();
  unawaited(services.session.restore());
  // Sets push up and catches a notification that opened the app. Never asks for permission here.
  unawaited(services.notifications.start());
  runApp(const BibleNPrayerApp());
}
