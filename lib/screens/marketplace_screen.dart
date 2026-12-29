import 'package:material_ui/material_ui.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/app_models.dart';
import '../state/app_state.dart';

class MarketplaceScreen extends StatefulWidget {
  final AppState appState;

  const MarketplaceScreen({super.key, required this.appState});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _selectedCity = 'All Cities';
  String _searchQuery = '';

  static const List<String> _cities = [
    'All Cities',
    'Lahore',
    'Islamabad',
    'Karachi',
    'Rawalpindi',
    'Multan',
    'Faisalabad',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openQuoteDialog(MarketplaceListing listing) {
    final noteCtrl = TextEditingController(
      text: '5 Marla house work — please share best rate & availability.',
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Request Quote — ${listing.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${listing.category} • ${listing.city}\nContact: ${listing.phone}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Apni Requirement Likhein',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              widget.appState.sendQuoteRequest(
                listing: listing,
                clientNote: noteCtrl.text.trim().isEmpty
                    ? 'Please send quotation.'
                    : noteCtrl.text.trim(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Quote request sent to ${listing.name}!'),
                ),
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  void _openAddListingSheet() {
    final nameCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '0300-');
    final descCtrl = TextEditingController();
    bool isMaterial = false;
    String city = 'Lahore';
    String category = 'Thekedar (Grey & Turnkey)';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Post Your Service or Material Listing',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Service / Labor')),
                    ButtonSegment(
                      value: true,
                      label: Text('Material Supplier'),
                    ),
                  ],
                  selected: {isMaterial},
                  onSelectionChanged: (s) {
                    setSheetState(() {
                      isMaterial = s.first;
                      category = isMaterial
                          ? 'Cement & Aggregates'
                          : 'Thekedar (Grey & Turnkey)';
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Business / Contractor Name',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: city,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'City'),
                  items: _cities
                      .where((c) => c != 'All Cities')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setSheetState(() => city = v ?? 'Lahore'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: rateCtrl,
                  decoration: InputDecoration(
                    labelText: isMaterial
                        ? 'Rate (e.g. Rs. 1,400 / bag)'
                        : 'Rate (e.g. Rs. 530 / sq.ft)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone / WhatsApp Number',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Short Description / Experience',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty ||
                          rateCtrl.text.trim().isEmpty) {
                        return;
                      }
                      widget.appState.addMarketplaceListing(
                        MarketplaceListing(
                          id: 'm-${DateTime.now().millisecondsSinceEpoch}',
                          name: nameCtrl.text.trim(),
                          isMaterial: isMaterial,
                          category: category,
                          city: city,
                          rateLabel: rateCtrl.text.trim(),
                          rating: 5.0,
                          reviewsCount: 1,
                          verified: true,
                          phone: phoneCtrl.text.trim(),
                          description: descCtrl.text.trim().isEmpty
                              ? 'Newly listed verified provider on TameerPro.'
                              : descCtrl.text.trim(),
                          experienceYears: 5,
                        ),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Your listing is now live!'),
                        ),
                      );
                    },
                    child: const Text('Publish Listing'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<MarketplaceListing> _filter(bool isMaterial) {
    return widget.appState.listings.where((item) {
      if (item.isMaterial != isMaterial) return false;
      if (_selectedCity != 'All Cities' && item.city != _selectedCity) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isContractor = widget.appState.role == UserRole.contractor;

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: const InputDecoration(
                        hintText: 'Search thekedar, cement, steel...',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isContractor)
                    ElevatedButton.icon(
                      onPressed: _openAddListingSheet,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Post'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _cities.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final city = _cities[idx];
                    final selected = city == _selectedCity;
                    return ChoiceChip(
                      label: Text(city, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryAmber.withValues(
                        alpha: 0.2,
                      ),
                      onSelected: (_) => setState(() => _selectedCity = city),
                    );
                  },
                ),
              ),
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryAmber,
                unselectedLabelColor: Colors.grey.shade600,
                indicatorColor: AppTheme.primaryAmber,
                tabs: [
                  const Tab(text: 'Services'),
                  const Tab(text: 'Materials'),
                  Tab(text: 'Quotes (${widget.appState.quotes.length})'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildListingList(_filter(false), isContractor),
              _buildListingList(_filter(true), isContractor),
              _buildQuotesList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListingList(
    List<MarketplaceListing> items,
    bool isContractor,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!isContractor)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppTheme.primaryAmber,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Contractor ya Supplier hain? Listing add karne ke liye Contractor Mode on karein.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: _openAddListingSheet,
                  child: const Text('Add Now'),
                ),
              ],
            ),
          ),
        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('Is filter mein koi listing mojood nahi.'),
              ),
            ),
          )
        else
          ...items.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  if (item.verified) ...[
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.verified,
                                      size: 16,
                                      color: AppTheme.emerald,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.category} • ${item.city} • ${item.experienceYears} yrs exp',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: AppTheme.primaryAmber,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${item.rating} (${item.reviewsCount})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(item.description, style: const TextStyle(fontSize: 13)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.rateLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.darkSlate,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                'Tel: ${item.phone}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _openQuoteDialog(item),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          child: const Text('Get Quote'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildQuotesList() {
    final quotes = widget.appState.quotes;
    if (quotes.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Abhi koi quote request nahi bheji. Kisi bhi Contractor ya Supplier par "Get Quote" tap karein.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: quotes.length,
      itemBuilder: (_, idx) {
        final q = quotes[idx];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFEF3C7),
              child: Icon(Icons.request_quote, color: AppTheme.primaryAmber),
            ),
            title: Text(
              q.listingName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${q.category} • ${q.city} • ${PkrFormatter.dateShort(q.createdAt)}\n${q.clientNote}',
            ),
            isThreeLine: true,
            trailing: Chip(
              label: Text(q.status, style: const TextStyle(fontSize: 11)),
              backgroundColor: AppTheme.emerald.withValues(alpha: 0.12),
              side: BorderSide.none,
            ),
          ),
        );
      },
    );
  }
}
