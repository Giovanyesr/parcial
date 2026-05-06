import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/credix_controller.dart';
import '../models/credix_model.dart';

class CredixView extends StatefulWidget {
  final CredixController controller;
  const CredixView({super.key, required this.controller});

  @override
  State<CredixView> createState() => _CredixViewState();
}

class _CredixViewState extends State<CredixView> {
  final _formKey = GlobalKey<FormState>();
  final _clienteCtrl = TextEditingController();
  final _documentoCtrl = TextEditingController();
  final _capitalCtrl = TextEditingController();
  final _tasaCtrl = TextEditingController();
  final _cuotasCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();
  final _pagoCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  DateTime _inicio = DateTime.now();
  DateTime _fin = DateTime.now().add(const Duration(days: 30));
  String _situacion = 'vigente';
  bool _incluyeSeguro = false;
  String? _editingId;
  String _searchQuery = '';

  double _pagoMensual = 0;
  final _situaciones = ['vigente', 'pagado', 'atrasado'];

  @override
  void initState() {
    super.initState();
    widget.controller.loadItems();
  }

  List<Credix> get _filteredItems {
    if (_searchQuery.isEmpty) return widget.controller.items;
    return widget.controller.items.where((item) =>
        item.cliente.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        item.documento.contains(_searchQuery) ||
        item.situacion.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  void _calcularPago() {
    if (_capitalCtrl.text.isNotEmpty && _tasaCtrl.text.isNotEmpty && _cuotasCtrl.text.isNotEmpty) {
      setState(() {
        _pagoMensual = widget.controller.calcularPagoMensual(
          double.parse(_capitalCtrl.text),
          double.parse(_tasaCtrl.text),
          int.parse(_cuotasCtrl.text),
        );
      });
    }
  }

  void _clearForm() {
    _clienteCtrl.clear();
    _documentoCtrl.clear();
    _capitalCtrl.clear();
    _tasaCtrl.clear();
    _cuotasCtrl.clear();
    _notasCtrl.clear();
    _pagoCtrl.clear();
    _inicio = DateTime.now();
    _fin = DateTime.now().add(const Duration(days: 30));
    _situacion = 'vigente';
    _incluyeSeguro = false;
    _pagoMensual = 0;
    _editingId = null;
  }

  void _loadForEdit(Credix item) {
    _clienteCtrl.text = item.cliente;
    _documentoCtrl.text = item.documento;
    _capitalCtrl.text = item.capital.toString();
    _tasaCtrl.text = item.tasaInteres.toString();
    _cuotasCtrl.text = item.cuotas.toString();
    _notasCtrl.text = item.notas;
    _situacion = item.situacion;
    _incluyeSeguro = item.incluyeSeguro;
    _inicio = item.inicio;
    _fin = item.fin;
    _pagoMensual = item.pagoMensual;
    _editingId = item.id;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final item = Credix(
      id: _editingId ?? '',
      cliente: _clienteCtrl.text,
      documento: _documentoCtrl.text,
      capital: double.parse(_capitalCtrl.text),
      tasaInteres: double.parse(_tasaCtrl.text),
      cuotas: int.parse(_cuotasCtrl.text),
      pagoMensual: _pagoMensual,
      inicio: _inicio,
      fin: _fin,
      situacion: _situacion,
      incluyeSeguro: _incluyeSeguro,
      notas: _notasCtrl.text,
      historialPagos: _editingId != null
          ? widget.controller.items.firstWhere((e) => e.id == _editingId).historialPagos
          : [],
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
        content: const Text('¿Eliminar este crédito?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirm == true) await widget.controller.delete(id);
  }

  Future<void> _registrarPago(Credix credito) async {
    _pagoCtrl.clear();
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Pago'),
        content: TextField(
          controller: _pagoCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Monto del pago'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, double.tryParse(_pagoCtrl.text)),
            child: const Text('Registrar'),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      final newHistorial = [...credito.historialPagos, result];
      final updated = Credix(
        id: credito.id,
        cliente: credito.cliente,
        documento: credito.documento,
        capital: credito.capital,
        tasaInteres: credito.tasaInteres,
        cuotas: credito.cuotas,
        pagoMensual: credito.pagoMensual,
        inicio: credito.inicio,
        fin: credito.fin,
        situacion: credito.situacion,
        incluyeSeguro: credito.incluyeSeguro,
        notas: credito.notas,
        historialPagos: newHistorial,
      );
      await widget.controller.update(updated);
    }
  }

  Future<void> _selectDate(bool isInicio) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isInicio ? _inicio : _fin,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => isInicio ? _inicio = picked : _fin = picked);
  }

  Color _getSituacionColor(String situacion) {
    switch (situacion) {
      case 'vigente':
        return Colors.blue;
      case 'pagado':
        return Colors.green;
      case 'atrasado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showForm({Credix? item}) {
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
                  controller: _clienteCtrl,
                  decoration: const InputDecoration(labelText: 'Cliente*'),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: _documentoCtrl,
                  decoration: const InputDecoration(labelText: 'Documento* (8 dígitos)'),
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    if (v.length != 8) return 'Debe tener 8 dígitos';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _capitalCtrl,
                  decoration: const InputDecoration(labelText: 'Capital*'),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _calcularPago(),
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    final val = double.tryParse(v);
                    if (val == null || val <= 0) return 'Debe ser un número > 0';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _tasaCtrl,
                  decoration: const InputDecoration(labelText: 'Tasa Interés (%)*'),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _calcularPago(),
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    final val = double.tryParse(v);
                    if (val == null || val < 0) return 'Debe ser un número >= 0';
                    return null;
                  },
                ),
                TextFormField(
                  controller: _cuotasCtrl,
                  decoration: const InputDecoration(labelText: 'Cuotas*'),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _calcularPago(),
                  validator: (v) {
                    if (v!.isEmpty) return 'Requerido';
                    final val = int.tryParse(v);
                    if (val == null || val <= 0) return 'Debe ser un número entero > 0';
                    return null;
                  },
                ),
                if (_pagoMensual > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('Pago mensual: S/ ${_pagoMensual.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ListTile(
                  title: Text('Inicio: ${DateFormat('dd/MM/yyyy').format(_inicio)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(true),
                ),
                ListTile(
                  title: Text('Fin: ${DateFormat('dd/MM/yyyy').format(_fin)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(false),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _situacion,
                  decoration: const InputDecoration(labelText: 'Situación*'),
                  items: _situaciones.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => _situacion = v!),
                ),
                SwitchListTile(
                  title: const Text('Incluye Seguro'),
                  value: _incluyeSeguro,
                  onChanged: (v) => setState(() => _incluyeSeguro = v),
                ),
                TextFormField(
                  controller: _notasCtrl,
                  decoration: const InputDecoration(labelText: 'Notas'),
                  maxLines: 3,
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
        title: const Text('Credix'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar créditos...',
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
          if (widget.controller.items.isEmpty) return const Center(child: Text('No hay créditos'));
          final filtered = _filteredItems;
          if (filtered.isEmpty) return const Center(child: Text('No se encontraron resultados'));
          return ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final item = filtered[i];
              return ExpansionTile(
                leading: Icon(Icons.credit_card, color: _getSituacionColor(item.situacion)),
                title: Text(item.cliente),
                subtitle: Text('S/ ${item.capital.toStringAsFixed(2)} - ${item.situacion}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: _getSituacionColor(item.situacion), borderRadius: BorderRadius.circular(12)),
                      child: Text(item.situacion, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                    IconButton(icon: const Icon(Icons.payment), onPressed: () => _registrarPago(item)),
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(item: item)),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(item.id)),
                  ],
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Documento: ${item.documento}'),
                        Text('Pago mensual: S/ ${item.pagoMensual.toStringAsFixed(2)}'),
                        Text('Cuotas: ${item.cuotas}'),
                        Text('Tasa: ${item.tasaInteres}%'),
                        Text('Incluye seguro: ${item.incluyeSeguro ? "Sí" : "No"}'),
                        Text('Historial de pagos: ${item.historialPagos.length} pagos'),
                        if (item.historialPagos.isNotEmpty)
                          Text('Total pagado: S/ ${item.historialPagos.reduce((a, b) => a + b).toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), child: const Icon(Icons.add)),
    );
  }
}
