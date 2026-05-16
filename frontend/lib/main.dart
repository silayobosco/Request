import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'view_models/locale_provider.dart';
import 'view_models/request_provider.dart';

void main() {
  runApp(
    // Wrap the entire app in ProviderScope for Riverpod
    const ProviderScope(
      child: RequestApp(),
    ),
  );
}

class RequestApp extends ConsumerWidget {
  const RequestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the locale state
    final currentLocale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Request App',
      locale: currentLocale,
      supportedLocales: const [
        Locale('en', ''), // English
        Locale('sw', ''), // Swahili
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Deep Obsidian
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6), // Electric Neon Blue
          secondary: Color(0xFFF43F5E), // Vibrant Coral
          surface: Color(0xFF1E293B),
        ),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      ),
      home: const CustomerDashboard(),
    );
  }
}

class CustomerDashboard extends ConsumerWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // Watch the RequestState 
    final requestState = ref.watch(requestProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Connection Status Indicator
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: requestState.isConnected ? Colors.greenAccent : Colors.redAccent,
                boxShadow: [
                  BoxShadow(
                    color: (requestState.isConnected ? Colors.greenAccent : Colors.redAccent).withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n.switchLanguage,
            onPressed: () {
              // Read the notifier to trigger a state change without rebuilding this specific widget for the function call
              ref.read(localeProvider.notifier).toggleLocale();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glassmorphism Card with Pulse Animation logic
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: requestState.isBroadcasting 
                    ? const Color(0xFF3B82F6).withOpacity(0.1) 
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: requestState.isBroadcasting 
                      ? const Color(0xFF3B82F6).withOpacity(0.5) 
                      : Colors.white.withOpacity(0.1)
                ),
                boxShadow: [
                  BoxShadow(
                    color: requestState.isBroadcasting 
                        ? const Color(0xFF3B82F6).withOpacity(0.2) 
                        : Colors.black.withOpacity(0.2),
                    blurRadius: requestState.isBroadcasting ? 20 : 10,
                    spreadRadius: requestState.isBroadcasting ? 5 : 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.radar, 
                    size: 64, 
                    color: requestState.isBroadcasting ? Colors.white : const Color(0xFF3B82F6)
                  ),
                  const SizedBox(height: 16),
                  Text(
                    requestState.isBroadcasting ? l10n.searchVendors : (requestState.lastMessage ?? "Ready to Broadcast"),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: requestState.isBroadcasting || !requestState.isConnected
                  ? null
                  : () {
                      // Broadcast a sample category (e.g., Gas Cylinder)
                      ref.read(requestProvider.notifier).broadcastRequest('gas_cylinder');
                    },
              icon: requestState.isBroadcasting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.broadcast_on_personal),
              label: Text(l10n.broadcastRequest),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF43F5E), // Vibrant Coral
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                disabledBackgroundColor: Colors.grey.withOpacity(0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
