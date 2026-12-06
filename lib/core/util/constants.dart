import 'package:url_launcher/url_launcher.dart';

// URL Launcher
Future<void> openURL(String url) =>
    launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');
