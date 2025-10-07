import 'package:ezy_mart/views/screens/nav_screens/account_screen.dart';
import 'package:ezy_mart/views/screens/nav_screens/cart_screen.dart';
import 'package:ezy_mart/views/screens/nav_screens/favourite_screen.dart';
import 'package:ezy_mart/views/screens/nav_screens/home_screen.dart';
import 'package:ezy_mart/views/screens/nav_screens/about_us_screen.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _pageIndex = 0;
  final List<Widget> _pages = [
    HomeScreen(),
    FavouriteScreen(),
    StoresScreen(),
    CartScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        selectedItemColor: isDarkMode ? const Color(0xFFBB86FC) : Colors.purple,
        unselectedItemColor: isDarkMode ? Colors.grey[600] : Colors.grey,
        currentIndex: _pageIndex,
        onTap: (value) {
          setState(() {
            _pageIndex = value;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: ColorFiltered(
              colorFilter: ColorFilter.mode(
                _pageIndex == 0
                    ? (isDarkMode ? const Color(0xFFBB86FC) : Colors.purple)
                    : (isDarkMode ? Colors.grey[600]! : Colors.grey),
                BlendMode.srcIn,
              ),
              child: Image.asset('assets/icons/home-button.png', width: 25),
            ),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: ColorFiltered(
              colorFilter: ColorFilter.mode(
                _pageIndex == 1
                    ? (isDarkMode ? const Color(0xFFBB86FC) : Colors.purple)
                    : (isDarkMode ? Colors.grey[600]! : Colors.grey),
                BlendMode.srcIn,
              ),
              child: Image.asset('assets/icons/favourite.png', width: 25),
            ),
            label: "Favorite",
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.info_outline,
              size: 25,
              color: _pageIndex == 2
                  ? (isDarkMode ? const Color(0xFFBB86FC) : Colors.purple)
                  : (isDarkMode ? Colors.grey[600] : Colors.grey),
            ),
            label: "About Us",
          ),
          BottomNavigationBarItem(
            icon: ColorFiltered(
              colorFilter: ColorFilter.mode(
                _pageIndex == 3
                    ? (isDarkMode ? const Color(0xFFBB86FC) : Colors.purple)
                    : (isDarkMode ? Colors.grey[600]! : Colors.grey),
                BlendMode.srcIn,
              ),
              child: Image.asset('assets/icons/shopping-cart.png', width: 25),
            ),
            label: "Cart",
          ),
          BottomNavigationBarItem(
            icon: ColorFiltered(
              colorFilter: ColorFilter.mode(
                _pageIndex == 4
                    ? (isDarkMode ? const Color(0xFFBB86FC) : Colors.purple)
                    : (isDarkMode ? Colors.grey[600]! : Colors.grey),
                BlendMode.srcIn,
              ),
              child: Image.asset('assets/icons/user (1).png', width: 25),
            ),
            label: "Account",
          ),
        ],
      ),
      body: _pages[_pageIndex],
    );
  }
}
