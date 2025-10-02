import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BrowserControls extends StatelessWidget {
  final WebViewController Function() controller;

  const BrowserControls({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: 56,
      color: Colors.black87,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (await controller().canGoBack()) {
                controller().goBack();
              }
            },
          ),
