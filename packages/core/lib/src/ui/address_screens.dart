import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/session.dart';
import '../l10n/core_localizations.dart';
import '../models.dart';
import 'errors.dart';
import 'widgets.dart';

final addressesProvider = FutureProvider.autoDispose<List<Address>>((ref) => ref.watch(profileApiProvider).addresses());

final addressLabelsProvider = FutureProvider<List<AddressLabel>>(
  (ref) => ref.watch(profileApiProvider).addressLabels(),
);

IconData _labelIcon(String? code) => switch (code) {
  'HOME' => Icons.home_outlined,
  'WORK' => Icons.work_outline,
  _ => Icons.place_outlined,
};

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = CoreLocalizations.of(context);
    final addresses = ref.watch(addressesProvider);
    final labels = ref.watch(addressLabelsProvider).value ?? const [];

    String title(Address a) =>
        a.customLabel ?? labels.where((l) => l.id == a.labelId).map((l) => l.name).firstOrNull ?? a.addressLine;

    return Scaffold(
      appBar: AppBar(title: Text(t.addressesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addAddress'),
        onPressed: () => context.push('/profile/addresses/new'),
        icon: const Icon(Icons.add),
        label: Text(t.addAddress),
      ),
      body: switch (addresses) {
        AsyncData(:final value) when value.isEmpty => MessageView(
          icon: Icons.location_off_outlined,
          text: t.addressesEmpty,
        ),
        AsyncData(:final value) => RefreshIndicator(
          onRefresh: () => ref.refresh(addressesProvider.future),
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: value.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final a = value[i];
              final heading = title(a);
              return ListTile(
                leading: Icon(_labelIcon(a.labelCode)),
                title: Text(heading),
                subtitle: Text([if (heading != a.addressLine) a.addressLine, ?a.entranceComment].join('\n')),
                isThreeLine: heading != a.addressLine && a.entranceComment != null,
                trailing: a.isDefault ? Chip(label: Text(t.defaultAddress)) : null,
                onTap: () => context.push('/profile/addresses/edit', extra: a),
              );
            },
          ),
        ),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(addressesProvider)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Add (address == null) or edit an address.
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.address});

  final Address? address;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _line = TextEditingController(text: widget.address?.addressLine);
  late final _comment = TextEditingController(text: widget.address?.entranceComment);
  late final _custom = TextEditingController(text: widget.address?.customLabel);
  late String? _labelId = widget.address?.labelId;
  late bool _isDefault = widget.address?.isDefault ?? false;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.address != null;

  @override
  void dispose() {
    _line.dispose();
    _comment.dispose();
    _custom.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      ref.invalidate(addressesProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(List<AddressLabel> labels) async {
    if (!_form.currentState!.validate()) return;
    final isOther = labels.where((l) => l.id == _labelId).firstOrNull?.code == 'OTHER';
    final input = AddressInput(
      addressLine: _line.text.trim(),
      labelId: _labelId,
      customLabel: isOther ? clean(_custom.text) : null,
      lat: widget.address?.lat,
      lng: widget.address?.lng,
      entranceComment: clean(_comment.text),
      isDefault: _isDefault,
    );
    final api = ref.read(profileApiProvider);
    await _run(() => _editing ? api.updateAddress(widget.address!.id, input) : api.addAddress(input));
  }

  Future<void> _delete() async {
    final t = CoreLocalizations.of(context);
    if (!await confirmDialog(context, title: t.deleteAddressConfirm, action: t.delete)) return;
    await _run(() => ref.read(profileApiProvider).deleteAddress(widget.address!.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = CoreLocalizations.of(context);
    final labels = ref.watch(addressLabelsProvider).value ?? const <AddressLabel>[];
    final selected = labels.where((l) => l.id == _labelId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? t.editAddress : t.addAddress),
        actions: [
          if (_editing)
            IconButton(tooltip: t.delete, onPressed: _busy ? null : _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final l in labels)
                  ChoiceChip(
                    avatar: Icon(_labelIcon(l.code), size: 18),
                    label: Text(l.name),
                    selected: l.id == _labelId,
                    onSelected: (on) => setState(() => _labelId = on ? l.id : null),
                  ),
              ],
            ),
            if (selected?.code == 'OTHER') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _custom,
                maxLength: 64,
                decoration: InputDecoration(labelText: t.customLabel, counterText: ''),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('addressLine'),
              controller: _line,
              maxLength: 512,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: t.addressLine, hintText: t.addressLineHint, counterText: ''),
              validator: (v) => clean(v ?? '') == null ? t.addressRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _comment,
              maxLength: 512,
              maxLines: 2,
              decoration: InputDecoration(labelText: t.entranceComment, counterText: ''),
            ),
            // the only way to stop being the default is to make another address the default
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.makeDefault),
              value: _isDefault,
              onChanged: widget.address?.isDefault == true ? null : (v) => setState(() => _isDefault = v),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 16),
            BusyButton(key: const Key('saveAddress'), label: t.save, busy: _busy, onPressed: () => _save(labels)),
          ],
        ),
      ),
    );
  }
}
