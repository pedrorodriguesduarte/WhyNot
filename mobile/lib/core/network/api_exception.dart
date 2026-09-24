class ApiException implements Exception {
  ApiException({required this.message, required this.code, this.status});

  final String message;
  final String code;
  final int? status;

  bool get isNetwork => code == 'NETWORK';

  @override
  String toString() => message;
}
