import 'package:flutter/material.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/src/widgets/button.dart';
import 'package:pao_ui/src/widgets/logo.dart';
import 'package:pao_ui/src/widgets/states.dart';

/// "Welcome back": the session expired and the user must sign in again (C63).
class PaoSessionExpiredView extends StatelessWidget {
  /// Creates the view; [onSignIn] opens the sign-in flow.
  const PaoSessionExpiredView({required this.onSignIn, super.key});

  /// Opens sign-in.
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = PaoL10n.of(context);
    return PaoMessageState(
      icon: Icons.lock_clock_outlined,
      // The owner wants the logo, not the written name, to mark the app.
      illustration: const Center(child: PaoLogo(height: 56)),
      title: l10n.sessionExpiredTitle,
      message: l10n.sessionExpiredBody,
      action: PaoButton(label: l10n.actionContinue, onPressed: onSignIn),
    );
  }
}

/// Shown when the account's role may not open a screen; [onHome] adds the
/// way back, since a denied page has nothing to retry.
class PaoAccessDeniedView extends StatelessWidget {
  /// Creates the view.
  const PaoAccessDeniedView({this.onHome, super.key});

  /// Opens the app's home screen.
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = PaoL10n.of(context);
    return PaoMessageState(
      icon: Icons.block_outlined,
      title: l10n.accessDeniedTitle,
      message: l10n.accessDenied,
      action: _home(l10n, onHome),
    );
  }
}

/// Shown for a link to a record that does not exist, such as a mistyped ID.
class PaoNotFoundView extends StatelessWidget {
  /// Creates the view; [onHome] adds the way back.
  const PaoNotFoundView({this.onHome, super.key});

  /// Opens the app's home screen.
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = PaoL10n.of(context);
    return PaoMessageState(
      icon: Icons.search_off_outlined,
      title: l10n.notFoundTitle,
      message: l10n.notFoundBody,
      action: _home(l10n, onHome),
    );
  }
}

Widget? _home(PaoL10n l10n, VoidCallback? onHome) => onHome == null
    ? null
    : PaoButton(label: l10n.actionBackHome, onPressed: onHome, expand: false);
