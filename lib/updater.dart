import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateChecker extends StatefulWidget {
  final Widget child;
  const UpdateChecker({super.key, required this.child});

  @override
  State<UpdateChecker> createState() => _UpdateCheckerState();
}

class _UpdateCheckerState extends State<UpdateChecker> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  bool _isNewer(String remote, String local) {
    List<int> parts(String v) =>
        v.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final r = parts(remote), l = parts(local);
    for (var i = 0; i < 3; i++) {
      final a = i < r.length ? r[i] : 0;
      final b = i < l.length ? l[i] : 0;
      if (a != b) return a > b;
    }
    return false;
  }

  Future<void> _check() async {
    if (const bool.fromEnvironment('PLAY')) return;
    try {
      final info = await PackageInfo.fromPlatform();
      final res = await http.get(Uri.parse(
          'https://api.github.com/repos/The-penguin-cloud73/mathematicus/releases/latest'));
      debugPrint('Update check: HTTP ${res.statusCode}, local ${info.version}');
      if (res.statusCode != 200 || !mounted) return;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final version = (data['tag_name'] as String).replaceFirst('v', '');
      if (!_isNewer(version, info.version) || !mounted) return;
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text('Version $version is available'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => launchUrl(Uri.parse(data['html_url'] as String)),
              child: const Text('Download'),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
