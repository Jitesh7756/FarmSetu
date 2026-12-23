
import 'package:material_ui/material_ui.dart';

class CropCareScreen extends StatefulWidget {
  const CropCareScreen({super.key});

  @override
  State<CropCareScreen> createState() => _CropCareScreenState();
}

class _CropCareScreenState extends State<CropCareScreen> {
  String _crop = 'Rice';
  String _topic = 'Irrigation';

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

  final List<String> _topics = [
    'Irrigation',
    'Soil health',
    'Sunlight',
    'Weed management',
    'Routine maintenance',
  ];

  final Map<String, String> _cropNotes = {
    'Rice':
        'Observe field water levels and crop growth regularly. Avoid unnecessary water use and maintain suitable drainage. Check for weeds and damaged or discoloured plants.',
    'Wheat':
        'Monitor soil moisture and crop growth, especially around important growth stages. Avoid waterlogging. Check for weeds and unusual leaf discolouration.',
    'Maize':
        'Monitor moisture around the root zone and avoid prolonged waterlogging. Check the field for weeds, weak plants and damage around the whorl.',
    'Cotton':
        'Monitor soil moisture without over-irrigating. Keep the field well drained and inspect leaves, shoots, squares and bolls during routine field visits.',
    'Soybean':
        'Avoid waterlogging and monitor soil moisture, particularly during flowering and pod development. Inspect plants for weeds, leaf damage and poor nodulation.',
    'Sugarcane':
        'Monitor moisture throughout the long crop cycle and maintain suitable drainage. Check the base of shoots, stems and leaves during field inspections.',
    'Chickpea':
        'Avoid excessive irrigation and waterlogging. Monitor soil moisture and weeds, and inspect plants during flowering and pod development.',
    'Groundnut':
        'Maintain suitable soil moisture and drainage. Pay attention to field conditions during pegging and pod development. Avoid disturbing developing pods unnecessarily.',
    'Pearl Millet (Bajra)':
        'Monitor soil moisture according to rainfall and crop stage. Avoid waterlogging and inspect young plants for weeds and uneven establishment.',
    'Mustard':
        'Monitor soil moisture and drainage. Inspect plants during flowering and pod formation, and control weeds before they compete strongly with the crop.',
  };

  String get _topicAdvice {
    switch (_topic) {
      case 'Irrigation':
        return 'Check soil moisture before watering. Consider crop type, growth stage, soil texture, rainfall and local weather. Water near the root zone where practical. Avoid both prolonged waterlogging and unnecessary irrigation.';
      case 'Soil health':
        return 'Use a soil test to understand soil pH and nutrient status. Maintain organic matter with suitable compost or well-decomposed farmyard manure. Avoid soil compaction and prevent erosion. Follow local recommendations for soil amendments.';
      case 'Sunlight':
        return 'Most field crops need adequate sunlight for healthy growth. Choose a suitable planting location and spacing according to the crop variety. Avoid unnecessary shading and monitor plants for weak, stretched or uneven growth.';
      case 'Weed management':
        return 'Inspect fields early and regularly. Remove weeds at suitable crop stages using locally recommended methods. Use crop rotation, timely sowing, mulching where suitable and clean field practices. Avoid allowing weeds to produce and spread seeds.';
      default:
        return 'Walk through the field regularly. Check leaves, stems, roots and developing flowers, fruits or grains. Remove severely damaged plant material where appropriate, maintain field hygiene and record unusual changes for follow-up.';
    }
  }

  IconData get _topicIcon {
    switch (_topic) {
      case 'Irrigation':
        return Icons.water_drop;
      case 'Soil health':
        return Icons.terrain;
      case 'Sunlight':
        return Icons.wb_sunny;
      case 'Weed management':
        return Icons.grass;
      default:
        return Icons.agriculture;
    }
  }

  Color get _topicColor {
    switch (_topic) {
      case 'Irrigation':
        return Colors.blue;
      case 'Soil health':
        return Colors.brown;
      case 'Sunlight':
        return Colors.orange;
      case 'Weed management':
        return Colors.green;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Care Guidance'),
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
                  Icon(Icons.eco, color: Colors.white, size: 36),
                  SizedBox(height: 10),
                  Text(
                    'Healthy crops start with good care',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Explore practical crop-care topics and field maintenance guidance.',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              '1. Select your crop',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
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

            const Text(
              '2. Choose a care topic',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _topic,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tips_and_updates),
              ),
              items: _topics.map((topic) {
                return DropdownMenuItem(value: topic, child: Text(topic));
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _topic = value);
              },
            ),
            const SizedBox(height: 18),

            _infoCard(
              icon: Icons.agriculture,
              title: 'Care notes for $_crop',
              text: _cropNotes[_crop]!,
              color: Colors.green,
            ),
            _infoCard(
              icon: _topicIcon,
              title: _topic,
              text: _topicAdvice,
              color: _topicColor,
            ),

            const SizedBox(height: 8),
            const Text(
              'Daily field-care checklist',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              'Use these checks during regular farm visits.',
              style: TextStyle(height: 1.4),
            ),
            const SizedBox(height: 10),

            _checkItem(
              Icons.water_drop,
              'Check soil moisture',
              'Look for overly dry soil or standing water.',
            ),
            _checkItem(
              Icons.grass,
              'Inspect weeds',
              'Check whether weeds are competing with the crop.',
            ),
            _checkItem(
              Icons.visibility,
              'Observe plant health',
              'Look for unusual colour changes, spots or wilting.',
            ),
            _checkItem(
              Icons.bug_report,
              'Inspect for pests',
              'Check leaves, stems and the underside of leaves.',
            ),
            _checkItem(
              Icons.terrain,
              'Check field conditions',
              'Look for erosion, waterlogging and soil compaction.',
            ),
            _checkItem(
              Icons.note_alt,
              'Record observations',
              'Note the date, crop stage and any unusual changes.',
            ),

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
                            'Important',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Watering, sunlight and soil requirements vary with crop variety, growth stage, soil type, season and local weather. This is general educational guidance, not a fixed irrigation schedule or soil-treatment prescription. Follow local agricultural recommendations.',
                      style: TextStyle(height: 1.5),
                    ),
                  ],
                ),
              ),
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

  Widget _checkItem(IconData icon, String title, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withValues(alpha: 0.12),
          child: Icon(icon, color: Colors.green),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
      ),
    );
  }
}
