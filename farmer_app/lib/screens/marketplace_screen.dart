
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/marketplace_service.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  int _tab = 0;
  bool _loading = false;

  String _search = '';
  String _category = 'All';
  String _newCategory = 'Seeds';

  int? _currentFarmerId;

  List<dynamic> _products = [];
  List<dynamic> _listings = [];
  List<dynamic> _orders = [];

  final _searchController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController(text: 'kg');
  final _locationController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Seeds',
    'Fertilizers',
    'Pesticides',
    'Tools',
    'Equipment',
    'Vegetables',
    'Fruits',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _initializeMarketplace();
  }

  Future<void> _initializeMarketplace() async {
    await _loadCurrentFarmer();
    await _loadCurrentTab();
  }

  Future<void> _loadCurrentFarmer() async {
    try {
      final profile = await AuthService.getProfile();
      final farmerId = profile['id'];

      if (!mounted) return;

      setState(() {
        _currentFarmerId = farmerId is int
            ? farmerId
            : int.tryParse(farmerId?.toString() ?? '');
      });
    } catch (e) {
      if (mounted) {
        _message('Could not load farmer profile: $e');
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentTab() async {
    if (!mounted) return;

    setState(() => _loading = true);

    try {
      if (_tab == 0) {
        _products = await MarketplaceService.getProducts(
          search: _search,
          category: _category,
        );
      } else if (_tab == 2) {
        _listings = await MarketplaceService.getMyListings();
      } else if (_tab == 3) {
        _orders = await MarketplaceService.getMyOrders();
      }
    } catch (e) {
      if (mounted) {
        _message(e.toString());
      }
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message.replaceFirst('Exception: ', ''),
        ),
      ),
    );
  }

  Future<void> _changeTab(int index) async {
    setState(() => _tab = index);
    await _loadCurrentTab();
  }

  Future<void> _sellProduct() async {
    final price = double.tryParse(_priceController.text.trim());
    final quantity = int.tryParse(_quantityController.text.trim());

    if (_titleController.text.trim().length < 2 ||
        _descriptionController.text.trim().length < 5 ||
        price == null ||
        price <= 0 ||
        quantity == null ||
        quantity <= 0 ||
        _unitController.text.trim().isEmpty ||
        _locationController.text.trim().length < 2) {
      _message('Please enter valid details in all fields.');
      return;
    }

    setState(() => _loading = true);

    try {
      await MarketplaceService.createProduct(
        title: _titleController.text.trim(),
        category: _newCategory,
        description: _descriptionController.text.trim(),
        price: price,
        unit: _unitController.text.trim(),
        quantity: quantity,
        location: _locationController.text.trim(),
      );

      _titleController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _quantityController.clear();
      _unitController.text = 'kg';
      _locationController.clear();

      if (!mounted) return;

      _message('Your product has been listed!');

      setState(() => _tab = 2);
      await _loadCurrentTab();
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        _message(e.toString());
      }
    }
  }

  Future<void> _placeOrder(Map product) async {
    final quantityController = TextEditingController(text: '1');

    final quantity = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Order ${product['title']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Available: ${product['quantity']} ${product['unit']}',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity to order',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                int.tryParse(quantityController.text.trim()),
              );
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    quantityController.dispose();

    if (quantity == null) return;

    final availableQuantity =
        int.tryParse(product['quantity'].toString()) ?? 0;

    if (quantity <= 0 || quantity > availableQuantity) {
      _message('Please enter a valid available quantity.');
      return;
    }

    try {
      await MarketplaceService.placeOrder(
        productId: product['id'] as int,
        quantity: quantity,
      );

      if (!mounted) return;

      _message('Order placed successfully!');

      await _loadCurrentTab();
    } catch (e) {
      if (mounted) {
        _message(e.toString());
      }
    }
  }

  Future<void> _toggleListing(Map product) async {
    try {
      await MarketplaceService.updateAvailability(
        product['id'] as int,
        !(product['is_active'] as bool),
      );

      await _loadCurrentTab();
    } catch (e) {
      if (mounted) {
        _message(e.toString());
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _productCard(Map product) {
    final sellerId = int.tryParse(
      product['seller_id']?.toString() ?? '',
    );

    final isOwn = _currentFarmerId != null &&
        sellerId == _currentFarmerId;

    final price = (product['price'] as num).toStringAsFixed(2);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  child: Icon(Icons.inventory_2_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    product['title']?.toString() ?? 'Product',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    product['category']?.toString() ?? 'Other',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(product['description']?.toString() ?? ''),
            const SizedBox(height: 10),
            Text(
              '₹$price / ${product['unit']}',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Available: ${product['quantity']} ${product['unit']}',
            ),
            Text(
              'Seller: ${product['seller_name'] ?? 'Farmer'}',
            ),
            Text(
              'Location: ${product['location'] ?? 'Not specified'}',
            ),
            if (!isOwn) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _placeOrder(product),
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text('Place Order'),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              const Text(
                'Your listing',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _browseTab() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) {
            _search = value;
            _loadCurrentTab();
          },
          decoration: const InputDecoration(
            hintText: 'Search products or locations...',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(
            labelText: 'Product category',
            border: OutlineInputBorder(),
          ),
          items: _categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _category = value);
              _loadCurrentTab();
            }
          },
        ),
        const SizedBox(height: 12),
        if (_products.isEmpty && !_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Text(
                'No products found. Be the first to sell!',
              ),
            ),
          ),
        ..._products.map(
          (product) => _productCard(product as Map),
        ),
      ],
    );
  }

  Widget _sellTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'List a product for sale',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        _field(_titleController, 'Product name'),
        DropdownButtonFormField<String>(
          initialValue: _newCategory,
          decoration: const InputDecoration(
            labelText: 'Category',
            border: OutlineInputBorder(),
          ),
          items: _categories.where((e) => e != 'All').map((e) {
            return DropdownMenuItem(
              value: e,
              child: Text(e),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _newCategory = value);
            }
          },
        ),
        const SizedBox(height: 13),
        _field(
          _descriptionController,
          'Description',
          maxLines: 3,
        ),
        _field(
          _priceController,
          'Price in ₹ per unit',
          keyboard: TextInputType.number,
        ),
        _field(
          _quantityController,
          'Available quantity',
          keyboard: TextInputType.number,
        ),
        _field(
          _unitController,
          'Unit (kg, bag, litre, piece...)',
        ),
        _field(
          _locationController,
          'Village / district',
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _loading ? null : _sellProduct,
            icon: const Icon(Icons.add_business),
            label: const Text('Publish Listing'),
          ),
        ),
      ],
    );
  }

  Widget _listingsTab() {
    if (_listings.isEmpty) {
      return const Center(
        child: Text('You have not listed any products.'),
      );
    }

    return Column(
      children: _listings.map((item) {
        final product = item as Map;

        return Card(
          child: ListTile(
            title: Text(
              product['title']?.toString() ?? 'Product',
            ),
            subtitle: Text(
              '₹${product['price']} / ${product['unit']} • '
              '${product['quantity']} available',
            ),
            trailing: Switch(
              value: product['is_active'] == true,
              onChanged: (_) => _toggleListing(product),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _ordersTab() {
    if (_orders.isEmpty) {
      return const Center(
        child: Text('You have not placed any orders.'),
      );
    }

    return Column(
      children: _orders.map((item) {
        final order = item as Map;

        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.receipt_long,
              color: Colors.green,
            ),
            title: Text(
              order['product_title']?.toString() ?? 'Product',
            ),
            subtitle: Text(
              'Quantity: ${order['quantity']} • '
              'Status: ${order['status']}',
            ),
            trailing: Text(
              '₹${order['total_price']}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Browse Products',
      'Sell Products',
      'My Listings',
      'My Orders',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FarmSetu Marketplace'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(4, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                    ),
                    child: ChoiceChip(
                      label: Text(titles[index]),
                      selected: _tab == index,
                      onSelected: (_) => _changeTab(index),
                    ),
                  );
                }),
              ),
            ),
            if (_loading)
              const LinearProgressIndicator(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadCurrentTab,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: _tab == 0
                      ? _browseTab()
                      : _tab == 1
                          ? _sellTab()
                          : _tab == 2
                              ? _listingsTab()
                              : _ordersTab(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
