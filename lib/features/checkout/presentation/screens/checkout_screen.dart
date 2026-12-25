import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/validators.dart';
import 'package:ecommerce_app/features/addresses/data/models/address_model.dart';
import 'package:ecommerce_app/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _detailsCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  String _paymentMethod = 'stripe';
  String? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    final session = getIt<SecureSessionManager>();
    _detailsCtrl.text = session.userAddress;
    _phoneCtrl.text = session.userPhone;
    _cityCtrl.text = 'Cairo';
    context.read<AddressesCubit>().loadAddresses();
  }

  @override
  void dispose() {
    _detailsCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _selectAddress(AddressModel addr) {
    setState(() {
      _selectedAddressId = addr.id;
      _detailsCtrl.text = addr.details;
      _phoneCtrl.text = addr.phone;
      _cityCtrl.text = addr.city;
    });
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final cartCubit = context.read<CartCubit>();
    final l10n = AppLocalizations.of(context);

    if (_paymentMethod == 'cod') {
      final ok = await cartCubit.checkoutCashOrder(
        details: _detailsCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
      );
      if (ok && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.orderPlacedSuccess)));
        context.go('/orders');
      }
      return;
    }

    final checkoutUrl = await cartCubit.createStripeSession(
      details: _detailsCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
    );
    if (checkoutUrl != null && mounted) {
      final paid = await context.push<bool>(
        '/checkout/stripe',
        extra: checkoutUrl,
      );
      if (paid == true && mounted) {
        cartCubit.reset();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.orderPlacedSuccess)));
        context.go('/orders');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkout)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.savedAddresses,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => context.push('/addresses'),
                    child: Text(l10n.addNewAddress),
                  ),
                ],
              ),
              BlocBuilder<AddressesCubit, AddressesState>(
                builder: (context, addrState) {
                  if (addrState.addresses.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: addrState.addresses.map((addr) {
                      final selected = _selectedAddressId == addr.id;
                      return GestureDetector(
                        onTap: () => _selectAddress(addr),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: selected
                                ? velora.accent.withValues(alpha: 0.12)
                                : scheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? velora.accent : velora.border,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  color: velora.accent),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(addr.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    Text(
                                      '${addr.details}, ${addr.city}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: velora.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _detailsCtrl,
                validator: AppValidators.validateFullName,
                decoration: InputDecoration(labelText: l10n.addressDetails),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                validator: AppValidators.validatePhoneNumber,
                decoration: InputDecoration(labelText: l10n.phoneLabel),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityCtrl,
                validator: AppValidators.validateFullName,
                decoration: InputDecoration(labelText: l10n.cityLabel),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.paymentMethod,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              _PaymentOptionCard(
                title: l10n.onlineCardStripe,
                subtitle: l10n.onlineCardStripeDesc,
                icon: Icons.credit_card_rounded,
                selected: _paymentMethod == 'stripe',
                onTap: () => setState(() => _paymentMethod = 'stripe'),
              ),
              const SizedBox(height: 10),
              _PaymentOptionCard(
                title: l10n.cashOnDelivery,
                subtitle: l10n.cashOnDeliveryDesc,
                icon: Icons.payments_outlined,
                selected: _paymentMethod == 'cod',
                onTap: () => setState(() => _paymentMethod = 'cod'),
              ),
              const SizedBox(height: 24),
              BlocBuilder<CartCubit, CartState>(
                builder: (context, cartState) {
                  return ElevatedButton(
                    onPressed: cartState.isUpdating ? null : _submitOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: velora.accent,
                      foregroundColor: velora.onAccent,
                    ),
                    child: cartState.isUpdating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            '${l10n.confirmOrder} • EGP ${cartState.cart.totalCartPrice.toStringAsFixed(0)}',
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              selected ? velora.accent.withValues(alpha: 0.12) : scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? velora.accent : velora.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? velora.accent : scheme.onSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: velora.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? velora.accent : velora.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
