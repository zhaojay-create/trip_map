abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = '服务器错误']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = '网络连接失败']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = '缓存错误']);
}
