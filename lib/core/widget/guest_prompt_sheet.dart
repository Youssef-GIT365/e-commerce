import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Future<void> showGuestSignInPrompt(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final velora = context.velora;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: velora.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Icon(Icons.lock_outline_rounded, size: 36, color: velora.accent),
            const SizedBox(height: 12),
            Text(
              l10n.signInRequiredTitle,
              textAlign: TextAlign.center,
              style: Theme.of(sheetCtx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.signInRequiredMessage,
              textAlign: TextAlign.center,
              style: Theme.of(sheetCtx).textTheme.bodyMedium?.copyWith(
                    color: velora.textSecondary,
                  ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(sheetCtx);
                context.push('/auth/sign-in');
              },
              child: Text(l10n.signIn),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(sheetCtx),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    ),
  );
}
