import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'view_models/locale_provider.dart';
import 'view_models/request_provider.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(
    const ProviderScope(
      child: RequestApp(),
    ),
  );
}

class RequestApp extends ConsumerWidget {
  const RequestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Request',
      debugShowCheckedModeBanner: false,
      locale: currentLocale,
      supportedLocales: const [
        Locale('en', ''),
        Locale('sw', ''),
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
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFFF43F5E),
          surface: Color(0xFF1E293B),
        ),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends ConsumerWidget {
  const MainNavigation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestState = ref.watch(requestProvider);
    
    return requestState.isVendorMode 
        ? const VendorDashboard() 
        : const CustomerDashboard();
  }
}

class CustomerDashboard extends ConsumerWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final requestState = ref.watch(requestProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        backgroundColor: Colors.transparent,
        actions: [
          _ConnectionIndicator(isConnected: requestState.isConnected),
          IconButton(
            icon: const Icon(Icons.storefront),
            tooltip: "Switch to Vendor Mode",
            onPressed: () => ref.read(requestProvider.notifier).toggleMode(),
          ),
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => ref.read(localeProvider.notifier).toggleLocale(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RadarCard(
              isBroadcasting: requestState.isBroadcasting,
              title: requestState.isBroadcasting 
                  ? l10n.searchVendors 
                  : (requestState.lastMessage ?? "Ready to Broadcast"),
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: requestState.isBroadcasting || !requestState.isConnected
                  ? null
                  : () => ref.read(requestProvider.notifier).broadcastRequest('gas_cylinder'),
              icon: requestState.isBroadcasting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.broadcast_on_personal),
              label: Text(l10n.broadcastRequest),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF43F5E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VendorDashboard extends ConsumerWidget {
  const VendorDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestState = ref.watch(requestProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vendor Mode"),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.person),
          onPressed: () => ref.read(requestProvider.notifier).toggleMode(),
        ),
        actions: [
          _ConnectionIndicator(isConnected: requestState.isConnected),
          Switch(
            value: requestState.isOnline,
            onChanged: (_) => ref.read(requestProvider.notifier).toggleOnline(),
            activeColor: Colors.greenAccent,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RadarCard(
              isBroadcasting: requestState.isOnline,
              title: requestState.isOnline ? "Online & Waiting for Demand" : "Offline",
              icon: Icons.sensors,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Active Demands", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                if (requestState.incomingRequests.isNotEmpty)
                  TextButton(
                    onPressed: () => ref.read(requestProvider.notifier).clearRequests(),
                    child: const Text("Clear"),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: requestState.incomingRequests.isEmpty
                  ? const Center(child: Text("No requests nearby yet.", style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: requestState.incomingRequests.length,
                      itemBuilder: (context, index) {
                        final req = requestState.incomingRequests[index];
                        final bool isAccepted = req['isAccepted'] ?? false;

                        return Card(
                          color: isAccepted ? const Color(0xFF065F46) : const Color(0xFF1E293B),
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isAccepted ? Colors.greenAccent : const Color(0xFF3B82F6),
                              child: Icon(isAccepted ? Icons.check : Icons.shopping_bag, color: Colors.white)
                            ),
                            title: Text(
                              isAccepted ? "Order Accepted!" : "New ${req['category']} Request!", 
                              style: const TextStyle(fontWeight: FontWeight.bold)
                            ),
                            subtitle: Text("ID: ${req['requestId']}"),
                            trailing: isAccepted 
                              ? ElevatedButton.icon(
                                  onPressed: () => launchUrl(Uri.parse(req['navigationLink'])),
                                  icon: const Icon(Icons.navigation),
                                  label: const Text("Navigate"),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                )
                              : ElevatedButton(
                                  onPressed: () => ref.read(requestProvider.notifier).acceptDemand(req['requestId']),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                  child: const Text("Accept"),
                                ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionIndicator extends StatelessWidget {
  final bool isConnected;
  const _ConnectionIndicator({required this.isConnected});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        width: 12, height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isConnected ? Colors.greenAccent : Colors.redAccent,
          boxShadow: [
            BoxShadow(
              color: (isConnected ? Colors.greenAccent : Colors.redAccent).withOpacity(0.5),
              blurRadius: 8, spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarCard extends StatelessWidget {
  final bool isBroadcasting;
  final String title;
  final IconData icon;

  const _RadarCard({
    required this.isBroadcasting,
    required this.title,
    this.icon = Icons.radar,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isBroadcasting ? const Color(0xFF3B82F6).withOpacity(0.1) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isBroadcasting ? const Color(0xFF3B82F6).withOpacity(0.5) : Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: isBroadcasting ? Colors.white : const Color(0xFF3B82F6)),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
