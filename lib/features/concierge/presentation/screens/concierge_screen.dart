import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/velora_product_card.dart';
import 'package:ecommerce_app/features/concierge/presentation/cubit/concierge_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConciergeScreen extends StatefulWidget {
  const ConciergeScreen({super.key});

  @override
  State<ConciergeScreen> createState() => _ConciergeScreenState();
}

class _ConciergeScreenState extends State<ConciergeScreen> {
  final _inputCtrl = TextEditingController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _send(String text) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    _inputCtrl.clear();
    context.read<ConciergeCubit>().ask(text, isArabic: isArabic);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, color: velora.accent, size: 20),
            const SizedBox(width: 8),
            Text(l10n.aiConcierge),
          ],
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                l10n.aiPromptGift,
                l10n.aiPromptTopRated,
                l10n.aiPromptElectronics,
              ]
                  .map(
                    (prompt) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ActionChip(
                        label: Text(prompt),
                        onPressed: () => _send(prompt),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: BlocBuilder<ConciergeCubit, ConciergeState>(
              builder: (context, state) {
                final items = [
                  ConciergeMessage(isUser: false, text: l10n.aiGreeting),
                  ...state.messages,
                ];
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length + (state.isThinking ? 1 : 0),
                  itemBuilder: (_, index) {
                    if (index == items.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: velora.accent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Curating matches...',
                              style: TextStyle(color: velora.textSecondary),
                            ),
                          ],
                        ),
                      );
                    }
                    final msg = items[index];
                    return Align(
                      alignment: msg.isUser
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        constraints: const BoxConstraints(maxWidth: 320),
                        decoration: BoxDecoration(
                          color: msg.isUser ? scheme.primary : scheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: msg.isUser
                              ? null
                              : Border.all(color: velora.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: TextStyle(
                                color: msg.isUser
                                    ? scheme.onPrimary
                                    : scheme.onSurface,
                                height: 1.4,
                              ),
                            ),
                            if (msg.recommendations.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 230,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: msg.recommendations.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (_, i) => VeloraProductCard(
                                    product: msg.recommendations[i],
                                    width: 155,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(hintText: l10n.aiInputHint),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _send(_inputCtrl.text),
                    style: IconButton.styleFrom(
                      backgroundColor: velora.accent,
                      foregroundColor: velora.onAccent,
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
