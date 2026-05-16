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
        leading: requestState.selectedCategory != null && !requestState.isBroadcasting
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => ref.read(requestProvider.notifier).resetRequest(),
              )
            : null,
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
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildBody(context, ref, requestState, l10n),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, RequestState state, AppLocalizations l10n) {
    if (state.selectedCategory == null) {
      return _CategoryGrid(
        onSelect: (cat) => ref.read(requestProvider.notifier).setCategory(cat),
      );
    }

    if (state.requestDetails == null && !state.isBroadcasting) {
      return _RequestDetailsForm(
        category: state.selectedCategory!,
        onSubmit: (details) => ref.read(requestProvider.notifier).setDetails(details),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RadarCard(
            isBroadcasting: state.isBroadcasting,
            title: state.isBroadcasting 
                ? l10n.searchVendors 
                : (state.lastMessage ?? "Ready to Broadcast ${state.selectedCategory}"),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: state.isBroadcasting || !state.isConnected
                ? null
                : () => ref.read(requestProvider.notifier).broadcastRequest(),
            icon: state.isBroadcasting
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
          if (!state.isBroadcasting)
            TextButton(
              onPressed: () => ref.read(requestProvider.notifier).resetRequest(),
              child: const Text("Cancel and Start Over"),
            ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends ConsumerStatefulWidget {
  final Function(String) onSelect;
  const _CategoryGrid({required this.onSelect});

  @override
  ConsumerState<_CategoryGrid> createState() => _CategoryGridState();
}

class _CategoryGridState extends ConsumerState<_CategoryGrid> {
  Map<String, dynamic>? _groupedCategories;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('http://192.168.1.117:3000/api/catalog/categories'));
      if (response.statusCode == 200) {
        setState(() {
          _groupedCategories = jsonDecode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("What do you need?", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _groupedCategories!.keys.length,
              itemBuilder: (context, index) {
                final groupName = _groupedCategories!.keys.elementAt(index);
                final categories = _groupedCategories![groupName] as List;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(groupName, style: TextStyle(color: Colors.blueAccent.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: categories.length,
                      itemBuilder: (context, idx) {
                        final cat = categories[idx];
                        return InkWell(
                          onTap: () => widget.onSelect(cat['id'] as String),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _getIcon(cat['icon_name']),
                                const SizedBox(height: 8),
                                Text(cat['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _getIcon(String? name) {
    IconData icon;
    switch (name) {
      case 'local_gas_station': icon = Icons.local_gas_station; break;
      case 'shopping_basket': icon = Icons.shopping_basket; break;
      case 'build': icon = Icons.build; break;
      case 'electrical_services': icon = Icons.electrical_services; break;
      case 'water_drop': icon = Icons.water_drop; break;
      case 'local_pharmacy': icon = Icons.local_pharmacy; break;
      default: icon = Icons.category;
    }
    return Icon(icon, size: 32, color: const Color(0xFF3B82F6));
  }
}

class _RequestDetailsForm extends StatefulWidget {
  final String category;
  final Function(String) onSubmit;
  const _RequestDetailsForm({required this.category, required this.onSubmit});

  @override
  State<_RequestDetailsForm> createState() => _RequestDetailsFormState();
}

class _RequestDetailsFormState extends State<_RequestDetailsForm> {
  final _controller = TextEditingController();
  List<String> _suggestions = [];

  Future<void> _fetchSuggestions(String query) async {
    if (query.length < 2) {
      setState(() => _suggestions = []);
      return;
    }
    try {
      final response = await http.get(Uri.parse('http://192.168.1.117:3000/api/catalog/search?q=$query&categoryId=${widget.category}'));
      if (response.statusCode == 200) {
        setState(() {
          _suggestions = List<String>.from(jsonDecode(response.body));
        });
      }
    } catch (e) {
      print("Error fetching suggestions: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Details for ${widget.category.replaceAll('_', ' ')}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Search for a product or type a new one", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          TextField(
            controller: _controller,
            onChanged: _fetchSuggestions,
            decoration: InputDecoration(
              hintText: "e.g. Oryx 15kg...",
              filled: true,
              fillColor: const Color(0xFF1E293B),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          if (_suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: _suggestions.map((s) => ListTile(
                  title: Text(s),
                  onTap: () {
                    setState(() {
                      _controller.text = s;
                      _suggestions = [];
                    });
                  },
                )).toList(),
              ),
            ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onSubmit(_controller.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Next"),
            ),
          ),
        ],
      ),
    );
  }
}



class VendorDashboard extends StatefulWidget {
  const VendorDashboard({super.key});

  @override
  State<VendorDashboard> createState() => _VendorDashboardState();
}

class _VendorDashboardState extends State<VendorDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          _VendorDemandView(),
          _VendorInventoryView(),
          _VendorProfileView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: const Color(0xFF3B82F6),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.radar), label: "Demands"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: "Inventory"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

class _VendorDemandView extends ConsumerWidget {
  const _VendorDemandView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestState = ref.watch(requestProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vendor Mode"),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: "Switch to Customer Mode",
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
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("ID: ${req['requestId']}"),
                                if (req['details'] != null && req['details'].isNotEmpty)
                                  Text("Note: ${req['details']}", style: const TextStyle(color: Colors.blueAccent)),
                              ],
                            ),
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

class _VendorInventoryView extends StatelessWidget {
  const _VendorInventoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Inventory"), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InventoryItem(name: "15kg Oryx Cylinder", price: "Tsh 55,000", isAvailable: true),
          _InventoryItem(name: "6kg Mihan Cylinder", price: "Tsh 22,000", isAvailable: true),
          _InventoryItem(name: "15kg Taifa Cylinder", price: "Tsh 54,000", isAvailable: false),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text("Add New Product"),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6)),
          ),
        ],
      ),
    );
  }
}

class _InventoryItem extends StatelessWidget {
  final String name;
  final String price;
  final bool isAvailable;

  const _InventoryItem({required this.name, required this.price, required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(price),
        trailing: Switch(value: isAvailable, onChanged: (v) {}),
      ),
    );
  }
}

class _VendorProfileView extends StatelessWidget {
  const _VendorProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shop Profile"), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(
            child: CircleAvatar(radius: 50, backgroundColor: Color(0xFF3B82F6), child: Icon(Icons.store, size: 50, color: Colors.white)),
          ),
          const SizedBox(height: 24),
          _ProfileField(label: "Shop Name", value: "Makumbusho Gas Point"),
          _ProfileField(label: "Phone", value: "+255 700 000 001"),
          _ProfileField(label: "Category", value: "Gas Cylinder"),
          _ProfileField(label: "Bio", value: "Fastest delivery in Kinondoni. We accept mobile money."),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF43F5E)),
            child: const Text("Edit Profile"),
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const Divider(color: Colors.white12),
        ],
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
