import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/session.dart';
import '../l10n/core_localizations.dart';
import '../phone.dart';
import 'errors.dart';
import 'widgets.dart';

/// An extra row on the profile screen (e.g. "My addresses" in the buyer app).
class ProfileLink {
  const ProfileLink({required this.icon, required this.title, required this.path});

  final IconData icon;
  final String Function(CoreLocalizations t) title;
  final String path;
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.links = const []});

  final List<ProfileLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final name = user.fullName;

    return Scaffold(
      appBar: AppBar(title: Text(t.profileTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sessionProvider.notifier).reloadProfile(),
        child: ListView(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              leading: CircleAvatar(
                radius: 28,
                child: Text((name ?? '?').characters.first.toUpperCase(), style: theme.textTheme.titleLarge),
              ),
              title: Text(name ?? t.noName, style: theme.textTheme.titleLarge),
              subtitle: Text(KgPhone.format(user.phone)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(t.personalData),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/profile/edit'),
            ),
            for (final l in links)
              ListTile(
                leading: Icon(l.icon),
                title: Text(l.title(t)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(l.path),
              ),
            const Divider(),
            ListTile(
              key: const Key('logout'),
              leading: Icon(Icons.logout, color: theme.colorScheme.error),
              title: Text(t.logout, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () async {
                if (await confirmDialog(context, title: t.logoutConfirm, action: t.logout)) {
                  await ref.read(sessionProvider.notifier).logout();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _user = ref.read(currentUserProvider);
  late final _first = TextEditingController(text: _user.firstName);
  late final _last = TextEditingController(text: _user.lastName);
  late final _email = TextEditingController(text: _user.email);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final t = CoreLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await ref
          .read(profileApiProvider)
          .update(firstName: clean(_first.text), lastName: clean(_last.text), email: clean(_email.text));
      await ref.read(sessionProvider.notifier).setUser(user);
      if (mounted) {
        showSnack(context, t.saved);
        context.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CoreLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.personalData)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              key: const Key('firstName'),
              controller: _first,
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              decoration: InputDecoration(labelText: t.firstName, counterText: ''),
              validator: (v) => clean(v ?? '') == null ? t.firstNameRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _last,
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              decoration: InputDecoration(labelText: t.lastName, counterText: ''),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: t.email),
              validator: (v) {
                final s = clean(v ?? '');
                return s != null && !looksLikeEmail(s) ? t.errInvalidEmail : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: KgPhone.format(_user.phone),
              enabled: false,
              decoration: InputDecoration(labelText: t.phone),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 20),
            BusyButton(key: const Key('save'), label: t.save, busy: _busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
