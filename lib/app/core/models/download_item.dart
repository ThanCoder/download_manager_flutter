enum DownloadStatus { pending, downloading, completed, failed, paused, resume }

class DownloadItem {
  String id;
  String url;
  int progress;
  DownloadStatus status;
  DownloadItem({
    required this.id,
    required this.url,
    this.progress = 0,
    this.status = DownloadStatus.pending,
  });
}
