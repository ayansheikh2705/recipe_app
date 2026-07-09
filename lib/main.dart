import 'package:flutter/material.dart';
import 'package:recipe_app/app.dart';
import 'package:recipe_app/core/utils/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const RecipeApp());
}
