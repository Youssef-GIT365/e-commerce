import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/settings/settings_cubit.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/validators.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:ecommerce_app/features/profile/data/repositories_impl/profile_repository_impl.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _formKey = GlobalKey<FormState>();
  final _session = getIt<SecureSessionManager>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: _session.userName);
    _emailCtrl = TextEditingController(text: _session.userEmail);
    _phoneCtrl = TextEditingController(text: _session.userPhone);
    _addressCtrl = TextEditingController(text: _session.userAddress);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final result = await getIt<ProfileRepository>().updateProfile(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);

    switch (result) {
      case SuccessRequest():
        setState(() => _editing = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.profileUpdated)));
      case FailureRequest(exception: final ex):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ex.message ?? 'Update failed')),
        );
    }
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await _session.clearSession();
    if (!mounted) return;
    context.read<CartCubit>().reset();
    context.read<WishlistCubit>().reset();
    context.read<OrdersCubit>().reset();
    context.go('/auth/sign-in');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;
    final isLoggedIn = _session.isLoggedIn;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.account,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: velora.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: Text(
                      (isLoggedIn && _nameCtrl.text.isNotEmpty)
                          ? _nameCtrl.text[0].toUpperCase()
                          : 'G',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoggedIn ? _nameCtrl.text : l10n.guestBannerTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isLoggedIn
                              ? _emailCtrl.text
                              : l10n.guestBannerSubtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: velora.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLoggedIn)
                    FilledButton(
                      onPressed: () => context.push('/auth/sign-in'),
                      child: Text(l10n.signIn),
                    )
                  else
                    IconButton(
                      onPressed: () => setState(() => _editing = !_editing),
                      icon: Icon(
                        _editing ? Icons.close_rounded : Icons.edit_outlined,
                      ),
                    ),
                ],
              ),
            ),
            if (isLoggedIn && _editing) ...[
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      validator: AppValidators.validateFullName,
                      decoration: InputDecoration(labelText: l10n.fullNameLabel),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailCtrl,
                      validator: AppValidators.validateEmail,
                      decoration: InputDecoration(labelText: l10n.emailLabel),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? null
                          : AppValidators.validatePhoneNumber(v),
                      decoration: InputDecoration(labelText: l10n.phoneLabel),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressCtrl,
                      decoration: InputDecoration(labelText: l10n.addressLabel),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _saving ? null : _saveProfile,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.saveChanges),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, settings) {
                return Column(
                  children: [
                    _MenuTile(
                      icon: settings.isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_outlined,
                      title: l10n.appearance,
                      trailing: Switch(
                        value: settings.isDark,
                        activeThumbColor: velora.accent,
                        onChanged: (_) =>
                            context.read<SettingsCubit>().toggleTheme(),
                      ),
                    ),
                    _MenuTile(
                      icon: Icons.language_rounded,
                      title: l10n.language,
                      trailing: TextButton(
                        onPressed: () =>
                            context.read<SettingsCubit>().toggleLocale(),
                        child: Text(
                          settings.isArabic ? 'English' : 'العربية',
                          style: TextStyle(
                            color: velora.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            _MenuTile(
              icon: Icons.favorite_border_rounded,
              title: l10n.wishlist,
              onTap: () => context.push('/wishlist'),
            ),
            _MenuTile(
              icon: Icons.compare_arrows_rounded,
              title: l10n.compareProducts,
              onTap: () => context.push('/compare'),
            ),
            _MenuTile(
              icon: Icons.auto_awesome_rounded,
              title: l10n.aiConcierge,
              onTap: () => context.push('/concierge'),
            ),
            if (isLoggedIn) ...[
              _MenuTile(
                icon: Icons.location_on_outlined,
                title: l10n.savedAddresses,
                onTap: () => context.push('/addresses'),
              ),
              _MenuTile(
                icon: Icons.lock_reset_rounded,
                title: l10n.changePassword,
                onTap: () => context.push('/auth/change-password'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: Icon(Icons.logout_rounded, color: scheme.error),
                label: Text(
                  l10n.signOut,
                  style: TextStyle(color: scheme.error),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: BorderSide(color: scheme.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: velora.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: velora.accent),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: trailing ??
            Icon(Icons.chevron_right_rounded, color: velora.textSecondary),
        onTap: onTap,
      ),
    );
  }
}
