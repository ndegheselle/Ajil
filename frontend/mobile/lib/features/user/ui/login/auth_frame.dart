import 'package:ajil/ui/shell/page.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:ajil/ui/theme/tokens.dart';
import 'package:flutter/widgets.dart';

/// The frame of the login and the sign-up, over the whole screen: the app's name, [title], then
/// [child], centred; [footer] — the way to the other one — at the bottom.
class AuthFrame extends StatelessWidget {
  const AuthFrame({super.key, required this.title, required this.child, required this.footer});

  final String title;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      header: const SizedBox.shrink(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpaces.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpaces.spacing,
            children: [
              Text('Ajil', style: context.titleText),
              Text(title, style: context.headingText),
              child,
            ],
          ),
        ),
      ),
      actions: Padding(padding: const EdgeInsets.all(AppSpaces.page), child: footer),
    );
  }
}
