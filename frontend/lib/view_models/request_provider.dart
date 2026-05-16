import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../services/socket_service.dart';
import '../services/location_service.dart';

class RequestState {
  final bool isConnected;
  final bool isBroadcasting;
  final String? lastMessage;

  RequestState({
    required this.isConnected, 
    required this.isBroadcasting,
    this.lastMessage,
  });

  RequestState copyWith({
    bool? isConnected, 
    bool? isBroadcasting,
    String? lastMessage,
  }) {
    return RequestState(
      isConnected: isConnected ?? this.isConnected,
      isBroadcasting: isBroadcasting ?? this.isBroadcasting,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}

class RequestNotifier extends StateNotifier<RequestState> {
  final SocketService _socketService = SocketService();
  final LocationService _locationService = LocationService();
  
  // Base URL for the backend
  final String _baseUrl = 'http://192.168.1.117:3000';

  RequestNotifier() : super(RequestState(isConnected: false, isBroadcasting: false)) {
    _initSocket();
  }

  void _initSocket() {
    _socketService.connect(
      onConnect: () {
        state = state.copyWith(isConnected: true);
      },
      onDisconnect: () {
        state = state.copyWith(isConnected: false);
      },
      onError: (err) {
        state = state.copyWith(isConnected: false);
      },
    );
  }

  Future<void> broadcastRequest(String category) async {
    if (!state.isConnected) {
      state = state.copyWith(lastMessage: "Not connected to server");
      return;
    }
    
    state = state.copyWith(isBroadcasting: true, lastMessage: "Locating you...");

    try {
      // 1. Get Real GPS Coordinates
      final position = await _locationService.getCurrentLocation();
      
      state = state.copyWith(lastMessage: "Broadcasting demand...");

      // 2. Make Real HTTP POST Request to Backend
      final response = await http.post(
        Uri.parse('$_baseUrl/api/requests'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'customerId': 'customer_123', // Hardcoded for now
          'longitude': position.longitude,
          'latitude': position.latitude,
          'category': category,
          'radiusInMeters': 5000,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final count = data['vendorsNotifiedCount'];
        state = state.copyWith(
          isBroadcasting: false,
          lastMessage: "Request sent! $count vendors notified nearby.",
        );
      } else {
        final errorData = jsonDecode(response.body);
        state = state.copyWith(
          isBroadcasting: false,
          lastMessage: errorData['message'] ?? "No vendors found in your area.",
        );
      }
    } catch (e) {
      print("Error during broadcast: $e");
      state = state.copyWith(
        isBroadcasting: false, 
        lastMessage: "Error: ${e.toString()}",
      );
    }
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}

final requestProvider = StateNotifierProvider<RequestNotifier, RequestState>((ref) {
  return RequestNotifier();
});
