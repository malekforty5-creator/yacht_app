import 'package:flutter/material.dart';
import 'home_page.dart';
import 'yachts_page.dart';
import 'favorites_page.dart';
import 'profile_page.dart';

class BottomNavPage extends StatefulWidget {
  const BottomNavPage({super.key});

  @override
  State<BottomNavPage> createState() => _BottomNavPageState();
}

class _BottomNavPageState extends State<BottomNavPage> {
  int currentIndex = 0;

  // ✔ ترتيب الصفحات الصحيح
  final List<Widget> pages = [
    HomePage(), // 0
    YachtsPage(), // 1
    FavoritesPage(), // 2
    ProfilePage(), // 3
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1F3A),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),

          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: const Color(0xFF0B1F3A),
            elevation: 0,

            currentIndex: currentIndex,

            selectedItemColor: const Color(0xFFD4AF37),
            unselectedItemColor: Colors.white54,

            onTap: (index) {
              setState(() {
                currentIndex = index;
              });
            },

            // ✔ الأزرار بعد حذف البحث
            items: [
              BottomNavigationBarItem(
                icon: buildIcon(Icons.home, 0),
                label: "Home",
              ),

              BottomNavigationBarItem(
                icon: buildIcon(Icons.directions_boat, 1),
                label: "Yachts",
              ),

              BottomNavigationBarItem(
                icon: buildIcon(Icons.favorite, 2),
                label: "Favorites",
              ),

              BottomNavigationBarItem(
                icon: buildIcon(Icons.person, 3),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🎯 تصميم الأيقونة
  Widget buildIcon(IconData icon, int index) {
    bool selected = currentIndex == index;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: selected
          ? const BoxDecoration(
              color: Color(0xFFD4AF37),
              shape: BoxShape.circle,
            )
          : null,
      child: Icon(icon, color: selected ? Colors.black : Colors.white70),
    );
  }
}
