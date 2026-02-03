import 'package:any_feast/config/theme.dart';
import 'package:any_feast/pages/home_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const RecipeKitApp());
}

class RecipeKitApp extends StatelessWidget {
  const RecipeKitApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AnyFeast',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}
