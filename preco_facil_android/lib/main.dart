import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

final readerUri = Uri.https('leitor-precos.apps.grok.bot', '/');

Future<bool> openReader(Uri uri) async {
  // Use the phone's browser session: the site handles sign-in, camera
  // permissions, image selection and cart storage just as it does on the web.
  try {
    if (await supportsLaunchMode(LaunchMode.inAppBrowserView) &&
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
      return true;
    }
  } on PlatformException {
    // A browser advertising Custom Tabs may no longer be available.
  }
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

void main() => runApp(const PrecoFacilApp());

class PrecoFacilApp extends StatelessWidget {
  const PrecoFacilApp({super.key, this.open = openReader});

  final Future<bool> Function(Uri) open;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Preço Fácil',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff047857)),
    home: _ReaderLauncher(open: open),
  );
}

class _ReaderLauncher extends StatefulWidget {
  const _ReaderLauncher({required this.open});
  final Future<bool> Function(Uri) open;

  @override
  State<_ReaderLauncher> createState() => _ReaderLauncherState();
}

class _ReaderLauncherState extends State<_ReaderLauncher> {
  bool opening = false;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    if (!mounted || opening) return;
    setState(() {
      opening = true;
      failed = false;
    });
    bool opened;
    try {
      opened = await widget.open(readerUri);
    } on PlatformException {
      opened = false;
    }
    if (!mounted) return;
    setState(() {
      opening = false;
      failed = !opened;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.qr_code_scanner, size: 48),
              const SizedBox(height: 12),
              Text(
                'Preço Fácil',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                failed
                    ? 'Não foi possível abrir o leitor. Verifique se há um navegador instalado.'
                    : 'Leitor de códigos de barras e preços de supermercado.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: opening ? null : _open,
                child: Text(opening ? 'Abrindo leitor…' : 'Abrir leitor'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
