import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/validators.dart';
import 'package:ecommerce_app/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AddressesCubit>().loadAddresses();
  }

  void _showAddAddressSheet() {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final aliasCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final cityCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.addNewAddress,
                style: Theme.of(sheetCtx).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: aliasCtrl,
                validator: AppValidators.validateFullName,
                decoration: InputDecoration(labelText: l10n.addressAlias),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: detailsCtrl,
                validator: AppValidators.validateFullName,
                decoration: InputDecoration(labelText: l10n.addressDetails),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                validator: AppValidators.validatePhoneNumber,
                decoration: InputDecoration(labelText: l10n.phoneLabel),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: cityCtrl,
                validator: AppValidators.validateFullName,
                decoration: InputDecoration(labelText: l10n.cityLabel),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final ok = await context.read<AddressesCubit>().addAddress(
                        name: aliasCtrl.text.trim(),
                        details: detailsCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                      );
                  if (ok && sheetCtx.mounted) Navigator.pop(sheetCtx);
                },
                child: Text(l10n.saveChanges),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      aliasCtrl.dispose();
      detailsCtrl.dispose();
      phoneCtrl.dispose();
      cityCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedAddresses)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAddressSheet,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(l10n.addNewAddress),
      ),
      body: BlocBuilder<AddressesCubit, AddressesState>(
        builder: (context, state) {
          if (state.isLoading && state.addresses.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: velora.accent),
            );
          }

          if (state.addresses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off_outlined,
                      size: 56, color: velora.textSecondary),
                  const SizedBox(height: 12),
                  Text(l10n.noAddressesYet),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: state.addresses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final addr = state.addresses[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: velora.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: velora.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            addr.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${addr.details}, ${addr.city}',
                            style: TextStyle(
                              fontSize: 12,
                              color: velora.textSecondary,
                            ),
                          ),
                          Text(
                            addr.phone,
                            style: TextStyle(
                              fontSize: 11,
                              color: velora.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          context.read<AddressesCubit>().deleteAddress(addr.id),
                      icon: Icon(Icons.delete_outline, color: scheme.error),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
