class FallDetectorEngine {
  DateTime? _freeFallTimestamp;

  bool processAcceleration(double magnitude) {
    final now = DateTime.now();

    if (magnitude < 3.5) {
      _freeFallTimestamp = now;
      return false;
    }

    if (_freeFallTimestamp != null) {
      final elapsedMs = now.difference(_freeFallTimestamp!).inMilliseconds;
      if (elapsedMs <= 1500 && magnitude > 22.0) {
        _freeFallTimestamp = null;
        return true;
      }
      if (elapsedMs > 1500) {
        _freeFallTimestamp = null;
      }
    }

    return false;
  }

  void reset() {
    _freeFallTimestamp = null;
  }
}