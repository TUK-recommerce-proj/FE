import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../chat/chat_screens.dart';
import '../my/my_page_screen.dart';
import '../write/write_post_screen.dart';
import 'home_feed_screen.dart';

/// 하단 4개 탭 메인 셸 (홈 · 등록 · 채팅 · 마이)
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeFeedScreen(onJumpToWrite: () => setState(() => _tabIndex = 1)),
      WritePostScreen(onSubmitted: () => setState(() => _tabIndex = 0)),
      const ChatListScreen(),
      MyPageScreen(onJumpToMentoringWrite: () => setState(() => _tabIndex = 1)),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: UeColors.white,
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '홈'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined), selectedIcon: Icon(Icons.add_box), label: '등록'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: '채팅'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '마이'),
        ],
      ),
    );
  }
}
