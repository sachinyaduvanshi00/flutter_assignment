import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../models/simulation_item.dart';
import '../widgets/simulation_error_view.dart';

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

  Future<void> _reloadSimulation() async {
    if (mounted) {
      setState(() {
        _errorMessage = null;
        _loadingProgress = 0;
      });
    }

    await _controller.loadRequest(widget.uri);
  }

  Future<bool> _handleBackNavigation() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }

    return true;
  }

  Future<void> _handleSystemBack() async {
    final bool shouldClose = await _handleBackNavigation();

    if (shouldClose && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }

        await _handleSystemBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.simulation.title),
          actions: <Widget>[
            IconButton(
              onPressed: _reloadSimulation,
              tooltip: 'Reload',
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: _loadingProgress < 100 && _errorMessage == null
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(value: _loadingProgress / 100),
                )
              : null,
        ),
        body: _errorMessage == null
            ? WebViewWidget(controller: _controller)
            : SimulationErrorView(
                message:
                    'Simulation failed to load.\n\n'
                    '$_errorMessage',
                onRetry: _reloadSimulation,
              ),
      ),
    );
  }
}
