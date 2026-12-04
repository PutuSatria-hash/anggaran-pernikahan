import 'package:flutter/material.dart';

import 'pages/anggaran_page.dart';
import 'pages/beranda_page.dart';
import 'pages/tamu_page.dart';
import 'pages/vendor_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AplikasiAnggaran());
}

/// Akar aplikasi Anggaran Pernikahan.
class AplikasiAnggaran extends StatelessWidget {
  const AplikasiAnggaran({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anggaran Pernikahan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.terang,
      home: const HalamanUtama(),
    );
  }
}

/// Rumah empat tab: Beranda, Anggaran, Vendor, Tamu.
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _indeks = 0;

  void _pindahTab(int indeks) {
    setState(() {
      _indeks = indeks;
    });
  }

  Widget _halamanAktif() {
    switch (_indeks) {
      case 1:
        return const AnggaranPage();
      case 2:
        return const VendorPage();
      case 3:
        return const TamuPage();
      case 0:
      default:
        return BerandaPage(onPindahTab: _pindahTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _halamanAktif(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeks,
        onDestinationSelected: _pindahTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Anggaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Vendor',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Tamu',
          ),
        ],
      ),
    );
  }
}
