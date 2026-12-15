import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:losslesso/l10n/app_localizations.dart';

import '../../domain/entities/navidrome_config.dart';
import '../providers/navidrome_provider.dart';

class NavidromeConnectDialog extends ConsumerStatefulWidget {
  const NavidromeConnectDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => const NavidromeConnectDialog(),
    );
  }

  @override
  ConsumerState<NavidromeConnectDialog> createState() => _NavidromeConnectDialogState();
}

class _NavidromeConnectDialogState extends ConsumerState<NavidromeConnectDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlCtrl;
  late final TextEditingController _userCtrl;
  late final TextEditingController _passCtrl;
  bool _obscure = true;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final current = ref.read(navidromeControllerProvider).config;
    _urlCtrl = TextEditingController(text: current?.serverUrl ?? '');
    _userCtrl = TextEditingController(text: current?.username ?? '');
    _passCtrl = TextEditingController(text: current?.password ?? '');
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _localError = null);

    final cfg = NavidromeConfig(
      serverUrl: _urlCtrl.text.trim(),
      username: _userCtrl.text.trim(),
      password: _passCtrl.text,
    );

    final ok = await ref.read(navidromeControllerProvider.notifier).connectAndSave(cfg);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _localError = ref.read(navidromeControllerProvider).error ?? l10n.authFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ndState = ref.watch(navidromeControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.cloud_sync_rounded),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.connectNavidromeTitle)),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _urlCtrl,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.serverUrlLabel,
                  hintText: 'http://192.168.1.50:4533',
                  prefixIcon: const Icon(Icons.dns_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l10n.enterServerUrl;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _userCtrl,
                decoration: InputDecoration(
                  labelText: l10n.usernameLabel,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l10n.enterUsername;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.passwordLabel,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.enterPassword;
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Text(
                l10n.navidromeConnectHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
              ),
              if (_localError != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _localError!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (ndState.isConnected)
          TextButton(
            onPressed: ndState.isConnecting
                ? null
                : () async {
                    await ref.read(navidromeControllerProvider.notifier).disconnect();
                    if (context.mounted) Navigator.of(context).pop(false);
                  },
            child: Text(
              l10n.disconnect,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        TextButton(
          onPressed: ndState.isConnecting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: ndState.isConnecting ? null : _submit,
          child: ndState.isConnecting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.testAndConnect),
        ),
      ],
    );
  }
}
