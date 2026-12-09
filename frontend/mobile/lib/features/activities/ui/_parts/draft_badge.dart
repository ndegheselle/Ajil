import 'package:ajil/ui/i18n/strings.g.dart';
import 'package:ajil/ui/theme/text.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Marks a draft activity. Only admins are sent drafts, so only they ever see it.
class DraftBadge extends StatelessWidget {
  const DraftBadge({super.key});

  @override
  Widget build(BuildContext context) => FBadge(variant: .outline, child: Text(context.t.activities.draft, style: context.overlineText));
}
