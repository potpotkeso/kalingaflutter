import 'dart:js_interop';

import 'package:web/web.dart' as web;

String? readTabSessionValue(String key) =>
    web.window.sessionStorage.getItem(key);

Future<T> withReportMutationLock<T>(Future<T> Function() action) async {
  T? result;
  final callback = (() => action().then<JSAny?>((value) {
        result = value;
        return null;
      }).toJS).toJS;
  await web.window.navigator.locks
      .request(
        'kalinga-report-mutations',
        web.LockOptions(mode: 'exclusive'),
        callback,
      )
      .toDart;
  return result as T;
}

void writeTabSessionValue(String key, String value) {
  web.window.sessionStorage.setItem(key, value);
}

void removeTabSessionValue(String key) {
  web.window.sessionStorage.removeItem(key);
}

void listenToStorageEvents(void Function(String? key) onStorage) {
  web.window.addEventListener(
    'storage',
    ((web.Event event) => onStorage((event as web.StorageEvent).key)).toJS,
  );
}
