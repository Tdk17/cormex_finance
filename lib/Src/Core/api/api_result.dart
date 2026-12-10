sealed class ApiResult<T> {
  const ApiResult();
}

class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data, {this.correlationId});
  final T data;
  final String? correlationId;
}

class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.code, this.message, {this.correlationId});
  final String code;
  final String message;
  final String? correlationId;
}
