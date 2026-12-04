import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/orders/orders_bloc.dart';
import '../core/theme.dart';
import '../widgets/state_views.dart';

class StoreCart extends StatelessWidget {
  const StoreCart({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CartBloc, CartState>(
          listenWhen: (prev, curr) => curr.error != null && prev.error != curr.error,
          listener: (context, state) {
            if (state.error != null) {
              AppFeedback.show(context, state.error!.message, isError: true);
            }
          },
        ),
        BlocListener<OrdersBloc, OrdersState>(
          listenWhen: (prev, curr) =>
              curr.lastCreatedOrder != null &&
              prev.lastCreatedOrder != curr.lastCreatedOrder,
          listener: (context, state) {
            context.read<CartBloc>().add(CartLoadRequested());
            AppFeedback.show(context, 'Order placed. View it in Orders.');
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: MoonLitTheme.canvas,
        appBar: AppBar(title: const Text('My Bag')),
        body: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state.loading && state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.items.isEmpty) {
              return AppStateView.fromError(
                state.error!,
                onRetry: () => context.read<CartBloc>().add(CartLoadRequested()),
              );
            }
            if (state.items.isEmpty) {
              return const AppStateView(
                icon: Icons.shopping_bag_outlined,
                title: 'Your bag is empty',
                message: 'Pick a desk lamp, bedside orb, or wall sconce to get started.',
              );
            }
            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final item = state.items[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: MoonLitTheme.border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: item.imageUrl,
                                width: 68,
                                height: 68,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title,
                                      style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text(
                                    '${item.size} · ₹${(item.pricePaise / 100).toStringAsFixed(0)}',
                                    style: const TextStyle(
                                        fontSize: 12, color: MoonLitTheme.muted),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                                  onPressed: () => context.read<CartBloc>().add(
                                        CartItemQuantityUpdated(
                                          productId: item.productId,
                                          quantity: item.quantity - 1,
                                          size: item.size,
                                        ),
                                      ),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 20),
                                  onPressed: () => context.read<CartBloc>().add(
                                        CartItemQuantityUpdated(
                                          productId: item.productId,
                                          quantity: item.quantity + 1,
                                          size: item.size,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: MoonLitTheme.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Subtotal',
                              style: TextStyle(fontSize: 12, color: MoonLitTheme.muted)),
                          Text(
                            '₹${(state.subtotalPaise / 100).toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final auth = context.read<AuthBloc>().state;
                          if (auth is! AuthAuthenticated) {
                            AppFeedback.show(
                              context,
                              'Sign in to place your order.',
                              actionLabel: 'Sign in',
                              onAction: () => context.go('/login'),
                            );
                            return;
                          }
                          final addr = auth.defaultAddress;
                          if (addr == null) {
                            AppFeedback.show(
                              context,
                              'Add a shipping address in Account first.',
                              isError: true,
                            );
                            return;
                          }
                          context.read<OrdersBloc>().add(
                                OrderCheckoutRequested(
                                  shippingAddress: addr.toShippingJson(),
                                  idempotencyKey:
                                      'ord_${DateTime.now().millisecondsSinceEpoch}',
                                ),
                              );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MoonLitTheme.obsidian,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Place Order'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
