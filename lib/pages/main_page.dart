// lib/pages/main_page.dart
import 'package:flutter/material.dart';
import 'package:dini_uygulama/pages/ezan_vakti_page.dart';
import 'package:dini_uygulama/pages/kuran_page.dart';
import 'package:dini_uygulama/pages/hadis_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    EzanVaktiPage(),
    KuranPage(),
    HadisPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.mosque),
            label: 'Ezan Vakti',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Kuran'),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_online),
            label: 'Hadis',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal.shade900,
        unselectedItemColor: Colors.grey.shade600,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
