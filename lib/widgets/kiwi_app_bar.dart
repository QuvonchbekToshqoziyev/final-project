import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_constants.dart';

/// Standardized AppBar providing a reliable Back button (falling back to Home)
/// and a direct Home shortcut on every secondary screen.
class KiwiAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KiwiAppBar({
    super.key,
    required this.title,
    this.isRootTab = false,
    this.showHomeAction = true,
    this.actions,
  });

  final String title;
  final bool isRootTab;
  final bool showHomeAction;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: isRootTab
          ? null
          : IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.goNamed(AppRoutes.home);
                }
              },
            ),
      title: Text(title),
      actions: [
        ...?actions,
        if (showHomeAction)
          IconButton(
            tooltip: 'Home',
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.goNamed(AppRoutes.home),
          ),
      ],
    );
  }
}
