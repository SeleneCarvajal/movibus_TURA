import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final Connectivity _connectivity = Connectivity();

  /// Verifica si hay conexión en este momento
  static Future<bool> hayConexion() async {
    var status = await _connectivity.checkConnectivity();
    // checkConnectivity() ya devuelve List<ConnectivityResult>
    return status.isNotEmpty && !status.contains(ConnectivityResult.none);
  }

  /// Stream para escuchar cambios de conexión en tiempo real
  static Stream<bool> get conexionStream {
    return _connectivity.onConnectivityChanged.map(
          (List<ConnectivityResult> statuses) =>
      statuses.isNotEmpty && !statuses.contains(ConnectivityResult.none),
    );
  }
}


