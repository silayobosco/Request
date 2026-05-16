import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../services/socket_service.dart';
import '../services/location_service.dart';

class RequestState {
  final bool isConnected;
  final bool isBroadcasting;
  final bool isVendorMode;
  final bool isOnline; // For Vendor
  final String? selectedCategory;
  final String? requestDetails;
  final String? lastMessage;
  final List<dynamic> incomingRequests; 

  RequestState({
    required this.isConnected, 
    required this.isBroadcasting,
    required this.isVendorMode,
    required this.isOnline,
    this.selectedCategory,
    this.requestDetails,
    this.lastMessage,
    required this.incomingRequests,
  });

  RequestState copyWith({
    bool? isConnected, 
    bool? isBroadcasting,
    bool? isVendorMode,
    bool? isOnline,
    String? selectedCategory,
    String? requestDetails,
    String? lastMessage,
    List<dynamic>? incomingRequests,
  }) {
    return RequestState(
      isConnected: isConnected ?? this.isConnected,
      isBroadcasting: isBroadcasting ?? this.isBroadcasting,
      isVendorMode: isVendorMode ?? this.isVendorMode,
      isOnline: isOnline ?? this.isOnline,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      requestDetails: requestDetails ?? this.requestDetails,
      lastMessage: lastMessage ?? this.lastMessage,
      incomingRequests: incomingRequests ?? this.incomingRequests,
    );
  }
}

class RequestNotifier extends StateNotifier<RequestState> {
  final SocketService _socketService = SocketService();
  final LocationService _locationService = LocationService();
  final String _baseUrl = 'http://192.168.1.117:3000';

  RequestNotifier() : super(RequestState(
    isConnected: false, 
    isBroadcasting: false, 
    isVendorMode: false,
    isOnline: false,
    incomingRequests: [],
  )) {
    _initSocket();
  }

  void _initSocket() {
    _socketService.connect(
      onConnect: () {
        state = state.copyWith(isConnected: true);
        if (state.isVendorMode && state.isOnline) {
          _identifyAsVendor();
        }
      },
      onDisconnect: () {
        state = state.copyWith(isConnected: false, isOnline: false);
      },
      onError: (err) {
        state = state.copyWith(isConnected: false);
      },
      onNewDemand: (data) {
        // Add to incoming requests list
        state = state.copyWith(
          incomingRequests: [data, ...state.incomingRequests],
        );
      },
    );
  }

  void toggleMode() {
    state = state.copyWith(isVendorMode: !state.isVendorMode);
  }

  void toggleOnline() {
    if (!state.isConnected) return;
    
    final newStatus = !state.isOnline;
    state = state.copyWith(isOnline: newStatus);

    if (newStatus) {
      _identifyAsVendor();
    }
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setDetails(String details) {
    state = state.copyWith(requestDetails: details);
  }

  void resetRequest() {
    state = state.copyWith(
      selectedCategory: null,
      requestDetails: null,
      isBroadcasting: false,
      lastMessage: null,
    );
  }

  void _identifyAsVendor() {
    // Identify as 'Makumbusho Gas Point' from our database
    _socketService.identifyAsVendor('5e4fcc6b-b907-4cf1-820e-f33e28f2d47e'); 
  }

  void acceptDemand(String requestId) {
    _socketService.acceptRequest(requestId, '5e4fcc6b-b907-4cf1-820e-f33e28f2d47e');
    
    // Mark the request as accepted locally
    final updatedRequests = state.incomingRequests.map((req) {
      if (req['requestId'] == requestId) {
        return {...req, 'isAccepted': true};
      }
      return req;
    }).toList();

    state = state.copyWith(incomingRequests: updatedRequests);
  }

  Future<void> broadcastRequest() async {
    final category = state.selectedCategory;
    if (category == null || !state.isConnected) {
      state = state.copyWith(lastMessage: "Please select a category first");
      return;
    }
    
    state = state.copyWith(isBroadcasting: true, lastMessage: "Locating you...");

    try {
      final position = await _locationService.getCurrentLocation();
      state = state.copyWith(lastMessage: "Broadcasting demand...");

      final response = await http.post(
        Uri.parse('$_baseUrl/api/requests'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'customerId': 'customer_123',
          'longitude': position.longitude,
          'latitude': position.latitude,
          'category': category,
          'details': state.requestDetails,
          'radiusInMeters': 5000,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        state = state.copyWith(
          isBroadcasting: false,
          lastMessage: "Request sent! ${data['vendorsNotifiedCount']} vendors notified.",
        );
      } else {
        state = state.copyWith(isBroadcasting: false, lastMessage: "No vendors found.");
      }
    } catch (e) {
      state = state.copyWith(isBroadcasting: false, lastMessage: "Error: $e");
    }
  }

  void clearRequests() {
    state = state.copyWith(incomingRequests: []);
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
