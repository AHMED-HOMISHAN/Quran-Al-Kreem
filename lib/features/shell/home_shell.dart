import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../azkar/azkar_home_screen.dart';
import '../home/home_screen.dart';
import '../more/more_screen.dart';
import '../prayer/prayer_times_screen.dart';
import '../quran/quran_index_screen.dart';

/// Root navigation. Each tab keeps its own state and scroll position.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const List<_Destination> _destinations = [
    _Destination('الرئيسية', Icons.home_rounded, Icons.home_outlined),
    _Destination('القرآن', Icons.menu_book_rounded, Icons.menu_book_outlined),
    _Destination('الأذكار', Icons.spa_rounded, Icons.spa_outlined),
    _Destination('المواقيت', Icons.mosque_rounded, Icons.mosque_outlined),
    _Destination('المزيد', Icons.grid_view_rounded, Icons.grid_view_outlined),
  ];

  void _select(int index) {
    if (_index == index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onNavigateTab: _select),
          const QuranIndexScreen(),
          const AzkarHomeScreen(),
          const PrayerTimesScreen(),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: _NavBar(
        index: _index,
        destinations: _destinations,
        onSelect: _select,
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.activeIcon, this.icon);

  final String label;
  final IconData activeIcon;
  final IconData icon;
}

/// Floating pill navigation bar — the active tab expands to show its label.
class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.index,
    required this.destinations,
    required this.onSelect,
  });

  final int index;
  final List<_Destination> destinations;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Gap.md,
        0,
        Gap.md,
        MediaQuery.of(context).padding.bottom + Gap.md,
      ),
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: Gap.sm),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.outline),
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < destinations.length; i++)
              _NavItem(
                destination: destinations[i],
                selected: i == index,
                onTap: () => onSelect(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 46,
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 12),
          decoration: BoxDecoration(
            color: selected ? c.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 22,
                color: selected ? c.onPrimary : c.inkFaint,
              ),
              // The label only exists while selected, so the pill grows and
              // shrinks rather than every tab reserving room for text.
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          destination.label,
                          style: AppFonts.ui(
                            size: 13,
                            weight: FontWeight.w700,
                            color: c.onPrimary,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
