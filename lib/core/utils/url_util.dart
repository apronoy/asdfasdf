import '../../data/api/endPoints.dart';

class UrlUtil {
  static String sanitizeUrl(String url) {
    if (url.isEmpty || !url.startsWith("http")) return url;
    try {
      final uri = Uri.parse(url);
      // Check if host is an IP or localhost
      if (uri.host == "127.0.0.1" ||
          uri.host == "localhost" ||
          RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$').hasMatch(uri.host)) {
        final baseUri = Uri.parse(ApiEndpoints.baseUrl);
        // Replace the host while keeping other parts (including port, if indeed they are different)
        // However, if the user is on a proxy, the port might ALSO need to be replaced if they use a standard port.
        // But for now, just replacing the host is the most common fix.
        return url.replaceFirst(uri.host, baseUri.host);
      }
    } catch (_) {}
    return url;
  }
}
