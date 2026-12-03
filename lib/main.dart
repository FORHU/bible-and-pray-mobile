import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Dark status-bar icons: the app has one light look.
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  services = Services.live();
  unawaited(services.session.restore());
  runApp(const BibleNPrayerApp());
}
