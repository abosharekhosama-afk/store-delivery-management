class UploadedImageRepository {
  UploadedImageRepository._();

  static final UploadedImageRepository instance = UploadedImageRepository._();

  final Map<String, String> _cache = {};

  Future<String?> getUrl(String hash) async {
    return _cache[hash];
  }

  Future<void> save(String hash, String url) async {
    _cache[hash] = url;
  }

  Future<bool> contains(String hash) async {
    return _cache.containsKey(hash);
  }

  Future<void> remove(String hash) async {
    _cache.remove(hash);
  }

  Future<void> clear() async {
    _cache.clear();
  }
}
