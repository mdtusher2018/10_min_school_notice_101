import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';

/// Shared layout for the empty, caught-up and error states.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tt = Theme.of(context).textTheme;
    final sp = context.sp;
    return Padding(
      padding: EdgeInsets.all(sp.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: isError ? cs.errorContainer : cs.primaryContainer,
            child: Icon(
              icon,
              size: 34,
              color: isError ? cs.error : cs.onPrimaryContainer,
            ),
          ),
          SizedBox(height: sp.lg),
          Text(
            title,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: sp.xs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          if (actionLabel != null) ...[
            SizedBox(height: sp.lg),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
