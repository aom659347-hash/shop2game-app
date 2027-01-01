import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WebSiteApp());
}

class WebSiteApp extends StatelessWidget {
  const WebSiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shop2game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
        ),
      ),
      home: const WebHomeScreen(),
    );
  }
}

class WebHomeScreen extends StatefulWidget {
  const WebHomeScreen({super.key});

  @override
  State<WebHomeScreen> createState() => _WebHomeScreenState();
}

class _WebHomeScreenState extends State<WebHomeScreen> {
  static const String _targetUrl = 'https://shop2game.com/';
  static const String _customCss = '';
  static const List<String> _adHosts = [
    'doubleclick.net',
    'googlesyndication.com',
    'googleadservices.com',
    'adservice.google.',
    'taboola.com',
    'outbrain.com',
    'popads.net',
    'propellerads.com',
  ];

  late final WebViewController _controller;
  int _progress = 0;
  bool _hasError = false;
  bool _showSplash = true;
  bool _canGoBack = false;
  bool _canGoForward = false;
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(false)
      
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) {
              setState(() {
                _progress = p;
                if (p >= 85 && _showSplash) _showSplash = false;
              });
            }
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _hasError = false);
          },
          onPageFinished: (_) async {
            if (_customCss.trim().isNotEmpty) {
              try {
                await _controller.runJavaScript(
                  "var s=document.createElement('style');s.innerHTML='$_customCss';document.head.appendChild(s);",
                );
              } catch (_) {}
            }
            final back = await _controller.canGoBack();
            final fwd = await _controller.canGoForward();
            if (mounted) {
              setState(() {
                _canGoBack = back;
                _canGoForward = fwd;
                if (_showSplash) _showSplash = false;
              });
            }
          },
          onWebResourceError: (err) {
            if (err.isForMainFrame == true && mounted) {
              setState(() {
                _hasError = true;
                _showSplash = false;
              });
            }
          },
          onNavigationRequest: (req) {
            final u = req.url;
            final lower = u.toLowerCase();
            if (true) {
              for (final host in _adHosts) {
                if (lower.contains(host)) {
                  return NavigationDecision.prevent;
                }
              }
            }
            if (true) {
              final isExternal = lower.startsWith('tel:') ||
                  lower.startsWith('mailto:') ||
                  lower.startsWith('whatsapp:') ||
                  lower.startsWith('tg:') ||
                  lower.contains('wa.me/') ||
                  lower.contains('api.whatsapp.com') ||
                  lower.contains('maps.google.') ||
                  lower.contains('instagram.com/') ||
                  lower.contains('t.me/');
              if (isExternal) {
                launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
                return NavigationDecision.prevent;
              }
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(_targetUrl));
  }

  Future<void> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    final now = DateTime.now();
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('اضغط رجوع مرة أخرى للخروج'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0E12),
        appBar: false
            ? null
            : AppBar(
                backgroundColor: const Color(0xFF0F161D),
                foregroundColor: Colors.white,
                title: const Text(
                  'Shop2game',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                actions: [
                  if (true)
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: () {
                        setState(() => _hasError = false);
                        _controller.reload();
                      },
                    ),
                ],
              ),
        bottomNavigationBar: true
            ? Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0F161D),
                  border: Border(top: BorderSide(color: Colors.white12)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 19,
                          color: _canGoBack ? Colors.white : Colors.white24,
                        ),
                        onPressed: _canGoBack ? () => _controller.goBack() : null,
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 19,
                          color: _canGoForward ? Colors.white : Colors.white24,
                        ),
                        onPressed:
                            _canGoForward ? () => _controller.goForward() : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.home_rounded,
                            color: Color(0xFF10B981)),
                        onPressed: () {
                          setState(() => _hasError = false);
                          _controller.loadRequest(Uri.parse(_targetUrl));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded,
                            color: Colors.white70),
                        onPressed: () {
                          setState(() => _hasError = false);
                          _controller.reload();
                        },
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: SafeArea(
          child: Stack(
            children: [
              if (!_hasError)
                WebViewWidget(controller: _controller)
              else
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF10B981).withValues(alpha: 0.16),
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            size: 40,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'تعذر تحميل الموقع. تحقق من اتصالك بالإنترنت.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 15),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _hasError = false);
                            _controller.loadRequest(Uri.parse(_targetUrl));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_progress > 0 && _progress < 100 && !_showSplash)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: _progress / 100.0,
                    minHeight: 3,
                    color: const Color(0xFF10B981),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              if (_showSplash)
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF07110E), Color(0xFF0E1D18)],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: const Color(0xFF10B981).withValues(alpha: 0.2),
                            border: Border.all(
                              color: const Color(0xFF10B981),
                              width: 1.8,
                            ),
                          ),
                          child: const Icon(
                            Icons.public_rounded,
                            size: 46,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Shop2game',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
