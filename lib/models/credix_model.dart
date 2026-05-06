class Credix {
  final String id;
  final String cliente;
  final String documento;
  final double capital;
  final double tasaInteres;
  final int cuotas;
  final double pagoMensual;
  final DateTime inicio;
  final DateTime fin;
  final String situacion;
  final bool incluyeSeguro;
  final String notas;
  final List<double> historialPagos;

  Credix({
    required this.id,
    required this.cliente,
    required this.documento,
    required this.capital,
    required this.tasaInteres,
    required this.cuotas,
    required this.pagoMensual,
    required this.inicio,
    required this.fin,
    required this.situacion,
    required this.incluyeSeguro,
    required this.notas,
    required this.historialPagos,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente': cliente,
      'documento': documento,
      'capital': capital,
      'tasaInteres': tasaInteres,
      'cuotas': cuotas,
      'pagoMensual': pagoMensual,
      'inicio': inicio.millisecondsSinceEpoch,
      'fin': fin.millisecondsSinceEpoch,
      'situacion': situacion,
      'incluyeSeguro': incluyeSeguro,
      'notas': notas,
      'historialPagos': historialPagos,
    };
  }

  factory Credix.fromMap(Map<dynamic, dynamic> map) {
    return Credix(
      id: map['id'] ?? '',
      cliente: map['cliente'] ?? '',
      documento: map['documento'] ?? '',
      capital: (map['capital'] ?? 0).toDouble(),
      tasaInteres: (map['tasaInteres'] ?? 0).toDouble(),
      cuotas: map['cuotas'] ?? 0,
      pagoMensual: (map['pagoMensual'] ?? 0).toDouble(),
      inicio: map['inicio'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['inicio'])
          : DateTime.now(),
      fin: map['fin'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['fin'])
          : DateTime.now().add(const Duration(days: 30)),
      situacion: map['situacion'] ?? 'vigente',
      incluyeSeguro: map['incluyeSeguro'] ?? false,
      notas: map['notas'] ?? '',
      historialPagos: map['historialPagos'] != null
          ? List<double>.from((map['historialPagos'] as List).map((e) => (e as num).toDouble()))
          : [],
    );
  }

  double calcularPagoMensual() {
    if (cuotas <= 0) return 0;
    double tasaMensual = tasaInteres / 100 / 12;
    if (tasaMensual == 0) return capital / cuotas;
    double factor = 1 + tasaMensual;
    double factorCuotas = 1;
    for (int i = 0; i < cuotas; i++) {
      factorCuotas *= factor;
    }
    return capital * tasaMensual * factorCuotas / (factorCuotas - 1);
  }
}
