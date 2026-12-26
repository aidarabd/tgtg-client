import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

/// Delivery orders will go here once the backend has them.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = CoreLocalizations.of(context);
    final name = ref.watch(currentUserProvider).firstName;
    return Scaffold(
      appBar: AppBar(title: Text(name == null ? t.helloNoName : t.hello(name))),
      body: MessageView(icon: Icons.delivery_dining_outlined, text: t.courierHomeEmpty),
    );
  }
}
