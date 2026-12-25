import 'package:web/web.dart' as web;

/// The landing page is a separate document in front of the app.
const hasFrontPage = true;
void openFrontPage() => web.window.location.assign('/');
