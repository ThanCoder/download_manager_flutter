import 'dart:isolate';
import 'dart:async';

import 'package:download_manager/app/core/models/download_item.dart';
import 'package:download_manager/app/core/models/worker_params.dart';

class DownloadQueueManager {
  // Singleton
  static final DownloadQueueManager _instance =
      DownloadQueueManager._internal();
  factory DownloadQueueManager() => _instance;
  DownloadQueueManager._internal();

  // Settings
  final int maxConcurrentDownloads = 2; // တပြိုင်နက် ၂ ခုပဲ ပေးဆွဲမယ်

  // Data Stores
  final List<DownloadItem> _queue = []; // စောင့်နေတဲ့ list
  final Map<String, Isolate> _activeIsolates = {}; // လက်ရှိ run နေတဲ့ list

  // UI Updates တွေကို နားထောင်ဖို့ Stream
  final StreamController<List<DownloadItem>> _controller =
      StreamController.broadcast();
  Stream<List<DownloadItem>> get tasksStream => _controller.stream;

  // 1. Download အသစ်ထည့်ခြင်း
  void addDownloadTask(String id, String url) {
    final item = DownloadItem(id: id, url: url);
    _queue.add(item);
    _notifyUI();
    _checkQueue(); // လူသစ်ရောက်လာရင် run လို့ရမရ စစ်မယ်
  }

  // 2. Queue ကို စစ်ဆေးခြင်း (The Brain)
  void _checkQueue() {
    // လက်ရှိ run နေတာက limit ပြည့်နေလား?
    if (_activeIsolates.length >= maxConcurrentDownloads) {
      return; // ပြည့်နေရင် ဘာမှဆက်မလုပ်ဘူး
    }

    // Pending ဖြစ်နေတဲ့ကောင် ရှိလား ရှာမယ်
    try {
      var nextTask = _queue.firstWhere(
        (task) => task.status == DownloadStatus.pending,
      );
      _startDownload(nextTask); // တွေ့ရင် စ run မယ်
    } catch (e) {
      // Pending မရှိတော့ရင် ဘာမှမလုပ်ဘူး
    }
  }

  // 3. Isolate စ run ခြင်း
  Future<void> _startDownload(DownloadItem task) async {
    // Status ပြောင်း
    task.status = DownloadStatus.downloading;
    _notifyUI();

    ReceivePort receivePort = ReceivePort();

    // Isolate အသစ်မွေးမယ်
    Isolate iso = await Isolate.spawn(
      downloadWorker,
      WorkerParams(
        sendPort: receivePort.sendPort,
        id: task.id,
        startProgress: task.progress,
      ),
    );

    // Active List ထဲမှတ်ထားမယ်
    _activeIsolates[task.id] = iso;

    // Isolate ဆီက Data ပြန်လက်ခံမယ်
    receivePort.listen((message) {
      if (message is Map) {
        if (message.containsKey('progress')) {
          task.progress = message['progress'];
          _notifyUI();
        } else if (message['status'] == 'done') {
          _handleTaskCompletion(task.id, receivePort, iso);
        }
      }
    });

    // တစ်ခု run ပြီးသွားရင် နောက်တစ်ခု ထပ် run လို့ရမရ ထပ်စစ်မယ် (Recursion logic)
    _checkQueue();
  }

  // 4. ပြီးသွားရင် ရှင်းထုတ်ခြင်း
  void _handleTaskCompletion(String id, ReceivePort port, Isolate iso) {
    port.close();
    iso.kill();
    _activeIsolates.remove(id);

    // Queue ထဲက item ကို complete လို့ ပြောင်း
    var task = _queue.firstWhere((t) => t.id == id);
    task.status = DownloadStatus.completed;
    _notifyUI();

    // နေရာလွတ်သွားပြီဖြစ်လို့ နောက်တစ်ခု ထပ်ခေါ်
    _checkQueue();
  }

  void _notifyUI() {
    _controller.add(_queue); // UI ကို List တစ်ခုလုံး ပြန်ပို့
  }

  // 2. Pause Function
  void pauseDownload(String id) {
    // Run နေတဲ့ Isolate ကိုလှမ်းယူမယ်
    Isolate? iso = _activeIsolates[id];
    if (iso != null) {
      iso.kill(priority: Isolate.immediate); // ချက်ချင်းသတ်မယ်
      _activeIsolates.remove(id); // List ထဲကထုတ်
    }

    // Status ပြောင်း
    var task = _queue.firstWhere((t) => t.id == id);
    task.status = DownloadStatus.paused;
    _notifyUI();

    // တစ်ယောက်ထွက်သွားလို့ နေရာလွတ်ရင် နောက်တစ်ယောက်ဝင်မယ်
    _checkQueue();
  }

  // 3. Resume Function
  void resumeDownload(String id) {
    var task = _queue.firstWhere((t) => t.id == id);

    // ပြီးပြီးသားကို Resume မရအောင်ကာမယ်
    if (task.status == DownloadStatus.completed) return;

    // Status ကို Pending ပြောင်းပြီး Queue ပြန်စီခိုင်းလိုက်မယ်
    task.status = DownloadStatus.pending;
    _notifyUI();

    // နေရာလွတ်ရင် ဝင် run မယ် (မလွတ်ရင် Pending အနေနဲ့ပဲ စောင့်နေလိမ့်မယ်)
    _checkQueue();
  }
}
