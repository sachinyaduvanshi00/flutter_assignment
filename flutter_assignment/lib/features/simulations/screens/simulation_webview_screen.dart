import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/simulation_item.dart';

class SimulationWebViewScreen extends StatefulWidget {
  const SimulationWebViewScreen({required this.simulation, super.key});

  final SimulationItem simulation;

  @override
  State<SimulationWebViewScreen> createState() =>
      _SimulationWebViewScreenState();
}

class _SimulationWebViewScreenState extends State<SimulationWebViewScreen> {
  late final WebViewController _controller;

  int _loadingProgress = 0;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (!mounted) {
              return;
            }

            setState(() {
              _loadingProgress = progress;
            });
          },
        ),
      )
      ..loadHtmlString(_buildPlaceholderHtml(widget.simulation));
  }

  String _buildPlaceholderHtml(SimulationItem simulation) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport"
        content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: Arial, sans-serif;
      margin: 0;
      padding: 24px;
      background-color: #f7f7fa;
      color: #202124;
    }

    .container {
      max-width: 600px;
      margin: 80px auto;
      padding: 24px;
      background-color: white;
      border-radius: 16px;
      text-align: center;
      box-shadow: 0 4px 14px rgba(0, 0, 0, 0.08);
    }

    h1 {
      margin-bottom: 12px;
    }

    p {
      color: #5f6368;
      line-height: 1.5;
    }
  </style>
</head>
<body>
  <div class="container">
    <h1>${simulation.title}</h1>
    <p>${simulation.description}</p>
    <p>Local simulation integration will be added next.</p>
  </div>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.simulation.title)),
      body: Column(
        children: <Widget>[
          if (_loadingProgress < 100)
            LinearProgressIndicator(value: _loadingProgress / 100),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
