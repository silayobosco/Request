import 'package:flutter/material.dart';
import '../services/socket_service.dart';

class RequestProvider extends ChangeNotifier {
  final SocketService _socketService = SocketService();

  bool _isConnected = false;
  bool _isBroadcasting = false;

  bool get isConnected => _isConnected;
  bool get isBroadcasting => _isBroadcasting;

  RequestProvider() {
    _initSocket();
  }

  void _initSocket() {
    _socketService.connect(
      onConnect: () {
        _isConnected = true;
        notifyListeners();
      },
      onDisconnect: () {
        _isConnected = false;
        notifyListeners();
      },
      onError: (err) {
        _isConnected = false;
        notifyListeners();
      },
    );
  }

  Future<void> broadcastRequest(String category) async {
    if (!_isConnected) return;
    
    _isBroadcasting = true;
    notifyListeners();

    // Simulate network delay for the micro-animation
    await Future.delayed(const Duration(seconds: 2));

    // TODO: Phase 5 - HTTP POST to backend to trigger the PostGIS search 
    // For now, we simulate success
    print("Broadcasted request for: $category");

    _isBroadcasting = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}
