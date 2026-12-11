import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_theme.dart';

/// Device authentication (biometrics or the device passcode). Abstracted for
/// tests.
abstract interface class DeviceAuthenticator {
  Future<bool> isAvailable();
  Future<bool> authenticate(String reason);
}

class LocalDeviceAuthenticator implements DeviceAuthenticator {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } on Exception {
      return false;
    }
  }
}

final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>((ref) => LocalDeviceAuthenticator());

/// Optional lock for the Dua Diary and Questions & Notes. When enabled the
/// user must authenticate once per app session (re-locks on backgrounding).
class PrivacyLockController extends Notifier<({bool enabled, bool unlocked})> {
  @override
  ({bool enabled, bool unlocked}) build() =>
      (enabled: ref.read(preferencesServiceProvider).privacyLock, unlocked: false);

  Future<bool> setEnabled(bool enabled, String reason) async {
    final auth = ref.read(deviceAuthenticatorProvider);
    if (enabled && !(await auth.isAvailable() && await auth.authenticate(reason))) return false;
    await ref.read(preferencesServiceProvider).setPrivacyLock(enabled);
    state = (enabled: enabled, unlocked: enabled);
    return true;
  }

  Future<void> unlock(String reason) async {
    if (await ref.read(deviceAuthenticatorProvider).authenticate(reason)) {
      state = (enabled: state.enabled, unlocked: true);
    }
  }

  void lock() {
    if (state.enabled) state = (enabled: true, unlocked: false);
  }
}

final privacyLockProvider =
    NotifierProvider<PrivacyLockController, ({bool enabled, bool unlocked})>(PrivacyLockController.new);

/// Shows [child] only when the privacy lock is off or unlocked.
class PrivateGate extends ConsumerStatefulWidget {
  const PrivateGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PrivateGate> createState() => _PrivateGateState();
}

class _PrivateGateState extends ConsumerState<PrivateGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _prompt());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) ref.read(privacyLockProvider.notifier).lock();
  }

  void _prompt() {
    final s = ref.read(privacyLockProvider);
    if (s.enabled && !s.unlocked && mounted) {
      ref.read(privacyLockProvider.notifier).unlock(AppLocalizations.of(context).unlockReason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(privacyLockProvider);
    if (!s.enabled || s.unlocked) return widget.child;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline_rounded, size: 56, color: context.reading.accent),
              const SizedBox(height: 16),
              Text(l10n.privateSpaceLocked, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _prompt,
                icon: const Icon(Icons.fingerprint_rounded),
                label: Text(l10n.unlock),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
