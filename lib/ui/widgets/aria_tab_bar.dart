import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../apple_theme.dart';

/// Apple Music–style floating Liquid Glass tab bar with a sliding active pill.
class AriaTabBar extends StatelessWidget {
  const AriaTabBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    this.items = defaultItems,
  });

  static const defaultItems = <AriaTabItem>[
    AriaTabItem(
      label: 'Home',
      icon: CupertinoIcons.house,
      activeIcon: CupertinoIcons.house_fill,
    ),
    AriaTabItem(
      label: 'New',
      icon: CupertinoIcons.sparkles,
      activeIcon: CupertinoIcons.sparkles,
    ),
    AriaTabItem(
      label: 'Radio',
      icon: CupertinoIcons.dot_radiowaves_left_right,
      activeIcon: CupertinoIcons.dot_radiowaves_left_right,
    ),
    AriaTabItem(
      label: 'Library',
      icon: CupertinoIcons.music_albums,
      activeIcon: CupertinoIcons.music_albums_fill,
    ),
    AriaTabItem(
      label: 'Search',
      icon: CupertinoIcons.search,
      activeIcon: CupertinoIcons.search,
    ),
  ];

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final List<AriaTabItem> items;

  @override
  Widget build(BuildContext context) {
    final active = AppleColors.brandOf(context);
    final dark = context.isDark;
    final idle = dark
        ? const Color(0xFFE8E8ED).withValues(alpha: 0.78)
        : const Color(0xFF2C2C33).withValues(alpha: 0.76);
    final clampedIndex = currentIndex.clamp(0, items.length - 1);
    final alignX = items.length <= 1
        ? 0.0
        : -1.0 + (2.0 * clampedIndex / (items.length - 1));

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: dark ? 0.42 : 0.14),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 38, sigmaY: 38),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: dark
                    ? const Color(0xFF1A1A20).withValues(alpha: 0.58)
                    : const Color(0xFFFFFFFF).withValues(alpha: 0.68),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  width: 0.8,
                  color: dark
                      ? const Color(0x38FFFFFF)
                      : const Color(0x22000000),
                ),
              ),
              child: Stack(
                children: [
                  // Specular diagonal glass sheen.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFFFFFFFF)
                                  .withValues(alpha: dark ? 0.14 : 0.55),
                              const Color(0xFFFFFFFF).withValues(alpha: 0.02),
                              const Color(0xFF000000)
                                  .withValues(alpha: dark ? 0.18 : 0.03),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Sliding glass selection pill.
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutBack,
                        alignment: Alignment(alignX, 0),
                        child: FractionallySizedBox(
                          widthFactor: 1 / items.length,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              color: dark
                                  ? const Color(0xFFFFFFFF)
                                      .withValues(alpha: 0.12)
                                  : const Color(0xFF000000)
                                      .withValues(alpha: 0.07),
                              border: Border.all(
                                width: 0.6,
                                color: const Color(0xFFFFFFFF)
                                    .withValues(alpha: dark ? 0.18 : 0.6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: _TabSlot(
                            item: items[i],
                            selected: i == currentIndex,
                            activeColor: active,
                            idleColor: idle,
                            onTap: () {
                              if (i == currentIndex) return;
                              HapticFeedback.selectionClick();
                              onSelect(i);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabSlot extends StatelessWidget {
  const _TabSlot({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.idleColor,
    required this.onTap,
  });

  final AriaTabItem item;
  final bool selected;
  final Color activeColor;
  final Color idleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = selected ? activeColor : idleColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: Icon(
                selected ? item.activeIcon : item.icon,
                size: 22,
                color: tint,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.1,
                color: tint,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AriaTabItem {
  const AriaTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
