import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controllers/audit_controller.dart';
import '../models/audit_log_model.dart';

class AuditView extends StatefulWidget {
  final AuditController controller;
  const AuditView({super.key, required this.controller});

  @override
  State<AuditView> createState() => _AuditViewState();
}

class _AuditViewState extends State<AuditView> {
  String? _moduloSeleccionado;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial y Auditoría'),
        elevation: 0,
        actions: [
          if (widget.controller.filtroModulo != null ||
              widget.controller.filtroItemId != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                widget.controller.limpiarFiltros();
                setState(() => _moduloSeleccionado = null);
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filtros',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _moduloSeleccionado,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por Módulo',
                    prefixIcon: Icon(Icons.filter_list),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todos'),
                    ),
                    const DropdownMenuItem(
                      value: 'digi_zone',
                      child: Text('DigiZone'),
                    ),
                    const DropdownMenuItem(
                      value: 'eco_fresh',
                      child: Text('EcoFresh'),
                    ),
                    const DropdownMenuItem(
                      value: 'credix',
                      child: Text('Credix'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _moduloSeleccionado = value);
                    widget.controller.setFiltroModulo(value);
                  },
                ),
              ],
            ),
          ),
          // Lista de cambios
          Expanded(
            child: StreamBuilder<List<AuditLog>>(
              stream: widget.controller.obtenerHistorial(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No hay cambios registrados'),
                  );
                }

                final logs = snapshot.data!;
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ExpansionTile(
                        leading: _buildIconoAccion(log.accion),
                        title: Text(
                          log.itemNombre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${log.accionColor} • ${log.modulo}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              DateFormat('dd/MM/yyyy HH:mm:ss')
                                  .format(log.timestamp),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Detalles',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(log.detalles),
                                if (log.cambios.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    'Cambios',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  ..._buildCambios(log.cambios),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconoAccion(String accion) {
    switch (accion) {
      case 'CREATE':
        return CircleAvatar(
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          child: const Icon(Icons.add, color: Colors.green),
        );
      case 'UPDATE':
        return CircleAvatar(
          backgroundColor: Colors.blue.withValues(alpha: 0.1),
          child: const Icon(Icons.edit, color: Colors.blue),
        );
      case 'DELETE':
        return CircleAvatar(
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          child: const Icon(Icons.delete, color: Colors.red),
        );
      default:
        return const CircleAvatar(child: Icon(Icons.info));
    }
  }

  List<Widget> _buildCambios(Map<String, dynamic> cambios) {
    return cambios.entries.map((entry) {
      final campo = entry.key;
      final cambio = entry.value;

      if (cambio is Map) {
        final anterior = cambio['anterior'];
        final nuevo = cambio['nuevo'];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  campo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Anterior:',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            anterior.toString(),
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nuevo:',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            nuevo.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    }).toList();
  }
}
