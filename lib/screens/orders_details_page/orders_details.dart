import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/orders/orders_bloc.dart';
import '../../core/theme.dart';
import '../../widgets/state_views.dart';

class OrdersDetails extends StatelessWidget {
  const OrdersDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoonLitTheme.canvas,
      appBar: AppBar(title: const Text('Order History')),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          if (state.loading && state.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.orders.isEmpty) {
            return AppStateView.fromError(
              state.error!,
              onRetry: () => context.read<OrdersBloc>().add(OrdersLoadRequested()),
            );
          }
          if (state.orders.isEmpty) {
            return const AppStateView(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Your completed and pending lighting orders will appear here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final o = state.orders[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MoonLitTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '#${o.id.substring(0, 8)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Chip(label: Text(o.status)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '₹${(o.totalPaise / 100).toStringAsFixed(0)} · ${o.items.length} item(s)',
                      style: const TextStyle(color: MoonLitTheme.muted, fontSize: 13),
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
