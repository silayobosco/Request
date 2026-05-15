import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  late IO.Socket socket;
  
  // Replace with the physical machine IP
  final String _serverUrl = 'http://192.168.1.117:3000';

  void connect({
    required Function onConnect,
    required Function onDisconnect,
    required Function(dynamic) onError,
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

    socket.onError((data) {
      print('Socket Error: $data');
      onError(data);
    });

    socket.onConnectError((data) {
      print('Connect Error: $data');
      onError(data);
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}
