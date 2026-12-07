import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

/// The browser keeps the Django session cookie, but only when credentials are sent.
http.Client createClient() => BrowserClient()..withCredentials = true;
