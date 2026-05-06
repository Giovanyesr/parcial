import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/eco_fresh_controller.dart';
import '../models/eco_fresh_model.dart';

class EcoFreshView extends StatefulWidget {
  final EcoFreshController controller;
  const EcoFreshView({super.key, required this.controller});

  @override
  State<EcoFreshView> createState() => _EcoFreshViewState();
}

class _EcoFreshViewState extends State<EcoFreshView> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _detalleCtrl = TextEditingController();
  final _costoCtrl = TextEditingController();
  final _pesoCtrl = TextEditingController();
  final _procedenciaCtrl = TextEditingController();
  final _distribuidorCtrl = TextEditingController();
  final _inventarioCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  String _tipo = 'fruta';
  bool _esNatural = true;
  DateTime _fechaProduccion = DateTime.now();
  String? _editingId;
  String _searchQuery = '';

  final _tipos = ['fruta', 'vegetal', 'infusión'];

  @override
  void initState() {
    super.initState();
    widget.controller.loadItems();
  }

  void _clearForm() {
    _tituloCtrl.clear();
    _detalleCtrl.clear();
    _costoCtrl.clear();
    _pesoCtrl.clear();
    _procedenciaCtrl.clear();
    _distribuidorCtrl.clear();
    _inventarioCtrl.clear();
    _tipo = 'fruta';
    _esNatural = true;
    _fechaProduccion = DateTime.now();
    _editingId = null;
  }

  List<EcoFresh> get _filteredItems {
    if (_searchQuery.isEmpty) return widget.controller.items;
    return widget.controller.items.where((item) =>
        item.titulo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        item.tipo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        item.lugarProcedencia.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  void _loadForEdit(EcoFresh item) {
    _tituloCtrl.text = item.titulo;
    _detalleCtrl.text = item.detalle;
    _costoCtrl.text = item.costo.toString();
    _pesoCtrl.text = item.peso.toString();
    _procedenciaCtrl.text = item.lugarProcedencia;
    _distribuidorCtrl.text = item.distribuidor;
    _inventarioCtrl.text = item.inventario.toString();
    _tipo = item.tipo;
    _esNatural = item.esNatural;
    _fechaProduccion = item.fechaProduccion;
    _editingId = item.id;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final item = EcoFresh(
      id: _editingId ?? '',
      titulo: _tituloCtrl.text,
      detalle: _detalleCtrl.text,
      tipo: _tipo,
      costo: double.parse(_costoCtrl.text),
      peso: double.parse(_pesoCtrl.text),
      lugarProcedencia: _procedenciaCtrl.text,
      fechaProduccion: _fechaProduccion,
      esNatural: _esNatural,
      distribuidor: _distribuidorCtrl.text,
      inventario: int.parse(_inventarioCtrl.text),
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
      initialDate: _fechaProduccion,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _fechaProduccion = picked);
  }

  void _showForm({EcoFresh? item}) {
    if (item != null) _loadForEdit(item);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _tituloCtrl,
                  decoration: const InputDecoration(labelText: 'Título*'),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: _detalleCtrl,
                  decoration: const InputDecoration(labelText: 'Detalle'),
                  maxLines: 3,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _tipo,
                  decoration: const InputDecoration(labelText: 'Tipo*'),
                  items: _tipos.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setState(() => _tipo = v!),
                ),
                TextFormField(
                  controller: _costoCtrl,
                  decoration: const InputDecoration(labelText: 'Costo*'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    final val = double.tryParse(v);
                    if (val == null || val <= 0) return 'Debe ser un número > 0';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _pesoCtrl,
                  decoration: const InputDecoration(labelText: 'Peso*'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    final val = double.tryParse(v);
                    if (val == null || val <= 0) return 'Debe ser un número > 0';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _procedenciaCtrl,
                  decoration: const InputDecoration(labelText: 'Procedencia*'),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: _distribuidorCtrl,
                  decoration: const InputDecoration(labelText: 'Distribuidor*'),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: _inventarioCtrl,
                  decoration: const InputDecoration(labelText: 'Inventario*'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    final val = int.tryParse(v);
                    if (val == null || val < 0) return 'Debe ser un número entero >= 0';
                    return null;
                  },
                ),
                SwitchListTile(
                  title: const Text('Es Natural'),
                  value: _esNatural,
                  onChanged: (v) => setState(() => _esNatural = v),
                ),
                ListTile(
                  title: Text('Fecha: ${DateFormat('dd/MM/yyyy').format(_fechaProduccion)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _selectDate,
                ),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _save, child: Text(_editingId != null ? 'Actualizar' : 'Guardar')),
              ],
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
        title: const Text('EcoFresh'),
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
              return ListTile(
                leading: Icon(item.esNatural ? Icons.eco : Icons.cancel, color: item.esNatural ? Colors.green : Colors.orange),
                title: Text(item.titulo),
                subtitle: Text('${item.tipo} - S/ ${item.costo.toStringAsFixed(2)} - ${item.lugarProcedencia}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Stock: ${item.inventario}'),
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(item: item)),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(item.id)),
                  ],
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
