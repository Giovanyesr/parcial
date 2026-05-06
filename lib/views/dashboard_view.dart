import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/digi_zone_controller.dart';
import '../controllers/eco_fresh_controller.dart';
import '../controllers/credix_controller.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final digiCtrl = Provider.of<DigiZoneController>(context);
    final ecoCtrl = Provider.of<EcoFreshController>(context);
    final credixCtrl = Provider.of<CredixController>(context);

    final totalProductos = digiCtrl.items.length + ecoCtrl.items.length;
    final totalCreditos = credixCtrl.items.length;

    double valorInventario = 0;
    for (var item in digiCtrl.items) {
      valorInventario += item.costo * item.inventario;
    }
    for (var item in ecoCtrl.items) {
      valorInventario += item.costo * item.inventario;
    }

    final creditosVigentes = credixCtrl.items.where((c) => c.situacion == 'vigente').length;
    final creditosAtrasados = credixCtrl.items.where((c) => c.situacion == 'atrasado').length;
    final productosBajoStock = digiCtrl.items.where((p) => p.inventario < 10).length + ecoCtrl.items.where((p) => p.inventario < 10).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          digiCtrl.loadItems();
          ecoCtrl.loadItems();
          credixCtrl.loadItems();
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumen General',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.2,
                      children: [
                        _buildStatCard('Total Productos', totalProductos.toString(), Icons.inventory_2, Colors.blue),
                        _buildStatCard('Total Créditos', totalCreditos.toString(), Icons.account_balance_wallet, Colors.purple),
                        _buildStatCard('Valor Inventario', 'S/ ${valorInventario.toStringAsFixed(2)}', Icons.attach_money, Colors.green),
                        _buildStatCard('Bajo Stock', productosBajoStock.toString(), Icons.warning_amber, Colors.orange),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ExpansionTile(
                title: Text(
                  'Créditos',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                initiallyExpanded: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: _buildStatCard('Vigentes', creditosVigentes.toString(), Icons.check_circle, Colors.green)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatCard('Atrasados', creditosAtrasados.toString(), Icons.error, Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: ExpansionTile(
                title: Text(
                  'Productos por Categoría',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                children: [
                  ..._buildCategoriaStats(digiCtrl.items),
                  ..._buildTipoStats(ecoCtrl.items),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCategoriaStats(List<dynamic> items) {
    final stats = <String, int>{};
    for (var item in items) {
      stats[item.categoria] = (stats[item.categoria] ?? 0) + 1;
    }
    return stats.entries.map((e) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.withOpacity(0.1),
          child: const Icon(Icons.computer, color: Colors.blue),
        ),
        title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: Chip(
          label: Text(e.value.toString()),
          backgroundColor: Colors.blue.withOpacity(0.1),
        ),
      ),
    )).toList();
  }

  List<Widget> _buildTipoStats(List<dynamic> items) {
    final stats = <String, int>{};
    for (var item in items) {
      stats[item.tipo] = (stats[item.tipo] ?? 0) + 1;
    }
    return stats.entries.map((e) => Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withOpacity(0.1),
          child: const Icon(Icons.restaurant, color: Colors.green),
        ),
        title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: Chip(
          label: Text(e.value.toString()),
          backgroundColor: Colors.green.withOpacity(0.1),
        ),
      ),
    )).toList();
  }
}
