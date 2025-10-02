import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tab_provider.dart';
import '../screens/browser_screen.dart';

class TabViewScreen extends StatelessWidget {
  const TabViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabProvider = Provider.of<TabProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New Tab',
            onPressed: () {
              tabProvider.addTab();
              tabProvider.setCurrentTab(tabProvider.tabs.length - 1);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const BrowserScreen()),
              );
            },
          ),
        ],
      ),
      body: tabProvider.tabs.isEmpty
          ? const Center(
              child: Text(
                'No open tabs',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3 / 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: tabProvider.tabs.length,
              itemBuilder: (context, index) {
                final tab = tabProvider.tabs[index];
                return GestureDetector(
                  onTap: () {
                    tabProvider.setCurrentTab(index);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const BrowserScreen()),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade900,
                      border: Border.all(color: Colors.white12),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tab.title.isNotEmpty ? tab.title : 'New Tab',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tab.url,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                        const Spacer(),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: 'Close Tab',
                            onPressed: () {
                              final isCurrent = index == tabProvider.currentTabIndex;
                              tabProvider.removeTab(index);

                              // If all tabs closed, do nothing (show message)
                              if (tabProvider.tabs.isEmpty) {
                                return;
                              }

                              // If current tab was closed, switch to another
                              if (isCurrent) {
                                tabProvider.setCurrentTab(
                                  index > 0 ? index - 1 : 0,
                                );
                              }

                              // Refresh the screen
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const TabViewScreen(),
                                ),
                              );
                            },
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
