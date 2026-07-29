import 'dart:html' as html;

String? getWebStorage(String key) => html.window.localStorage[key];

void setWebStorage(String key, String value) {
  html.window.localStorage[key] = value;
}
