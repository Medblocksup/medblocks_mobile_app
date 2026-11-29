import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../widgets/app_theme_data.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  static final _policy = Uri.https('sites.google.com', '/view/medblocks/home');
  WebViewController? _controller;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance != null) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final controller = _controller ??= WebViewController();
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            return uri?.scheme == 'https' && uri?.host == _policy.host
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != false) _showError();
          },
        ),
      );
      if (mounted) await controller.loadRequest(_policy);
    } catch (_) {
      _showError();
    }
  }

  void _showError() {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = true;
    });
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _policy.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Privacy policy link copied.'.tr)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: medicineAppBar('Privacy Policy'.tr, actions: [
        IconButton(
          tooltip: 'Copy link'.tr,
          onPressed: _copyLink,
          icon: const Icon(Icons.copy_outlined),
        ),
      ]),
      body: SafeArea(
        child: _failed || controller == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Could not open the privacy policy. Copy the link to open it in your browser.'.tr,
                        textAlign: TextAlign.center,
                      ),
                      if (_failed)
                        TextButton(onPressed: _load, child: Text('Try again'.tr)),
                    ],
                  ),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  WebViewWidget(controller: controller),
                  if (_loading)
                    const Align(
                      alignment: Alignment.topCenter,
                      child: LinearProgressIndicator(),
                    ),
                ],
              ),
      ),
    );
  }
}
