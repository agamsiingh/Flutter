import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tab_model.dart';
import '../providers/tab_provider.dart';
import 'browser_screen.dart';

class TabViewScreen extends StatelessWidget {
  const TabViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabProvider = Provider.of<TabProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Tabs (${tabProvider.tabs.length})"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              tabProvider.addTab(TabModel(url: "https://www.google.com"));
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BrowserScreen()),
              );
            },
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.6,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: tabProvider.tabs.length,
        itemBuilder: (context, index) {
          final tab = tabProvider.tabs[index];

          return GestureDetector(
            onTap: () {
              tabProvider.switchTab(index);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BrowserScreen()),
              );
            },
            child: Card(
              color: Colors.grey[900],
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        tab.title,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => tabProvider.closeTab(index),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
