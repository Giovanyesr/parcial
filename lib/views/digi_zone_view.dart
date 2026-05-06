import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/digi_zone_controller.dart';
import '../models/digi_zone_model.dart';

class DigiZoneView extends StatefulWidget {
  final DigiZoneController controller;
  const DigiZoneView({super.key, required this.controller});

  @override
  State<DigiZoneView> createState() => _DigiZoneViewState();
}

class _DigiZoneViewState extends State<DigiZoneView> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _detalleCtrl = TextEditingController();
  final _fabricanteCtrl = TextEditingController();
  final _costoCtrl = TextEditingController();
  final _inventarioCtrl = TextEditingController();
  final _garantiaCtrl = TextEditingController();
  final _puntuacionCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  String _categoria = 'periférico';
  bool _disponible = true;
  DateTime _fechaIngreso = DateTime.now();
  String? _editingId;
  String _searchQuery = '';

  final _categorias = ['periférico', 'equipo', 'hardware'];

  @override
  void initState() {
    super.initState();
    widget.controller.loadItems();
  }

  void _clearForm() {
    _tituloCtrl.clear();
    _detalleCtrl.clear();
    _fabricanteCtrl.clear();
    _costoCtrl.clear();
    _inventarioCtrl.clear();
    _garantiaCtrl.clear();
    _puntuacionCtrl.clear();
    _categoria = 'periférico';
    _disponible = true;
    _fechaIngreso = DateTime.now();
    _editingId = null;
  }

  List<DigiZone> get _filteredItems {
    if (_searchQuery.isEmpty) return widget.controller.items;
    return widget.controller.items.where((item) =>
        item.titulo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        item.fabricante.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        item.categoria.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  void _loadForEdit(DigiZone item) {
    _tituloCtrl.text = item.titulo;
    _detalleCtrl.text = item.detalle;
    _fabricanteCtrl.text = item.fabricante;
    _costoCtrl.text = item.costo.toString();
    _inventarioCtrl.text = item.inventario.toString();
    _garantiaCtrl.text = item.garantiaMeses.toString();
    _puntuacionCtrl.text = item.puntuacion.toString();
    _categoria = item.categoria;
    _disponible = item.disponible;
    _fechaIngreso = item.fechaIngreso;
    _editingId = item.id;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final item = DigiZone(
      id: _editingId ?? '',
      titulo: _tituloCtrl.text,
      detalle: _detalleCtrl.text,
      fabricante: _fabricanteCtrl.text,
      costo: double.parse(_costoCtrl.text),
      inventario: int.parse(_inventarioCtrl.text),
      categoria: _categoria,
      disponible: _disponible,
      fechaIngreso: _fechaIngreso,
      garantiaMeses: _garantiaCtrl.text.isEmpty ? 0 : (int.tryParse(_garantiaCtrl.text) ?? 0),
      puntuacion: _puntuacionCtrl.text.isEmpty ? 0.0 : (double.tryParse(_puntuacionCtrl.text) ?? 0.0),
    );
    if (_editingId != null) {
      await widget.controller.update(item);
    } else {
      await widget.controller.create(item);
    }
    _clearForm();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Eliminar este producto?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirm == true) await widget.controller.delete(id);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaIngreso,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _fechaIngreso = picked);
  }

  void _showForm({DigiZone? item}) {
    if (item != null) _loadForEdit(item);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _editingId != null ? 'Editar Producto' : 'Nuevo Producto',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _tituloCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Título*',
                              prefixIcon: Icon(Icons.title),
                            ),
                            validator: (v) => v!.isEmpty ? 'Requerido' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _detalleCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Detalle',
                              prefixIcon: Icon(Icons.description),
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _fabricanteCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Fabricante',
                              prefixIcon: Icon(Icons.business),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _categoria,
                            decoration: const InputDecoration(
                              labelText: 'Categoría*',
                              prefixIcon: Icon(Icons.category),
                            ),
                            items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (v) => setState(() => _categoria = v!),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _costoCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Costo*',
                                    prefixIcon: Icon(Icons.attach_money),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v!.isEmpty) return 'Requerido';
                                    final val = double.tryParse(v);
                                    if (val == null || val <= 0) return 'Debe ser un número > 0';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _inventarioCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Inventario*',
                                    prefixIcon: Icon(Icons.inventory),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v!.isEmpty) return 'Requerido';
                                    final val = int.tryParse(v);
                                    if (val == null || val < 0) return 'Debe ser un número entero >= 0';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ListTile(
                            title: Text('Fecha: ${DateFormat('dd/MM/yyyy').format(_fechaIngreso)}'),
                            trailing: const Icon(Icons.calendar_today),
                            onTap: _selectDate,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _garantiaCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Garantía (meses)',
                                    prefixIcon: Icon(Icons.security),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v!.isNotEmpty) {
                                      final val = int.tryParse(v);
                                      if (val == null || val < 0) return 'Debe ser un número entero >= 0';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _puntuacionCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Puntuación (0-5)',
                                    prefixIcon: Icon(Icons.star),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v!.isNotEmpty) {
                                      final val = double.tryParse(v);
                                      if (val == null || val < 0 || val > 5) return 'Debe ser un número entre 0 y 5';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            title: const Text('Disponible'),
                            value: _disponible,
                            onChanged: (v) => setState(() => _disponible = v),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _save,
                    icon: Icon(_editingId != null ? Icons.update : Icons.save),
                    label: Text(_editingId != null ? 'Actualizar' : 'Guardar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(_clearForm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DigiZone'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          if (widget.controller.items.isEmpty) return const Center(child: Text('No hay productos'));
          final filtered = _filteredItems;
          if (filtered.isEmpty) return const Center(child: Text('No se encontraron resultados'));
          return ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final item = filtered[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: item.disponible ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    child: Icon(
                      item.disponible ? Icons.check_circle : Icons.cancel,
                      color: item.disponible ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(
                    item.titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item.fabricante} • ${item.categoria}'),
                      Text('S/ ${item.costo.toStringAsFixed(2)} • Stock: ${item.inventario}'),
                      if (item.garantiaMeses > 0) Text('Garantía: ${item.garantiaMeses} meses'),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _showForm(item: item);
                      if (value == 'delete') _delete(item.id);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Editar')),
                      const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
                  onTap: () => _showForm(item: item),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), child: const Icon(Icons.add)),
    );
  }
}
