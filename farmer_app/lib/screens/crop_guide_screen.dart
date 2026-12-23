
import 'package:material_ui/material_ui.dart';

class CropInfo {
  final String name;
  final String season;
  final String soil;
  final String water;
  final String regions;
  final String duration;
  final String description;
  final List<String> practices;

  const CropInfo({
    required this.name,
    required this.season,
    required this.soil,
    required this.water,
    required this.regions,
    required this.duration,
    required this.description,
    required this.practices,
  });
}

const List<CropInfo> cropDatabase = [
  CropInfo(
    name: 'Rice',
    season: 'Kharif / Rabi (regional)',
    soil: 'Clayey loam, alluvial and other moisture-retentive soils',
    water: 'High water requirement in many systems; irrigation needs vary.',
    regions: 'West Bengal, Uttar Pradesh, Punjab, Odisha, Chhattisgarh, Assam and southern states',
    duration: 'Variety-dependent; commonly around 100–150 days.',
    description: 'Rice is an important food crop grown under irrigated and rainfed conditions across India.',
    practices: [
      'Select a variety recommended for your local region.',
      'Prepare the field according to the selected rice-growing method.',
      'Use suitable water management rather than keeping all fields continuously flooded.',
      'Monitor weeds, pests and crop health regularly.',
      'Harvest when grains reach the recommended maturity stage.',
    ],
  ),
  CropInfo(
    name: 'Wheat',
    season: 'Rabi',
    soil: 'Well-drained fertile loam and clay loam',
    water: 'Moderate; irrigation scheduling depends on soil and rainfall.',
    regions: 'Uttar Pradesh, Punjab, Haryana, Madhya Pradesh, Rajasthan and Bihar',
    duration: 'Generally around 110–150 days, depending on variety and region.',
    description: 'Wheat is a major winter cereal crop. It generally performs well during a cool growing period.',
    practices: [
      'Use certified seed of a locally recommended variety.',
      'Prepare a suitable seedbed before sowing.',
      'Sow within the locally recommended window.',
      'Manage irrigation around important crop growth stages.',
      'Monitor weeds and diseases throughout the crop cycle.',
    ],
  ),
  CropInfo(
    name: 'Maize',
    season: 'Kharif / Rabi / Zaid (regional)',
    soil: 'Well-drained fertile loam and sandy loam',
    water: 'Moderate; avoid waterlogging and moisture stress.',
    regions: 'Karnataka, Madhya Pradesh, Bihar, Telangana, Andhra Pradesh and Uttar Pradesh',
    duration: 'Often around 80–120 days, depending on variety.',
    description: 'Maize is grown for food, feed and industrial uses in several agricultural seasons.',
    practices: [
      'Choose a variety suitable for the intended season.',
      'Use a well-drained field and avoid standing water.',
      'Maintain suitable plant spacing.',
      'Provide moisture during important growth stages.',
      'Monitor fall armyworm and other pests using local agricultural advice.',
    ],
  ),
  CropInfo(
    name: 'Cotton',
    season: 'Kharif',
    soil: 'Deep black soils and suitable well-drained alluvial soils',
    water: 'Varies considerably between rainfed and irrigated cultivation.',
    regions: 'Gujarat, Maharashtra, Telangana, Rajasthan, Punjab, Haryana and Madhya Pradesh',
    duration: 'Long-duration crop; commonly around 150–200 days or more.',
    description: 'Cotton is an important fibre crop. Climate, soil drainage and local rainfall strongly influence cultivation.',
    practices: [
      'Select an approved variety suitable for the region.',
      'Check local sowing recommendations and soil moisture.',
      'Avoid waterlogging.',
      'Scout regularly for sucking pests and bollworms.',
      'Follow approved integrated pest management recommendations.',
    ],
  ),
  CropInfo(
    name: 'Soybean',
    season: 'Kharif',
    soil: 'Well-drained loam and suitable black soils',
    water: 'Mainly rainfall-dependent in many regions; sensitive to waterlogging.',
    regions: 'Madhya Pradesh, Maharashtra, Rajasthan, Karnataka and Telangana',
    duration: 'Usually around 90–120 days, depending on variety.',
    description: 'Soybean is an important oilseed and protein crop, commonly grown during the monsoon season.',
    practices: [
      'Use quality seed of a locally recommended variety.',
      'Sow with suitable soil moisture.',
      'Ensure proper field drainage.',
      'Follow locally recommended seed treatment and nutrient practices.',
      'Monitor insect pests and diseases regularly.',
    ],
  ),
  CropInfo(
    name: 'Sugarcane',
    season: 'Region-specific planting seasons',
    soil: 'Deep, fertile, well-drained loam and clay loam',
    water: 'High water requirement; irrigation planning is important.',
    regions: 'Uttar Pradesh, Maharashtra, Karnataka, Tamil Nadu, Bihar and Gujarat',
    duration: 'Long-duration crop; commonly around 10–18 months depending on region.',
    description: 'Sugarcane is a long-duration commercial crop. Planting seasons differ between tropical and subtropical regions.',
    practices: [
      'Use healthy, recommended planting material.',
      'Follow the planting season advised for your state.',
      'Plan irrigation according to soil and water availability.',
      'Maintain field drainage and weed control.',
      'Monitor crop health throughout the long growing period.',
    ],
  ),
  CropInfo(
    name: 'Chickpea (Gram)',
    season: 'Rabi',
    soil: 'Well-drained loam, sandy loam and suitable black soils',
    water: 'Generally low to moderate; avoid excess moisture.',
    regions: 'Madhya Pradesh, Maharashtra, Rajasthan, Uttar Pradesh and Karnataka',
    duration: 'Usually around 90–120 days, depending on variety.',
    description: 'Chickpea is an important pulse crop grown mainly during the winter season.',
    practices: [
      'Select a suitable variety for your location.',
      'Avoid sowing in waterlogged fields.',
      'Use recommended seed treatment practices.',
      'Monitor wilt, pod borer and other crop problems.',
      'Use irrigation only when locally recommended.',
    ],
  ),
  CropInfo(
    name: 'Groundnut',
    season: 'Kharif / Summer (regional)',
    soil: 'Friable, well-drained sandy loam and loam',
    water: 'Moderate; avoid waterlogging and severe moisture stress.',
    regions: 'Gujarat, Andhra Pradesh, Tamil Nadu, Karnataka, Rajasthan and Maharashtra',
    duration: 'Usually around 100–130 days, depending on variety.',
    description: 'Groundnut is an important oilseed crop grown in monsoon and irrigated summer seasons.',
    practices: [
      'Choose a suitable variety and season.',
      'Prepare loose, well-drained soil.',
      'Maintain adequate moisture during flowering and pod development.',
      'Monitor leaf diseases and insect pests.',
      'Harvest according to crop maturity indicators.',
    ],
  ),
  CropInfo(
    name: 'Pearl Millet (Bajra)',
    season: 'Kharif',
    soil: 'Sandy loam and light, well-drained soils',
    water: 'Relatively drought-tolerant; establishment still needs adequate moisture.',
    regions: 'Rajasthan, Gujarat, Haryana, Uttar Pradesh and Maharashtra',
    duration: 'Usually around 75–100 days, depending on variety.',
    description: 'Pearl millet is a hardy cereal crop suited to many dryland farming areas.',
    practices: [
      'Select a variety recommended for your rainfall zone.',
      'Sow when suitable monsoon moisture is available.',
      'Avoid overly dense sowing.',
      'Control weeds during early crop growth.',
      'Harvest when the grain reaches maturity.',
    ],
  ),
  CropInfo(
    name: 'Mustard',
    season: 'Rabi',
    soil: 'Well-drained loam and sandy loam',
    water: 'Generally low to moderate; depends on rainfall and soil moisture.',
    regions: 'Rajasthan, Haryana, Uttar Pradesh, Madhya Pradesh and Gujarat',
    duration: 'Usually around 100–140 days, depending on variety.',
    description: 'Mustard is an important oilseed crop grown mainly during the winter season.',
    practices: [
      'Choose a locally recommended variety.',
      'Prepare a fine, well-drained seedbed.',
      'Sow within the recommended regional window.',
      'Monitor aphids and important diseases.',
      'Harvest when pods mature and seeds develop the expected colour.',
    ],
  ),
];

class CropGuideScreen extends StatefulWidget {
  const CropGuideScreen({super.key});

  @override
  State<CropGuideScreen> createState() => _CropGuideScreenState();
}

class _CropGuideScreenState extends State<CropGuideScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _search = '';
  String _season = 'All';

  static const Color green = Color(0xFF267A3E);
  static const Color darkGreen = Color(0xFF174D2A);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CropInfo> get filteredCrops {
    return cropDatabase.where((crop) {
      final matchesSearch =
          crop.name.toLowerCase().contains(_search.toLowerCase()) ||
          crop.regions.toLowerCase().contains(_search.toLowerCase()) ||
          crop.soil.toLowerCase().contains(_search.toLowerCase());

      final matchesSeason = _season == 'All' ||
          crop.season.toLowerCase().contains(_season.toLowerCase());

      return matchesSearch && matchesSeason;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final crops = filteredCrops;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        title: const Text('Crop Guide'),
        backgroundColor: const Color(0xFFF5F8F2),
        foregroundColor: darkGreen,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [green, darkGreen],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.agriculture,
                          color: Colors.white,
                          size: 38,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Explore Indian Crops',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Find general crop information, growing seasons, soil preferences and cultivation guidance.',
                          style: TextStyle(
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _search = value.trim());
                    },
                    decoration: InputDecoration(
                      hintText: 'Search crop or state...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 17),

                  const Text(
                    'Filter by season',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    children: ['All', 'Kharif', 'Rabi', 'Zaid']
                        .map((season) {
                      final selected = _season == season;

                      return ChoiceChip(
                        label: Text(season),
                        selected: selected,
                        selectedColor: const Color(0xFFD5EBD8),
                        onSelected: (_) {
                          setState(() => _season = season);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    '${crops.length} crops found',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (crops.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 45,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No crops found. Try another search.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                  ...crops.map((crop) => _cropCard(crop)),

                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3D9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.brown,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Important: This is general India-wide guidance. Actual sowing dates, varieties, irrigation and nutrient needs vary by district, soil test, rainfall and local recommendations. Consult your Krishi Vigyan Kendra (KVK) or State Agricultural University before making crop decisions.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cropCard(CropInfo crop) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CropDetailScreen(crop: crop),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 54,
                width: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F1E3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.grass,
                  color: green,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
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
                      style: const TextStyle(
                        color: green,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      crop.soil,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 17,
                color: green,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CropDetailScreen extends StatelessWidget {
  final CropInfo crop;

  const CropDetailScreen({
    super.key,
    required this.crop,
  });

  static const Color green = Color(0xFF267A3E);

  Widget _detailSection(
    String heading,
    String value,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green, size: 24),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black87,
                    height: 1.5,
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        title: Text(crop.name),
        backgroundColor: const Color(0xFFF5F8F2),
        foregroundColor: const Color(0xFF174D2A),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2F1E3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.eco,
                          size: 45,
                          color: green,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          crop.name,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF174D2A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          crop.description,
                          style: const TextStyle(height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Crop Information',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 13),

                  _detailSection(
                    'Growing Season',
                    crop.season,
                    Icons.calendar_month,
                  ),
                  _detailSection(
                    'Suitable Soil',
                    crop.soil,
                    Icons.landscape,
                  ),
                  _detailSection(
                    'Water Requirement',
                    crop.water,
                    Icons.water_drop,
                  ),
                  _detailSection(
                    'Growing Regions',
                    crop.regions,
                    Icons.location_on,
                  ),
                  _detailSection(
                    'Typical Crop Duration',
                    crop.duration,
                    Icons.timelapse,
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Cultivation Guidance',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...crop.practices.asMap().entries.map((entry) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: const Color(0xFFE2F1E3),
                            child: Text(
                              '${entry.key + 1}',
                              style: const TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: const TextStyle(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3D9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'These details are introductory guidance, not a district-specific crop recommendation. Confirm the variety, sowing window and crop management plan with your local KVK or State Agricultural University.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
