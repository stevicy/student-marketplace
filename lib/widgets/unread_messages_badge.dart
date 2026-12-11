import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../data/auth_store.dart';
import '../data/chat_store.dart';

/// A small, live-updating unread counter for the signed-in user.
/// Without a child, it displays only the number (useful inside the drawer).
class UnreadMessagesBadge extends StatelessWidget {
  const UnreadMessagesBadge({super.key, this.child, this.count});
  final Widget? child;
  final int? count;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([
          ChatStore.instance,
          AuthStore.instance,
        ]),
        builder: (context, _) {
          final unread = count ?? ChatStore.instance.unreadCountFor(
              AuthStore.instance.email);
          if (child == null) {
            return unread == 0 ? const SizedBox.shrink() : _CountPill(unread);
          }
          if (unread == 0) return child!;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              child!,
              Positioned(
                right: -12,
                top: -7,
                child: _CountPill(unread),
              ),
            ],
          );
        },
      );
}

class _CountPill extends StatelessWidget {
  const _CountPill(this.count);
  final int count;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 10,
            height: 1.1,
          ),
        ),
      );
}
