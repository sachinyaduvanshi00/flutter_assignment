import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../models/simulation_item.dart';

class SimulationWebViewScreen extends StatefulWidget {
  const SimulationWebViewScreen({
    required this.simulation,
    required this.uri,
    super.key,
  });

  final SimulationItem simulation;
  final Uri uri;

  @override
  State<SimulationWebViewScreen> createState() =>
      _SimulationWebViewScreenState();
}

class _SimulationWebViewScreenState extends State<SimulationWebViewScreen> {
  late final WebViewController _controller;

  int _loadingProgress = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: _handleProgress,
          onPageStarted: _handlePageStarted,
          onWebResourceError: _handleWebResourceError,
          onNavigationRequest: _handleNavigationRequest,
        ),
      );

    _configureAndroidWebView();

    unawaited(_controller.loadRequest(widget.uri));
  }

  void _configureAndroidWebView() {
    if (_controller.platform is! AndroidWebViewController) {
      return;
    }

    final AndroidWebViewController androidController =
        _controller.platform as AndroidWebViewController;

    unawaited(androidController.setMediaPlaybackRequiresUserGesture(false));
  }

  void _handleProgress(int progress) {
    if (!mounted) {
      return;
    }

    setState(() {
      _loadingProgress = progress;
    });
  }

  void _handlePageStarted(String url) {
    if (!mounted) {
      return;
    }

    setState(() {
      _errorMessage = null;
    });
  }

  void _handleWebResourceError(WebResourceError error) {
    if (error.isForMainFrame != true || !mounted) {
      return;
    }

    setState(() {
      _errorMessage = error.description;
    });
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    final Uri? requestedUri = Uri.tryParse(request.url);

    final bool isLocalRequest =
        requestedUri != null &&
        requestedUri.host == InternetAddress.loopbackIPv4.address;

    return isLocalRequest
        ? NavigationDecision.navigate
        : NavigationDecision.prevent;
  }

  Future<void> _reload() async {
    setState(() {
      _errorMessage = null;
    });

    await _controller.loadRequest(widget.uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.simulation.title),
        actions: <Widget>[
          IconButton(
            onPressed: _reload,
            tooltip: 'Reload',
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: _loadingProgress < 100
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(value: _loadingProgress / 100),
              )
            : null,
      ),
      body: _errorMessage == null
          ? WebViewWidget(controller: _controller)
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Simulation failed to load.'
                      '\n\n$_errorMessage',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
