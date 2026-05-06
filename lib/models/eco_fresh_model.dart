class EcoFresh {
  final String id;
  final String titulo;
  final String detalle;
  final String tipo;
  final double costo;
  final double peso;
  final String lugarProcedencia;
  final DateTime fechaProduccion;
  final bool esNatural;
  final String distribuidor;
  final int inventario;

  EcoFresh({
    required this.id,
    required this.titulo,
    required this.detalle,
    required this.tipo,
    required this.costo,
    required this.peso,
    required this.lugarProcedencia,
    required this.fechaProduccion,
    required this.esNatural,
    required this.distribuidor,
    required this.inventario,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'detalle': detalle,
      'tipo': tipo,
      'costo': costo,
      'peso': peso,
      'lugarProcedencia': lugarProcedencia,
      'fechaProduccion': fechaProduccion.millisecondsSinceEpoch,
      'esNatural': esNatural,
      'distribuidor': distribuidor,
      'inventario': inventario,
    };
  }

  factory EcoFresh.fromMap(Map<dynamic, dynamic> map) {
    return EcoFresh(
      id: map['id'] ?? '',
      titulo: map['titulo'] ?? '',
      detalle: map['detalle'] ?? '',
      tipo: map['tipo'] ?? '',
      costo: (map['costo'] ?? 0).toDouble(),
      peso: (map['peso'] ?? 0).toDouble(),
      lugarProcedencia: map['lugarProcedencia'] ?? '',
      fechaProduccion: map['fechaProduccion'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['fechaProduccion'])
          : DateTime.now(),
      esNatural: map['esNatural'] ?? false,
      distribuidor: map['distribuidor'] ?? '',
      inventario: map['inventario'] ?? 0,
    );
  }
}
