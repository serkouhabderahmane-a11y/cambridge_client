class Failure {
  bool status = false;
  String message = '';
  Map<String, dynamic>? errors;
  int? statusCode;

  Failure({
    required this.status,
    required this.message,
    this.errors,
    this.statusCode,
  });

  bool get hasValidationErrors => errors != null && errors!.isNotEmpty;

  List<String>? getFieldErrors(String fieldName) {
    if (errors == null) return null;
    final fieldError = errors![fieldName];
    if (fieldError == null) return null;
    if (fieldError is List) {
      return fieldError.cast<String>();
    }
    return [fieldError.toString()];
  }
}