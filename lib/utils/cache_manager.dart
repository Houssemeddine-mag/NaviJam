class CacheEntry<T> {
  final T data;
  final DateTime timestamp;

  CacheEntry(this.data, this.timestamp);

  bool isExpired(Duration duration) {
    return DateTime.now().difference(timestamp) > duration;
  }
}

class SimpleCache<K, V> {
  final Map<K, CacheEntry<V>> _cache = {};
  final Duration _duration;

  SimpleCache(this._duration);

  void put(K key, V value) {
    _cache[key] = CacheEntry(value, DateTime.now());
  }

  V? get(K key) {
    final entry = _cache[key];
    if (entry == null) return null;

    if (entry.isExpired(_duration)) {
      _cache.remove(key);
      return null;
    }

    return entry.data;
  }

  void remove(K key) {
    _cache.remove(key);
  }

  void clear() {
    _cache.clear();
  }

  bool containsKey(K key) {
    final entry = _cache[key];
    if (entry == null) return false;

    if (entry.isExpired(_duration)) {
      _cache.remove(key);
      return false;
    }

    return true;
  }

  int get length => _cache.length;

  void cleanExpired() {
    final keysToRemove = <K>[];

    _cache.forEach((key, entry) {
      if (entry.isExpired(_duration)) {
        keysToRemove.add(key);
      }
    });

    for (final key in keysToRemove) {
      _cache.remove(key);
    }
  }
}
