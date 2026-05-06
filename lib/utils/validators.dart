class Validators {
  static String? required(String? value, String fieldName) {
    if (value == null || value.isEmpty) return '$fieldName es requerido';
    return null;
  }

  static String? positiveNumber(String? value, String fieldName) {
    if (value == null || value.isEmpty) return '$fieldName es requerido';
    final num = double.tryParse(value);
    if (num == null) return 'Ingrese un número válido';
    if (num <= 0) return '$fieldName debe ser mayor a 0';
    return null;
  }

  static String? nonNegativeInt(String? value, String fieldName) {
    if (value == null || value.isEmpty) return '$fieldName es requerido';
    final num = int.tryParse(value);
    if (num == null) return 'Ingrese un número entero válido';
    if (num < 0) return '$fieldName no puede ser negativo';
    return null;
  }

  static String? documento(String? value) {
    if (value == null || value.isEmpty) return 'Documento es requerido';
    if (value.length != 8) return 'Debe tener 8 dígitos';
    return null;
  }

  static String? puntuacion(String? value) {
    if (value == null || value.isEmpty) return null;
    final num = double.tryParse(value);
    if (num == null) return 'Ingrese un número válido';
    if (num < 0 || num > 5) return 'Debe estar entre 0 y 5';
    return null;
  }
}
