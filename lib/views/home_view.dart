import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/digi_zone_controller.dart';
import '../controllers/eco_fresh_controller.dart';
import '../controllers/credix_controller.dart';
import 'digi_zone_view.dart';
import 'eco_fresh_view.dart';
import 'credix_view.dart';
import 'dashboard_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  late final List<Widget> _views;
  final List<String> _titles = ['DigiZone', 'EcoFresh', 'Credix', 'Dashboard'];

  @override
  void initState() {
    super.initState();
    _views = [
      DigiZoneView(controller: Provider.of<DigiZoneController>(context, listen: false)),
      EcoFreshView(controller: Provider.of<EcoFreshController>(context, listen: false)),
      CredixView(controller: Provider.of<CredixController>(context, listen: false)),
      const DashboardView(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh current view
              switch (_currentIndex) {
                case 0:
                  Provider.of<DigiZoneController>(context, listen: false).loadItems();
                  break;
                case 1:
                  Provider.of<EcoFreshController>(context, listen: false).loadItems();
                  break;
                case 2:
                  Provider.of<CredixController>(context, listen: false).loadItems();
                  break;
              }
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _views,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.computer),
            label: 'DigiZone',
            tooltip: 'Gestión de productos tecnológicos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'EcoFresh',
            tooltip: 'Gestión de productos orgánicos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Credix',
            tooltip: 'Gestión de créditos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Dashboard',
            tooltip: 'Estadísticas y resumen',
          ),
        ],
      ),
    );
  }
}
