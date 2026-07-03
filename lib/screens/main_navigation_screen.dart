import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'books_screen.dart';
import 'student_home_screen.dart';

import 'manager_dashboard_screen.dart';
import '../services/auth_service.dart';

class MainNavigationScreen extends StatefulWidget {
  final String role;

  const MainNavigationScreen({Key? key, required this.role}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void switchToTab(int index) {
    if (mounted) {
      setState(() => _currentIndex = index);
    }
  }

  late final List<Widget> _studentScreens;
  late final List<Widget> _managerScreens;
  late final List<BottomNavigationBarItem> _studentNavItems;
  late final List<BottomNavigationBarItem> _managerNavItems;

  @override
  void initState() {
    super.initState();

    _studentScreens = [
      StudentHomeScreen(onNavigateToTab: switchToTab),
      const BooksScreen(isInNavigation: true),
      const ProfileScreen(isInNavigation: true),
    ];

    _studentNavItems = const [
      BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Accueil'),
      BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Catalogue'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
    ];

    _managerScreens = const [
      ManagerDashboardScreen(isInNavigation: true),
      BooksScreen(isInNavigation: true),
      ProfileScreen(isInNavigation: true),
    ];

    _managerNavItems = const [
      BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
      BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Catalogue'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.role.toLowerCase() == 'étudiant';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Déconnexion'),
            content: const Text('Voulez-vous vraiment vous déconnecter ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Quitter'),
              ),
            ],
          ),
        );
        if (shouldExit == true && mounted) {
          AuthService().logout();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: isStudent ? _studentScreens : _managerScreens,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              canvasColor: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF161B22),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              items: isStudent ? _studentNavItems : _managerNavItems,
              selectedFontSize: 12,
              unselectedFontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}
