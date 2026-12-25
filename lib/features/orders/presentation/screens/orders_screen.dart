import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    if (getIt<SecureSessionManager>().isLoggedIn) {
      context.read<OrdersCubit>().loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;
    final isLoggedIn = getIt<SecureSessionManager>().isLoggedIn;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              l10n.myOrders,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Expanded(
            child: !isLoggedIn
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_shipping_outlined,
                              size: 60, color: velora.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            l10n.signInRequiredMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: velora.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.push('/auth/sign-in'),
                            child: Text(l10n.signIn),
                          ),
                        ],
                      ),
                    ),
                  )
                : BlocBuilder<OrdersCubit, OrdersState>(
                    builder: (context, state) {
                      if (state.isLoading && state.orders.isEmpty) {
                        return Center(
                          child: CircularProgressIndicator(color: velora.accent),
                        );
                      }

                      if (state.orders.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined,
                                  size: 56, color: velora.textSecondary),
                              const SizedBox(height: 12),
                              Text(l10n.noOrdersYet),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: velora.accent,
                        onRefresh: () =>
                            context.read<OrdersCubit>().loadOrders(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                          itemCount: state.orders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, index) {
                            final order = state.orders[index];
                            final progress = order.isDelivered ? 4 : 3;
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: scheme.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: velora.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '#VLR-${order.id.length > 6 ? order.id.substring(order.id.length - 6) : order.id}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (order.isDelivered
                                                  ? velora.success
                                                  : velora.accent)
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        child: Text(
                                          order.isDelivered
                                              ? l10n.orderDelivered
                                              : l10n.orderInTransit,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: order.isDelivered
                                                ? velora.success
                                                : velora.accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${order.isPaid ? l10n.orderPaid : l10n.orderUnpaid} • ${order.cartItems.length} items',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: velora.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: List.generate(
                                      4,
                                      (step) => Expanded(
                                        child: Container(
                                          height: 4,
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 2),
                                          decoration: BoxDecoration(
                                            color: step < progress
                                                ? (order.isDelivered
                                                    ? velora.success
                                                    : velora.accent)
                                                : velora.border,
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        order.createdAt != null
                                            ? '${order.createdAt!.day}/${order.createdAt!.month}/${order.createdAt!.year}'
                                            : '',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: velora.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        'EGP ${order.totalOrderPrice.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
