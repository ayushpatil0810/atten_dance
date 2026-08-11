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
    final navBg = isDark ? AppTheme.background : AppTheme.lightBackground;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    final pages = [
      const DashboardPage(),
      LoggingPage(initialDate: _logPageDate),
      CalendarPage(onDateSelected: (date) => navigateToLog(date: date)),
      const InsightsPage(),
      const MorePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(top: BorderSide(color: borderColor, width: 0.5)),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: _currentIndex,
          selectedItemColor: AppTheme.primaryAccent,
          unselectedItemColor: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecond,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          onTap: (i) {
            if (_currentIndex != i) {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = i);
            }
          },
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.edit_calendar_rounded), label: 'Log'),
            BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month_rounded), label: 'Calendar'),
            BottomNavigationBarItem(
                icon: Icon(Icons.insights_rounded), label: 'Insights'),
            BottomNavigationBarItem(
                icon: Icon(Icons.more_horiz_rounded), label: 'More'),
          ],
        ),
      ),
    );
  }
}
