class DigiZone {
  final String id;
  final String titulo;
  final String detalle;
  final String fabricante;
  final double costo;
  final int inventario;
  final String categoria;
  final bool disponible;
  final DateTime fechaIngreso;
  final int garantiaMeses;
  final double puntuacion;

  DigiZone({
    required this.id,
    required this.titulo,
    required this.detalle,
    required this.fabricante,
    required this.costo,
    required this.inventario,
    required this.categoria,
    required this.disponible,
    required this.fechaIngreso,
    required this.garantiaMeses,
    required this.puntuacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'detalle': detalle,
      'fabricante': fabricante,
      'costo': costo,
      'inventario': inventario,
      'categoria': categoria,
      'disponible': disponible,
      'fechaIngreso': fechaIngreso.millisecondsSinceEpoch,
      'garantiaMeses': garantiaMeses,
      'puntuacion': puntuacion,
    };
  }

  factory DigiZone.fromMap(Map<dynamic, dynamic> map) {
    return DigiZone(
      id: map['id'] ?? '',
      titulo: map['titulo'] ?? '',
      detalle: map['detalle'] ?? '',
      fabricante: map['fabricante'] ?? '',
      costo: (map['costo'] ?? 0).toDouble(),
      inventario: map['inventario'] ?? 0,
      categoria: map['categoria'] ?? '',
      disponible: map['disponible'] ?? false,
      fechaIngreso: map['fechaIngreso'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['fechaIngreso'])
          : DateTime.now(),
      garantiaMeses: map['garantiaMeses'] ?? 0,
      puntuacion: (map['puntuacion'] ?? 0).toDouble(),
    );
  }
}
