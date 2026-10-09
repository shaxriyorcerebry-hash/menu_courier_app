import 'package:flutter/material.dart';
import 'package:menu_courier_app/app/app.dart';
import 'package:menu_courier_app/core/di/injection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const CourierApp());
}
