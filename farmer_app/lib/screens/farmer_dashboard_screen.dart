
import 'marketplace_screen.dart';
import 'farm_assistant_screen.dart';
import 'seasonal_farming_screen.dart';
import 'crop_care_screen.dart';
import 'pest_management_screen.dart';
import 'fertilizer_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../main.dart';
import 'disease_detection_screen.dart';
import 'weather_screen.dart';

// ============================================================
// FARMER DASHBOARD
// ============================================================

class FarmerDashboardScreen extends StatefulWidget {
  final String language;

  const FarmerDashboardScreen({
    super.key,
    required this.language,
  });

  @override
  State<FarmerDashboardScreen> createState() =>
      _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _showProfile = false;

  String _fullName = 'Farmer';
  String _mobile = '';
  String _email = '';
  String _village = '';
  String _district = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await AuthService.getProfile();

      if (!mounted) return;

      setState(() {
        _fullName = data['full_name']?.toString() ?? 'Farmer';
        _mobile = data['mobile']?.toString() ?? '';
        _email = data['email']?.toString() ?? '';
        _village = data['village']?.toString() ?? '';
        _district = data['district']?.toString() ?? '';

        _nameController.text = _fullName;
        _emailController.text = _email;
        _villageController.text = _village;
        _districtController.text = _district;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to load your profile. Please log in again.',
          ),
        ),
      );

      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(language: widget.language),
        ),
        (route) => false,
      );
    }
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _villageController.text.trim().isEmpty ||
        _districtController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in your name, village and district.'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final data = await AuthService.updateProfile(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        village: _villageController.text.trim(),
        district: _districtController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _fullName = data['full_name']?.toString() ??
            _nameController.text.trim();
        _email = data['email']?.toString() ?? _emailController.text.trim();
        _village =
            data['village']?.toString() ?? _villageController.text.trim();
        _district =
            data['district']?.toString() ?? _districtController.text.trim();
        _showProfile = false;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update profile: $e'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(language: widget.language),
      ),
      (route) => false,
    );
  }

  void openFeature(String title, IconData icon, String description) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FarmingFeatureScreen(
          title: title,
          icon: icon,
          description: description,
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 27),
              ),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.arrow_forward, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.person),
            ),
            title: const Text(
              'My Farmer Profile',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(_mobile),
            trailing: Icon(
              _showProfile ? Icons.expand_less : Icons.expand_more,
            ),
            onTap: () {
              setState(() {
                _showProfile = !_showProfile;
              });
            },
          ),
          if (_showProfile)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _villageController,
                    decoration: const InputDecoration(
                      labelText: 'Village',
                      prefixIcon: Icon(Icons.home_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _districtController,
                    decoration: const InputDecoration(
                      labelText: 'District',
                      prefixIcon: Icon(Icons.location_city),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _saveProfile,
                      icon: _isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        _isSaving ? 'Saving...' : 'Save Profile',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FarmSetu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1B5E20),
                      Color(0xFF43A047),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome, Farmer!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            [
                              _village,
                              _district,
                            ].where((part) => part.trim().isNotEmpty).join(', '),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Bridging Farmers with Smarter Decisions',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _buildProfileSection(),
              const SizedBox(height: 22),
              const Text(
                'Your Farming Services',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Choose a service to get started.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
                children: [
                  _buildFeatureCard(
                    title: 'Crop Guide',
                    subtitle: 'Explore crops across India',
                    icon: Icons.grass,
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CropGuideScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Disease Detection',
                    subtitle: 'Identify crop problems',
                    icon: Icons.document_scanner,
                    color: Colors.red,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DiseaseDetectionScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Fertilizer Guide',
                    subtitle: 'Learn about crop nutrients',
                    icon: Icons.science,
                    color: Colors.brown,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FertilizerScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Pest Management',
                    subtitle: 'Crop protection and prevention',
                    icon: Icons.shield,
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PestManagementScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Crop Care',
                    subtitle: 'Improve crop management',
                    icon: Icons.eco,
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CropCareScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Seasonal Guide',
                    subtitle: 'Kharif, Rabi and Zaid planning',
                    icon: Icons.calendar_month,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SeasonalFarmingScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Marketplace',
                    subtitle: 'Explore farming products',
                    icon: Icons.storefront,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MarketplaceScreen(),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Weather',
                    subtitle: 'Weather-based farm planning',
                    icon: Icons.cloud,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WeatherScreen(
                            village: _village,
                            district: _district,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    title: 'Farm Assistant',
                    subtitle: 'Get farming assistance',
                    icon: Icons.support_agent,
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FarmAssistantScreen(
                            language: widget.language,
                          ),
                        ),
                      );
                  },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                color: Colors.green.withValues(alpha: 0.08),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lightbulb_outline, color: Colors.green),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tip: Explore the Crop Guide to learn about crop seasons, soil requirements and cultivation basics across India.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// GENERAL FEATURE INFORMATION SCREEN
// ============================================================

class FarmingFeatureScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const FarmingFeatureScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 75, color: Colors.green),
              const SizedBox(height: 22),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 25),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// CROP INFORMATION MODEL
// ============================================================

class CropInfo {
  final String name;
  final String season;
  final String duration;
  final String soil;
  final String water;
  final String regions;
  final String description;
  final List<String> cultivation;

  const CropInfo({
    required this.name,
    required this.season,
    required this.duration,
    required this.soil,
    required this.water,
    required this.regions,
    required this.description,
    required this.cultivation,
  });
}

// ============================================================
// PAN-INDIA CROP DATABASE
// General educational information, not a local prescription.
// ============================================================

const List<CropInfo> cropDatabase = [
  CropInfo(
    name: 'Rice',
    season: 'Kharif',
    duration: 'Approximately 110–150 days (variety dependent)',
    soil: 'Clayey, clay loam and alluvial soils with suitable water retention.',
    water: 'High water requirement; irrigation depends on variety and cultivation method.',
    regions: 'West Bengal, Uttar Pradesh, Punjab, Odisha, Chhattisgarh, Andhra Pradesh, Telangana, Tamil Nadu, Assam and other states.',
    description: 'Rice is a major cereal crop in India. It is commonly cultivated during the monsoon season, though irrigated and multiple-season systems are also used.',
    cultivation: [
      'Select a locally recommended variety suited to the season and region.',
      'Prepare a well-levelled field and manage drainage.',
      'Use healthy seeds and follow the recommended sowing or transplanting method.',
      'Manage irrigation according to the crop stage and local water availability.',
      'Monitor weeds, pests and diseases regularly.',
    ],
  ),
  CropInfo(
    name: 'Wheat',
    season: 'Rabi',
    duration: 'Approximately 110–150 days',
    soil: 'Well-drained loam and clay loam soils.',
    water: 'Moderate; irrigation is commonly scheduled around important growth stages.',
    regions: 'Uttar Pradesh, Madhya Pradesh, Punjab, Haryana, Rajasthan, Bihar and Gujarat.',
    description: 'Wheat is an important winter cereal crop. It generally grows best in cool weather during early growth and relatively dry conditions near maturity.',
    cultivation: [
      'Sow at the locally recommended time for the region.',
      'Use certified seed of a suitable variety.',
      'Prepare a fine, level seedbed.',
      'Schedule irrigation according to soil moisture and crop stage.',
      'Inspect regularly for weeds, rust and other diseases.',
    ],
  ),
  CropInfo(
    name: 'Maize',
    season: 'Kharif',
    duration: 'Approximately 80–120 days',
    soil: 'Well-drained loam to sandy loam soils.',
    water: 'Moderate; avoid waterlogging and moisture stress during flowering.',
    regions: 'Karnataka, Madhya Pradesh, Maharashtra, Rajasthan, Bihar, Telangana and Uttar Pradesh.',
    description: 'Maize is used as food, animal feed and industrial raw material. It can be grown in different seasons depending on local conditions.',
    cultivation: [
      'Choose a variety suitable for the local season and purpose.',
      'Maintain proper plant spacing.',
      'Avoid waterlogging, especially during early growth.',
      'Ensure adequate moisture around flowering and grain filling.',
      'Monitor for fall armyworm and other local pests.',
    ],
  ),
  CropInfo(
    name: 'Cotton',
    season: 'Kharif',
    duration: 'Approximately 150–180 days or more',
    soil: 'Deep, well-drained black cotton soil and suitable alluvial soils.',
    water: 'Moderate to high depending on rainfall, soil and irrigation system.',
    regions: 'Gujarat, Maharashtra, Telangana, Andhra Pradesh, Madhya Pradesh, Rajasthan, Punjab and Haryana.',
    description: 'Cotton is an important fibre crop. Its performance depends on variety, rainfall, soil depth and careful pest management.',
    cultivation: [
      'Use only approved seed varieties or hybrids.',
      'Follow recommended spacing and sowing time.',
      'Ensure good drainage during heavy rainfall.',
      'Monitor sucking pests and bollworms through regular field scouting.',
      'Follow locally approved integrated pest management advice.',
    ],
  ),
  CropInfo(
    name: 'Soybean',
    season: 'Kharif',
    duration: 'Approximately 85–120 days',
    soil: 'Well-drained loam and clay loam soils.',
    water: 'Moderate; sensitive to waterlogging.',
    regions: 'Madhya Pradesh, Maharashtra, Rajasthan, Karnataka and Telangana.',
    description: 'Soybean is an oilseed and protein-rich legume crop widely grown during the monsoon season.',
    cultivation: [
      'Use quality seed and suitable locally recommended varieties.',
      'Treat seed only as advised by agricultural authorities.',
      'Ensure proper drainage in the field.',
      'Avoid moisture stress during flowering and pod development.',
      'Rotate crops where practical to support soil health.',
    ],
  ),
  CropInfo(
    name: 'Sugarcane',
    season: 'Annual / region-specific planting seasons',
    duration: 'Approximately 10–18 months depending on region and variety',
    soil: 'Deep, fertile, well-drained loam and clay loam soils.',
    water: 'High water requirement; irrigation scheduling is important.',
    regions: 'Uttar Pradesh, Maharashtra, Karnataka, Tamil Nadu, Gujarat, Bihar, Haryana and Punjab.',
    description: 'Sugarcane is a long-duration commercial crop used mainly for sugar and related products.',
    cultivation: [
      'Select a recommended variety and healthy planting material.',
      'Prepare furrows according to local recommendations.',
      'Maintain adequate moisture without waterlogging.',
      'Manage weeds during early crop growth.',
      'Follow local nutrient and ratoon-management recommendations.',
    ],
  ),
  CropInfo(
    name: 'Chickpea',
    season: 'Rabi',
    duration: 'Approximately 90–120 days',
    soil: 'Well-drained loam to clay loam soils.',
    water: 'Generally low to moderate; avoid excess irrigation.',
    regions: 'Madhya Pradesh, Maharashtra, Rajasthan, Uttar Pradesh, Karnataka, Andhra Pradesh and Telangana.',
    description: 'Chickpea, also known as gram, is an important pulse crop often grown using residual soil moisture.',
    cultivation: [
      'Choose a suitable variety for the local sowing window.',
      'Use clean, healthy seed.',
      'Avoid excessive irrigation and waterlogging.',
      'Monitor for pod borer and wilt symptoms.',
      'Harvest when pods and plants reach suitable maturity.',
    ],
  ),
  CropInfo(
    name: 'Groundnut',
    season: 'Kharif / Rabi / Summer (region dependent)',
    duration: 'Approximately 100–130 days',
    soil: 'Light, loose, well-drained sandy loam soils.',
    water: 'Moderate; avoid waterlogging and moisture stress during pegging and pod development.',
    regions: 'Gujarat, Andhra Pradesh, Tamil Nadu, Karnataka, Maharashtra, Rajasthan and Telangana.',
    description: 'Groundnut is an important oilseed and food crop. Loose soil supports peg penetration and pod development.',
    cultivation: [
      'Use locally recommended varieties and healthy seed.',
      'Prepare loose, well-drained soil.',
      'Maintain suitable spacing.',
      'Avoid water stress during flowering and pod formation.',
      'Dry harvested pods properly before storage.',
    ],
  ),
  CropInfo(
    name: 'Pearl Millet (Bajra)',
    season: 'Kharif',
    duration: 'Approximately 75–100 days',
    soil: 'Sandy loam to loam soils; tolerates relatively low-fertility soils.',
    water: 'Low; relatively drought tolerant once established.',
    regions: 'Rajasthan, Gujarat, Haryana, Uttar Pradesh, Maharashtra and other dry regions.',
    description: 'Pearl millet is a hardy cereal crop suited to many hot and dry farming areas.',
    cultivation: [
      'Choose a locally recommended hybrid or variety.',
      'Sow with the onset of suitable rainfall.',
      'Avoid overly dense sowing.',
      'Control weeds during early growth.',
      'Harvest at suitable grain maturity.',
    ],
  ),
  CropInfo(
    name: 'Mustard',
    season: 'Rabi',
    duration: 'Approximately 110–150 days',
    soil: 'Well-drained loam and sandy loam soils.',
    water: 'Low to moderate; irrigation depends on rainfall and soil.',
    regions: 'Rajasthan, Uttar Pradesh, Haryana, Madhya Pradesh, Gujarat and West Bengal.',
    description: 'Mustard is an important winter oilseed crop grown across several parts of India.',
    cultivation: [
      'Use a suitable locally recommended variety.',
      'Sow within the recommended regional window.',
      'Avoid excessive irrigation.',
      'Monitor aphids and diseases regularly.',
      'Harvest when pods mature and seeds reach suitable condition.',
    ],
  ),
];

// ============================================================
// CROP GUIDE SCREEN
// ============================================================

class CropGuideScreen extends StatefulWidget {
  const CropGuideScreen({super.key});

  @override
  State<CropGuideScreen> createState() => _CropGuideScreenState();
}

class _CropGuideScreenState extends State<CropGuideScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedSeason = 'All';

  final List<String> _seasons = [
    'All',
    'Kharif',
    'Rabi',
    'Zaid',
    'Annual',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CropInfo> get _filteredCrops {
    final query = _searchController.text.trim().toLowerCase();

    return cropDatabase.where((crop) {
      final matchesSeason = _selectedSeason == 'All' ||
          crop.season.toLowerCase().contains(_selectedSeason.toLowerCase());

      final matchesSearch = query.isEmpty ||
          crop.name.toLowerCase().contains(query) ||
          crop.regions.toLowerCase().contains(query) ||
          crop.soil.toLowerCase().contains(query) ||
          crop.season.toLowerCase().contains(query);

      return matchesSeason && matchesSearch;
    }).toList();
  }

  Color _seasonColor(String season) {
    if (season.contains('Kharif')) return Colors.green;
    if (season.contains('Rabi')) return Colors.orange;
    if (season.contains('Zaid')) return Colors.blue;
    return Colors.teal;
  }

  @override
  Widget build(BuildContext context) {
    final crops = _filteredCrops;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pan-India Crop Guide'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.agriculture, size: 36, color: Colors.green),
                  SizedBox(height: 10),
                  Text(
                    'Explore Indian Crops',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Find basic information about crop seasons, soil, water needs and cultivation across different Indian states.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search crop, state or soil...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Filter by season',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 9),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _seasons.map((season) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(season),
                      selected: _selectedSeason == season,
                      onSelected: (_) {
                        setState(() {
                          _selectedSeason = season;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              '${crops.length} crops found',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            if (crops.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 45, color: Colors.grey),
                      SizedBox(height: 10),
                      Text('No crops found. Try another search.'),
                    ],
                  ),
                ),
              )
            else
              ...crops.map((crop) {
                final color = _seasonColor(crop.season);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CropDetailScreen(crop: crop),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          Container(
                            height: 54,
                            width: 54,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.grass,
                              color: color,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  crop.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  crop.season,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  crop.duration,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 17),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Important: This crop guide provides general educational information. Suitable varieties, sowing dates, irrigation and crop practices vary by district, soil and local climate. Confirm decisions with your nearest Krishi Vigyan Kendra (KVK), State Agricultural University or agriculture department.',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// INDIVIDUAL CROP DETAILS
// ============================================================

class CropDetailScreen extends StatelessWidget {
  final CropInfo crop;

  const CropDetailScreen({
    super.key,
    required this.crop,
  });

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(crop.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1B5E20),
                    Color(0xFF66BB6A),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.agriculture,
                    size: 55,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    crop.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    crop.season,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Crop Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              crop.description,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 22),
            const Text(
              'Growing Requirements',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _infoRow(Icons.calendar_month, 'Season', crop.season),
            _infoRow(Icons.timelapse, 'Crop duration', crop.duration),
            _infoRow(Icons.landscape, 'Suitable soil', crop.soil),
            _infoRow(Icons.water_drop, 'Water requirement', crop.water),
            _infoRow(Icons.map, 'Major growing regions', crop.regions),
            const SizedBox(height: 10),
            const Text(
              'Basic Cultivation Guidance',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...crop.cultivation.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: Colors.green.withValues(alpha: 0.12),
                      child: Text(
                        '${entry.key + 1}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(height: 1.4),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'These are general cultivation points, not a district-specific crop prescription. Follow current local agricultural recommendations before making farming decisions.',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
