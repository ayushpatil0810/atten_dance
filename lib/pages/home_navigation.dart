import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ui/theme.dart';
import 'dashboard_page.dart';
import 'logging_page.dart';
import 'calendar_page.dart';
import 'insights_page.dart';
import 'more_page.dart';

class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => HomeNavigationState();
}

class HomeNavigationState extends State<HomeNavigation> {
  int _currentIndex = 0;
  DateTime? _logPageDate;

  void navigateToLog({DateTime? date}) {
    HapticFeedback.selectionClick();
    setState(() {
      _currentIndex = 1;
      _logPageDate = date;
    });
  }

  void navigateTo(int index) {
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      const DashboardPage(),
      LoggingPage(initialDate: _logPageDate),
      CalendarPage(onDateSelected: (date) => navigateToLog(date: date)),
      const InsightsPage(),
      const MorePage(),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCardColor : AppTheme.lightPrimaryAccent,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    isSelected: _currentIndex == 0,
                    onTap: () => navigateTo(0),
                  ),
                  _NavItem(
                    icon: Icons.edit_calendar_rounded,
                    isSelected: _currentIndex == 1,
                    onTap: () => navigateTo(1),
                  ),
                  _NavItem(
                    icon: Icons.calendar_month_rounded,
                    isSelected: _currentIndex == 2,
                    onTap: () => navigateTo(2),
                  ),
                  _NavItem(
                    icon: Icons.insights_rounded,
                    isSelected: _currentIndex == 3,
                    onTap: () => navigateTo(3),
                  ),
                  _NavItem(
                    icon: Icons.more_horiz_rounded,
                    isSelected: _currentIndex == 4,
                    onTap: () => navigateTo(4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
          size: 24,
        ),
      ),
    );
  }
}
