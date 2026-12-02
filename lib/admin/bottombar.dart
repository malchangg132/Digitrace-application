
import 'package:flutter/material.dart';
import 'dash_admin.dart';
import 'data_alumni.dart';
import 'data_guru.dart';
import 'profil_admin.dart';
import 'buat_akun.dart';
import 'laporan.dart';

class Bottombar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const Bottombar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  _BottombarState createState() => _BottombarState();
}

class _BottombarState extends State<Bottombar> {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: widget.selectedIndex,
      onTap: widget.onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF28527A),
      unselectedItemColor: const Color.fromARGB(255, 169, 172, 173),
      showUnselectedLabels: true,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.dataset),
          label: 'Data',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'Laporan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_add_alt_1),
          label: 'Buat Akun',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    );
  }
}

class NavigasiAdmin extends StatefulWidget {
  const NavigasiAdmin({super.key});

  @override
  State<NavigasiAdmin> createState() => _NavigasiAdminState();
}

class _NavigasiAdminState extends State<NavigasiAdmin> {
  int _selectedIndex = 0;
  String _filterAlumni = 'Semua';

  bool _tampilkanDataGuru = false;

  List<Widget> get _pages => [
    DashAdmin(
      onBukaDataAlumni: (filter) {
        setState(() {
          _filterAlumni = filter;
          _tampilkanDataGuru = false;
          _selectedIndex = 1;
        });
      },
      onBukaDataGuru: () {
        setState(() {
          _tampilkanDataGuru = true;
        });
      },
    ),

    DataAlumni(
      key: ValueKey(_filterAlumni),
      initialFilter: _filterAlumni,
      onBack: () {
        setState(() {
          _selectedIndex = 0;
        });
      },
    ),

    const Laporan(),
    const BuatAkunScreen(),
    const ProfilAdmin(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tampilkanDataGuru
          ? DataGuru(
              onBack: () {
                setState(() {
                  _tampilkanDataGuru = false;
                  _selectedIndex = 0;
                });
              },
            )
          : _pages[_selectedIndex],

      bottomNavigationBar: Bottombar(
        selectedIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            _tampilkanDataGuru = false;
          });
        },
      ),
    );
  }
}
