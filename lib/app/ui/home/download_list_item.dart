// List Item တစ်ခုချင်းစီအတွက် Widget ခွဲရေးထားပါတယ် (Clean Code)
import 'package:download_manager/app/core/models/download_item.dart';
import 'package:download_manager/app/core/models/download_queue_manager.dart';
import 'package:flutter/material.dart';

class DownloadListItem extends StatelessWidget {
  final DownloadItem item;
  // Manager ကို access လုပ်ဖို့လိုလာပြီ
  final DownloadQueueManager manager;
  const DownloadListItem({
    super.key,
    required this.item,
    required this.manager,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Title and Status Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                _buildStatusBadge(item.status),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Progress Bar
            LinearProgressIndicator(
              value: item.progress / 100, // 0.0 to 1.0
              backgroundColor: Colors.grey[200],
              color: _getProgressColor(item.status),
              minHeight: 8,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 8),

            // Row 3: Percentage Text
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "${item.progress}%",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Action Button Logic
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    // ပြီးသွားရင် ဘာမှမပြတော့ဘူး (ဒါမှမဟုတ် Delete button ပြနိုင်သည်)
    if (item.status == DownloadStatus.completed) {
      return const Icon(Icons.check_circle, color: Colors.green);
    }

    // Pending or Downloading ဆိုရင် Pause ပေးမယ်
    if (item.status == DownloadStatus.downloading ||
        item.status == DownloadStatus.pending) {
      return IconButton(
        icon: const Icon(
          Icons.pause_circle_filled,
          color: Colors.orange,
          size: 30,
        ),
        onPressed: () => manager.pauseDownload(item.id),
      );
    }

    // Paused ဖြစ်နေရင် Resume ပေးမယ်
    if (item.status == DownloadStatus.paused) {
      return IconButton(
        icon: const Icon(Icons.play_circle_fill, color: Colors.blue, size: 30),
        onPressed: () => manager.resumeDownload(item.id),
      );
    }

    return const SizedBox();
  }

  // Status ပေါ်မူတည်ပြီး အရောင်ခွဲပြတာ
  Color _getProgressColor(DownloadStatus status) {
    switch (status) {
      case DownloadStatus.completed:
        return Colors.green;
      case DownloadStatus.failed:
        return Colors.red;
      case DownloadStatus.pending:
        return Colors.orange; // Pending ဆို လိမ္မော်ရောင်
      default:
        return Colors.blue;
    }
  }

  // Status စာသားလေးတွေ ပြဖို့ Badge Widget
  Widget _buildStatusBadge(DownloadStatus status) {
    IconData icon;
    Color color;
    String text;

    switch (status) {
      case DownloadStatus.pending:
        icon = Icons.hourglass_empty;
        color = Colors.orange;
        text = "Waiting";
        break;
      case DownloadStatus.paused:
        icon = Icons.hourglass_empty;
        color = Colors.orange;
        text = "Resume";
        break;
      case DownloadStatus.downloading:
        icon = Icons.downloading;
        color = Colors.blue;
        text = "Downloading";
        break;
      case DownloadStatus.completed:
        icon = Icons.check_circle;
        color = Colors.green;
        text = "Done";
        break;
      default:
        icon = Icons.error;
        color = Colors.red;
        text = "Error";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
