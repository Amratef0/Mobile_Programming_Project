import 'package:flutter/material.dart';

import 'books_screen.dart';
import 'categories_screen.dart';
import 'loans_screen.dart';
import 'members_screen.dart';

/// Holds the Bottom Navigation Bar and the 4 main screens
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  // The 4 main screens. A screen reloads its data when it is selected.
  final List<Widget> _pages = const [
    BooksScreen(),
    CategoriesScreen(),
    MembersScreen(),
    LoansScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Back button: if we are not on the first tab, go to the first tab
    // instead of closing the app.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        body: _pages[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Books'),
            NavigationDestination(icon: Icon(Icons.category), label: 'Categories'),
            NavigationDestination(icon: Icon(Icons.people), label: 'Members'),
            NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Loans'),
          ],
        ),
      ),
    );
  }
}
