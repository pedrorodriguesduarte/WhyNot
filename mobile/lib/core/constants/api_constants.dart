abstract final class ApiConstants {
  static const baseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3333');
}

String? resolveMedia(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  return '${ApiConstants.baseUrl}$url';
}
