String? readTabSessionValue(String key) => null;

void writeTabSessionValue(String key, String value) {}

void removeTabSessionValue(String key) {}

void listenToStorageEvents(void Function(String? key) onStorage) {}

Future<T> withReportMutationLock<T>(Future<T> Function() action) => action();
