
import 'package:material_ui/material_ui.dart';

class SeasonalFarmingScreen extends StatefulWidget {
  const SeasonalFarmingScreen({super.key});

  @override
  State<SeasonalFarmingScreen> createState() => _SeasonalFarmingScreenState();
}

class _SeasonalFarmingScreenState extends State<SeasonalFarmingScreen> {
  String _season = 'Kharif';
  String _crop = 'Rice';

  final List<String> _crops = [
    'Rice',
    'Wheat',
    'Maize',
    'Cotton',
    'Soybean',
    'Sugarcane',
    'Chickpea',
    'Groundnut',
    'Pearl Millet (Bajra)',
    'Mustard',
  ];

  final Map<String, Map<String, String>> _seasons = {
    'Kharif': {
      'subtitle': 'Monsoon season',
      'period': 'Generally June to October',
      'weather': 'Warm weather and southwest monsoon rainfall.',
      'water': 'Rainfall is an important water source. Check field drainage during heavy rain and soil moisture during dry spells.',
      'preparation': 'Prepare fields according to the crop and local soil conditions. Check seed quality, drainage and access to suitable farm inputs before sowing.',
      'precautions': 'Watch for delayed or uneven rainfall, waterlogging, erosion, weeds and increased pest or disease pressure in humid conditions.',
      'crops': 'Common examples include rice, maize, soybean, cotton, groundnut, pearl millet and several pulses.',
    },
    'Rabi': {
      'subtitle': 'Winter season',
      'period': 'Generally October to March',
      'weather': 'Cooler growing conditions, with warmer weather towards maturity.',
      'water': 'Plan irrigation according to soil moisture, crop stage, rainfall and water availability. Avoid water stress during sensitive growth stages.',
      'preparation': 'Check residual soil moisture, prepare a suitable seedbed and arrange quality seed and other inputs before sowing.',
      'precautions': 'Monitor changing temperatures, frost where relevant, unseasonal rain, weeds and crop diseases.',
      'crops': 'Common examples include wheat, chickpea, mustard, barley and peas.',
    },
    'Zaid': {
      'subtitle': 'Short summer season',
      'period': 'Generally March to June',
      'weather': 'Hotter and often drier conditions between the main winter and monsoon seasons.',
      'water': 'Assured irrigation is important for many Zaid crops. Check water availability before selecting a crop and use water efficiently.',
      'preparation': 'Choose suitable short-duration crops and varieties. Check soil moisture, irrigation arrangements and the time available before the monsoon.',
      'precautions': 'Watch for heat stress, rapid moisture loss, water shortages and pest activity. Avoid planting without a reliable water plan.',
      'crops': 'Common examples include summer moong, watermelon, muskmelon, cucumber and some vegetables.',
    },
  };

  final Map<String, String> _cropSeasonAdvice = {
    'Rice': 'Rice is commonly grown during Kharif in many regions, but irrigated and local systems may support other seasons. Consider water availability, variety duration and local planting recommendations.',
    'Wheat': 'Wheat is mainly a Rabi crop. Plan sowing according to the local recommended window, suitable soil moisture, variety and irrigation availability.',
    'Maize': 'Maize can be grown in more than one season depending on the region. Select a suitable variety and check rainfall or irrigation availability before planting.',
    'Cotton': 'Cotton is commonly associated with Kharif. Plan according to local rainfall, soil drainage, variety duration and regional agricultural recommendations.',
    'Soybean': 'Soybean is commonly grown during Kharif. Timely sowing with suitable soil moisture and good drainage is important.',
    'Sugarcane': 'Sugarcane is a long-duration crop and does not fit neatly into only one short season. Planting windows vary by region and local production system.',
    'Chickpea': 'Chickpea is mainly a Rabi pulse crop. Check soil moisture, drainage, suitable variety and local sowing recommendations.',
    'Groundnut': 'Groundnut can be grown in different seasons in suitable regions. Plan around rainfall, irrigation, soil type and local variety recommendations.',
    'Pearl Millet (Bajra)': 'Pearl millet is commonly grown during Kharif in rainfed regions. Choose a locally suitable variety and plan around monsoon onset and soil moisture.',
    'Mustard': 'Mustard is mainly a Rabi oilseed crop. Check local sowing time, soil moisture and regional variety recommendations.',
  };

  String get _selectedSeasonAdvice => _seasons[_season]!['preparation']!;

  IconData get _seasonIcon {
    switch (_season) {
      case 'Kharif':
        return Icons.cloud;
      case 'Rabi':
        return Icons.ac_unit;
      default:
        return Icons.wb_sunny;
    }
  }

  Color get _seasonColor {
    switch (_season) {
      case 'Kharif':
        return Colors.green;
      case 'Rabi':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final season = _seasons[_season]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seasonal Farming Guide'),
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
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.calendar_month, color: Colors.white, size: 36),
                  SizedBox(height: 10),
                  Text(
                    'Plan your farming season',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Understand seasonal conditions and prepare your farm at the right time.',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              '1. Select a farming season',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _season,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_month),
              ),
              items: const [
                DropdownMenuItem(value: 'Kharif', child: Text('Kharif - Monsoon')),
                DropdownMenuItem(value: 'Rabi', child: Text('Rabi - Winter')),
                DropdownMenuItem(value: 'Zaid', child: Text('Zaid - Summer')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _season = value);
              },
            ),
            const SizedBox(height: 18),

            const Text(
              '2. Select a crop',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _crop,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.grass),
              ),
              items: _crops.map((crop) {
                return DropdownMenuItem(value: crop, child: Text(crop));
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _crop = value);
              },
            ),
            const SizedBox(height: 18),

            Card(
              color: _seasonColor.withValues(alpha: 0.10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: _seasonColor.withValues(alpha: 0.15),
                      child: Icon(_seasonIcon, color: _seasonColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '_season',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(season['subtitle']!),
                          const SizedBox(height: 4),
                          Text(
                            season['period']!,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _infoCard(
              icon: Icons.cloud,
              title: 'Seasonal weather',
              text: season['weather']!,
              color: Colors.blue,
            ),
            _infoCard(
              icon: Icons.water_drop,
              title: 'Water management',
              text: season['water']!,
              color: Colors.cyan,
            ),
            _infoCard(
              icon: Icons.agriculture,
              title: 'Field preparation',
              text: _selectedSeasonAdvice,
              color: Colors.brown,
            ),
            _infoCard(
              icon: Icons.grass,
              title: 'Common crops in this season',
              text: season['crops']!,
              color: Colors.green,
            ),
            _infoCard(
              icon: Icons.lightbulb_outline,
              title: 'Seasonal precautions',
              text: season['precautions']!,
              color: Colors.orange,
            ),
            _infoCard(
              icon: Icons.eco,
              title: 'Selected crop: $_crop',
              text: _cropSeasonAdvice[_crop]!,
              color: Colors.teal,
            ),

            const SizedBox(height: 8),
            const Text(
              'Season preparation checklist',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _checkItem('Review local weather and rainfall information'),
            _checkItem('Check soil condition and field drainage'),
            _checkItem('Arrange suitable quality seeds'),
            _checkItem('Review soil test and nutrient requirements'),
            _checkItem('Plan irrigation and water availability'),
            _checkItem('Inspect farm tools and equipment'),
            _checkItem('Plan weed, pest and disease monitoring'),
            _checkItem('Check local agricultural advisories before sowing'),

            const SizedBox(height: 12),
            Card(
              color: Colors.amber.withValues(alpha: 0.13),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Regional variation matters',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Season periods and crop suitability are general examples for India. Actual sowing and harvesting dates differ by state, district, rainfall, irrigation, soil, variety and local farming practices. Some crops can be grown in more than one season. Sugarcane is a long-duration crop. Confirm your crop calendar with the local Krishi Vigyan Kendra or Agriculture Department.',
                      style: TextStyle(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Seasonal guidance is educational and should be combined with current local weather forecasts and official agricultural advisories.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String text,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(text, style: const TextStyle(height: 1.45)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _checkItem(String text) {
    return Card(
      margin: const EdgeInsets.only(bottom: 7),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.check_circle_outline, color: Colors.green),
        title: Text(text),
      ),
    );
  }
}
