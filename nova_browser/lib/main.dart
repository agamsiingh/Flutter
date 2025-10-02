import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/tab_provider.dart';
import 'screens/tab_view_screen.dart';

void main() {
  runApp(const SimpleBrowserApp());
}

class SimpleBrowserApp extends StatelessWidget {
  const SimpleBrowserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TabProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Chrome Clone',
        theme: ThemeData.dark(useMaterial3: true),
        home: const TabViewScreen(),
      ),
    );
  }
}
