import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:reality_app/splash_screen/splash_screen_view.dart';
import 'package:reality_app/splash_screen/splash_screen_login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RootPage(),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool _showSplash = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initSplashLogic();
  }

  Future<void> _initSplashLogic() async {
    final shouldShow = await SplashLogic.shouldShowSplash();

    if (!mounted) return;

    setState(() {
      _showSplash = shouldShow;
      _initialized = true;
    });

    if (shouldShow) {
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _showSplash = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        MyHomePage(title: 'Flutter WebView', showSplash: _showSplash),
        if (_showSplash) const SplashScreen(),
      ],
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title, required this.showSplash});

  final String title;
  final bool showSplash;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  InAppWebViewController? _controller;
  bool _isLoading = true;
  bool _isError = false;

  bool get _isSupportedPlatform {
    return !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_controller != null && await _controller!.canGoBack()) {
          _controller!.goBack();
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            if (_isSupportedPlatform && !_isError)
              InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri('https://tal-reality-app-fd.vercel.app/'),
                ),
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  mediaPlaybackRequiresUserGesture: false,
                  useHybridComposition: true,
                  disableVerticalScroll: false,
                  disableHorizontalScroll: false,
                  overScrollMode: OverScrollMode.NEVER,
                  cacheEnabled: true,
                  transparentBackground: false,
                  supportZoom: false,
                ),
                onWebViewCreated: (controller) {
                  _controller = controller;
                },
                onLoadStop: (_, __) {
                  setState(() => _isLoading = false);
                },
                onLoadError: (_, __, ___, ____) {
                  setState(() {
                    _isLoading = false;
                    _isError = true;
                  });
                },
              ),

            if (!_isSupportedPlatform)
              const Center(
                child: Text(
                  'InAppWebView is not supported on this platform',
                  style: TextStyle(fontSize: 16),
                ),
              ),

            if (_isLoading && !_isError && !widget.showSplash)
              const Center(child: CircularProgressIndicator()),

            if (_isError)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'No Internet Connection',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isError = false;
                          _isLoading = true;
                        });
                        _controller?.reload();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
