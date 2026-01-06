import 'dart:isolate';

class WorkerParams {
  final SendPort sendPort;
  final String id;
  final int startProgress; // ဘယ်နေရာကနေ စမလဲ

  WorkerParams({
    required this.sendPort, 
    required this.id, 
    required this.startProgress
  });
}

void downloadWorker(WorkerParams params) async {
  // ၁ ကနေ စမပတ်တော့ဘူး၊ startProgress ကနေ စမယ်
  for (int i = params.startProgress; i <= 100; i++) {
    
    // Check if stopped (Simulation)
    await Future.delayed(const Duration(milliseconds: 100)); 
    
    params.sendPort.send({'id': params.id, 'progress': i});
  }
  params.sendPort.send({'id': params.id, 'status': 'done'});
}
