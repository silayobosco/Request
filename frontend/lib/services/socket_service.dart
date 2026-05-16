import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  late IO.Socket socket;
  final String _serverUrl = 'http://192.168.1.117:3000';

  void connect({
    required Function onConnect,
    required Function onDisconnect,
    required Function(dynamic) onError,
    required Function(dynamic) onNewDemand, // New callback for vendor alerts
  }) {
    socket = IO.io(_serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.connect();

    socket.onConnect((_) {
      print('Connected to Socket Server');
      onConnect();
    });

    socket.onDisconnect((_) {
      print('Disconnected from Socket Server');
      onDisconnect();
    });

    socket.onError((data) => onError(data));
    socket.onConnectError((data) => onError(data));

    // Listen for new demand requests from customers (Vendor side)
    socket.on('new_demand_request', (data) {
      print('New demand received: $data');
      onNewDemand(data);
    });
  }

  /// Tells the server that this socket belongs to a specific vendor
  void identifyAsVendor(String vendorId) {
    socket.emit('register_vendor', vendorId);
  }

  void acceptRequest(String requestId, String vendorId) {
    socket.emit('accept_request', {
      'requestId': requestId,
      'vendorId': vendorId,
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}
