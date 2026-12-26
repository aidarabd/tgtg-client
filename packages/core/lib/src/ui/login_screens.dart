import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import '../auth/session.dart';
import '../l10n/core_localizations.dart';
import '../models.dart';
import '../phone.dart';
import 'errors.dart';
import 'widgets.dart';

class CodeArgs {
  const CodeArgs(this.phone, this.sent);

  final String phone;
  final OtpSent sent;
}

class RegisterArgs {
  const RegisterArgs(this.phone, this.code, {required this.existingAccount});

  final String phone;
  final String code;
  final bool existingAccount;
}

/// Step 1: phone number.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _phone = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = CoreLocalizations.of(context);
    final phone = KgPhone.fromLocal(_phone.text);
    if (phone == null) {
      setState(() => _error = t.phoneInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sent = await ref.read(sessionProvider.notifier).requestCode(phone);
      if (mounted) unawaited(context.push('/login/code', extra: CodeArgs(phone, sent)));
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CoreLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.eco_rounded, size: 64, color: theme.colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(config.appName, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 32),
                  Text(t.loginTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(t.loginSubtitle, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 20),
                  TextField(
                    key: const Key('phone'),
                    controller: _phone,
                    autofocus: true,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumberNational],
                    inputFormatters: [KgPhoneInputFormatter()],
                    style: theme.textTheme.titleMedium,
                    decoration: InputDecoration(
                      labelText: t.phoneLabel,
                      prefixText: '${KgPhone.prefix} ',
                      hintText: '555 123 456',
                      errorText: _error,
                      errorMaxLines: 3,
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 20),
                  BusyButton(key: const Key('getCode'), label: t.getCode, busy: _busy, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Step 2: the SMS code.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key, required this.args});

  final CodeArgs args;

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  static const codeLength = 6;

  final _code = TextEditingController();
  Timer? _timer;
  late int _resendIn = widget.args.sent.resendAfterSeconds;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer(_resendIn);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _resendIn = seconds);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendIn <= 1) timer.cancel();
      setState(() => _resendIn--);
    });
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (code.length != codeLength || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final outcome = await ref.read(sessionProvider.notifier).verify(widget.args.phone, code);
      // signed in: the router leaves the login screens by itself
      if (outcome != LoginOutcome.signedIn && mounted) {
        unawaited(
          context.push(
            '/login/register',
            extra: RegisterArgs(widget.args.phone, code, existingAccount: outcome == LoginOutcome.existingAccount),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _code.clear();
        setState(() => _error = errorMessage(context, e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final t = CoreLocalizations.of(context);
    setState(() => _error = null);
    try {
      final sent = await ref.read(sessionProvider.notifier).requestCode(widget.args.phone);
      _code.clear();
      _startTimer(sent.resendAfterSeconds);
      if (mounted) showSnack(context, t.codeResent);
    } on ApiException catch (e) {
      if (e.retryAfterSeconds != null) _startTimer(e.retryAfterSeconds!);
      if (mounted) setState(() => _error = errorMessage(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.codeTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(t.codeSentTo(KgPhone.format(widget.args.phone)), style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 20),
                  TextField(
                    key: const Key('code'),
                    controller: _code,
                    autofocus: true,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(codeLength),
                    ],
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 12),
                    decoration: InputDecoration(
                      labelText: t.codeLabel,
                      errorText: _error,
                      errorMaxLines: 3,
                      counterText: '',
                    ),
                    onChanged: (v) {
                      if (v.length == codeLength) _submit();
                    },
                  ),
                  const SizedBox(height: 20),
                  BusyButton(label: t.confirm, busy: _busy, onPressed: _submit),
                  const SizedBox(height: 12),
                  TextButton(
                    key: const Key('resend'),
                    onPressed: _resendIn > 0 || _busy ? null : _resend,
                    child: Text(_resendIn > 0 ? t.resendIn(_resendIn) : t.resend),
                  ),
                  TextButton(onPressed: () => context.pop(), child: Text(t.changePhone)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Step 3 (new users and users of another app): name and email.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, required this.args});

  final RegisterArgs args;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .register(
            phone: widget.args.phone,
            code: widget.args.code,
            firstName: clean(_first.text),
            lastName: clean(_last.text),
            email: clean(_email.text),
          );
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.registerTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(t.registerSubtitle, style: theme.textTheme.titleMedium),
                    if (widget.args.existingAccount) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(padding: const EdgeInsets.all(16), child: Text(t.existingAccountNote)),
                      ),
                    ],
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('firstName'),
                      controller: _first,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.givenName],
                      maxLength: 100,
                      decoration: InputDecoration(labelText: t.firstName, counterText: ''),
                      validator: (v) => clean(v ?? '') == null ? t.firstNameRequired : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _last,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.familyName],
                      maxLength: 100,
                      decoration: InputDecoration(labelText: t.lastNameOptional, counterText: ''),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(labelText: t.emailOptional),
                      validator: (v) {
                        final s = clean(v ?? '');
                        return s != null && !looksLikeEmail(s) ? t.errInvalidEmail : null;
                      },
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                    ],
                    const SizedBox(height: 20),
                    BusyButton(key: const Key('register'), label: t.registerButton, busy: _busy, onPressed: _submit),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
