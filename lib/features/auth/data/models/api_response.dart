class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors = const {},
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? value) fromData,
  ) => ApiResponse(
    success: json['success'] == true,
    message: json['message'] as String? ?? '',
    data: json['data'] == null ? null : fromData(json['data']),
    errors: _errors(json['errors']),
  );

  final bool success;
  final String message;
  final T? data;
  final Map<String, List<String>> errors;

  static Map<String, List<String>> _errors(Object? value) {
    if (value is! Map) return const {};
    return value.map(
      (key, errors) => MapEntry(
        key.toString(),
        errors is List
            ? errors.whereType<String>().toList(growable: false)
            : <String>[],
      ),
    );
  }
}
