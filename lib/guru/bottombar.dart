import 'package:flutter/material.dart';
import 'dash_guru.dart';
import 'data_siswa.dart';
import 'profil_guru.dart';

// bottombar
class BottombarGuru extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottombarGuru({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      //mengatur menu yang aktif
      currentIndex: selectedIndex,
      onTap: onTap,

      //pengaturan tampilan button
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFFF3F7EF),
      selectedItemColor: const Color(0xFF284F78),
      unselectedItemColor: const Color(0xFF6C879B),
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
      showUnselectedLabels: true,

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.description_outlined),
          label: 'Data',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }
}

// wadah
class NavigasiGuru extends StatefulWidget {
  const NavigasiGuru({super.key});

  @override
  State<NavigasiGuru> createState() => _NavigasiGuruState();
}

class _NavigasiGuruState extends State<NavigasiGuru> {
  int _selectedIndex = 0;

  // pindah tab
  void _pindahTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const DashGuru(),
      const DataAlumniGuru(),
      const ProfilGuruPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottombarGuru(
        selectedIndex: _selectedIndex,
        onTap: _pindahTab,
      ),
    );
  }
}