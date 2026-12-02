import 'package:ajil/features/user/routes.dart';
import 'package:ajil/features/user/state/login_form.dart';
import 'package:ajil/features/user/ui/login/auth_frame.dart';
import 'package:ajil/features/user/ui/login/code_step.dart';
import 'package:ajil/features/user/ui/login/email_step.dart';
import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

/// Signing in: the email with its password, or a code sent to it. The router leaves this page
/// once the session is set.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.user.login;
    final codeSent = ref.watch(loginFormProvider.select((form) => form.codeSent));

    return AuthFrame(
      title: t.title,
      footer: FButton(variant: .ghost, onPress: () => context.go(UserRoutes.signUp), child: Text(t.toSignUp)),
      child: codeSent ? const LoginCodeStep() : const LoginEmailStep(),
    );
  }
}
