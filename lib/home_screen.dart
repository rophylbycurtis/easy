import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:glassmorphic_ui_kit/glassmorphic_ui_kit.dart';
import 'package:iconsax/iconsax.dart';

import 'hometabs/dashboard_tab.dart';
import 'hometabs/bookings_tab.dart';
import 'hometabs/parcels_tab.dart';
import 'hometabs/profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    DashboardTab(),
    BookingsTab(),
    ParcelsTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: BottomBar(
        fit: StackFit.expand,
        barAlignment: Alignment.bottomCenter,
        offset: 20,
        borderRadius: BorderRadius.circular(32),
        width: MediaQuery.of(context).size.width * 0.9,
        hideOnScroll: false,
        showIcon: false,

        // 🔹 Glass bar itself
        child: GlassContainer(
          blur: 12,
          borderRadius: BorderRadius.circular(32),
          opacity: 0.10,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1,
          ),
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFFF7F0).withValues(alpha: 0.55), // warm top
              const Color(0xFFFFF1E8).withValues(alpha: 0.35), // warm bottom
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.grey.shade500,
            elevation: 0,

            selectedItemColor: Colors.red,
            unselectedItemColor: Colors.white,

            iconSize: 24,
            selectedFontSize: 12,
            unselectedFontSize: 12,

            selectedLabelStyle: const TextStyle(height: 1.2),
            unselectedLabelStyle: const TextStyle(height: 1.2),

            items: const [
              BottomNavigationBarItem(
                icon: Icon(Iconsax.home_2),
                activeIcon: Icon(Iconsax.home_2),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.ticket),
                label: 'Bookings',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.box),
                label: 'Parcels',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.user),
                label: 'Profile',
              ),
            ],
          ),
        ),

        // 🔹 Main content
        body: (context, controller) {
          return IndexedStack(
            index: _currentIndex,
            children: _tabs,
          );
        },
      ),
    );
  }
}
