import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/app/noct_app.dart';
import 'package:noct/core/di/di.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  runApp(NoctApp(wires: defaultWires));
}
