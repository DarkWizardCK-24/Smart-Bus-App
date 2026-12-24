/// Debounces repeated camera reads of the same code.
class ScanDebouncer {
  ScanDebouncer({this.window = const Duration(seconds: 3)});
  final Duration window;
  String? _last;
  DateTime? _at;

  bool accept(String code, [DateTime? now]) {
    final t = now ?? DateTime.now();
    if (code == _last && _at != null && t.difference(_at!) < window) return false;
    _last = code;
    _at = t;
    return true;
  }

  void reset() {
    _last = null;
    _at = null;
  }
}
