import 'package:flutter/services.dart';

import 'store_service.dart';

/// Tells the school's MDM that the paper has reached the server, so it ends the
/// exam lock. Without the MDM nothing happens.
Future<void> reportExamFinished(StorageService storage) async {
  try {
    await const MethodChannel('exam_lock').invokeMethod('examFinished');
    storage.removeByKey('mdm_finish_due');
  } catch (_) {
    // Tried again at the next start
    storage.save('mdm_finish_due', true);
  }
}
