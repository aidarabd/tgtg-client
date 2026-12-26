import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

/// Offers near the user will go here once the backend has them.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = CoreLocalizations.of(context);
    final name = ref.watch(currentUserProvider).firstName;
    return Scaffold(
      appBar: AppBar(title: Text(name == null ? t.helloNoName : t.hello(name))),
      body: MessageView(icon: Icons.shopping_basket_outlined, text: t.buyerHomeEmpty),
    );
  }
}
