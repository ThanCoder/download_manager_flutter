import 'package:download_manager/app/core/models/download_item.dart';
import 'package:download_manager/app/core/models/download_queue_manager.dart';
import 'package:download_manager/app/ui/home/download_list_item.dart';
import 'package:flutter/material.dart';

class DownloadMangaerPage extends StatefulWidget {
  const DownloadMangaerPage({super.key});

  @override
  State<DownloadMangaerPage> createState() => _DownloadMangaerPageState();
}

class _DownloadMangaerPageState extends State<DownloadMangaerPage> {
  // Manager ကိုခေါ်သုံးမယ်
  final manager = DownloadQueueManager();
  int _counter = 1; // ID အတုပေးဖို့ သုံးတာပါ

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Download Manager')),
      body: CustomScrollView(slivers: [_getList()]),
      // Floating Button နဲ့ Download အသစ်တွေ စမ်းထည့်မယ်
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Download အသစ်တစ်ခု Add လိုက်မယ်
          manager.addDownloadTask(
            "File $_counter",
            "https://example.com/file$_counter",
          );
          _counter++;
        },
        label: const Text("Add Download"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _getList() {
    return StreamBuilder(
      stream: manager.tasksStream,
      builder: (context, snapshot) {
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return SliverFillRemaining(
            child: Center(child: Text('No downloads yet. Click Add!')),
          );
        }
        return SliverList.builder(
          itemCount: list.length,
          itemBuilder: (context, index) => _getListItem(list[index]),
        );
      },
    );
  }

  Widget _getListItem(DownloadItem item) {
    return DownloadListItem(item: item, manager: manager);
  }
}
