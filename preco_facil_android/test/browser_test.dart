import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preco_facil_android/main.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Browser extends UrlLauncherPlatform {
  _Browser({required this.customTabs, this.tabDisappears = false});

  final bool customTabs;
  final bool tabDisappears;
  final requests = <(String, PreferredLaunchMode)>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> supportsMode(PreferredLaunchMode mode) async =>
      mode == PreferredLaunchMode.inAppBrowserView && customTabs;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    requests.add((url, options.mode));
    if (tabDisappears && options.mode == PreferredLaunchMode.inAppBrowserView) {
      throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    }
    return true;
  }
}

void main() {
  final original = UrlLauncherPlatform.instance;
  tearDown(() => UrlLauncherPlatform.instance = original);

  for (final (name, browser, expected) in [
    (
      'aba integrada',
      _Browser(customTabs: true),
      [PreferredLaunchMode.inAppBrowserView],
    ),
    (
      'navegador externo',
      _Browser(customTabs: false),
      [PreferredLaunchMode.externalApplication],
    ),
    (
      'aba indisponível',
      _Browser(customTabs: true, tabDisappears: true),
      [
        PreferredLaunchMode.inAppBrowserView,
        PreferredLaunchMode.externalApplication,
      ],
    ),
  ]) {
    test('abre o mesmo serviço em caso de $name', () async {
      UrlLauncherPlatform.instance = browser;
      expect(await openReader(readerUri), isTrue);
      expect(browser.requests, [
        for (final mode in expected) (readerUri.toString(), mode),
      ]);
    });
  }
}
