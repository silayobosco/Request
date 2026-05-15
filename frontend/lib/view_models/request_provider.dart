import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/socket_service.dart';

class RequestState {
  final bool isConnected;
  final bool isBroadcasting;

  RequestState({required this.isConnected, required this.isBroadcasting});

  RequestState copyWith({bool? isConnected, bool? isBroadcasting}) {
    return RequestState(
      isConnected: isConnected ?? this.isConnected,
      isBroadcasting: isBroadcasting ?? this.isBroadcasting,
    );
  }
}

class RequestNotifier extends StateNotifier<RequestState> {
  final SocketService _socketService = SocketService();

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
    if (!state.isConnected) return;
    
    state = state.copyWith(isBroadcasting: true);

    // Simulate network delay for the micro-animation
    await Future.delayed(const Duration(seconds: 2));
    print("Broadcasted request for: $category");

    state = state.copyWith(isBroadcasting: false);
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}

// Expose the provider globally
final requestProvider = StateNotifierProvider<RequestNotifier, RequestState>((ref) {
  return RequestNotifier();
});
