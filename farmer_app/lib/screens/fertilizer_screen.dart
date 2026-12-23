
import 'package:material_ui/material_ui.dart';

class FertilizerScreen extends StatefulWidget {
  const FertilizerScreen({super.key});

  @override
  State<FertilizerScreen> createState() => _FertilizerScreenState();
}

class _FertilizerScreenState extends State<FertilizerScreen> {
  String _selectedCrop = 'Rice';
  String _selectedStage = 'Before sowing';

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

  final List<String> _stages = [
    'Before sowing',
    'Early growth',
    'Vegetative growth',
    'Flowering',
    'Fruiting / grain filling',
    'Before harvest',
  ];

  final Map<String, Map<String, String>> _cropGuidance = {
    'Rice': {
      'focus': 'Nitrogen, phosphorus and potassium',
      'note': 'Nutrient planning should consider the rice variety, field type, water management and previous crop. Avoid applying nitrogen immediately before heavy rain.',
      'organic': 'Well-decomposed farmyard manure or compost can be included in the nutrient plan.',
    },
    'Wheat': {
      'focus': 'Balanced nitrogen, phosphorus and potassium',
      'note': 'Nutrient needs depend on sowing time, variety, irrigation and soil fertility. Nitrogen is commonly managed in planned applications rather than one large application.',
      'organic': 'Use well-decomposed compost or farmyard manure as part of integrated nutrient management.',
    },
    'Maize': {
      'focus': 'Nitrogen, phosphorus and potassium',
      'note': 'Maize has changing nutrient needs as it grows. Plan nutrient availability around early growth and rapid vegetative development. Avoid fertilizer loss through runoff.',
      'organic': 'Compost and properly decomposed farmyard manure can support soil organic matter.',
    },
    'Cotton': {
      'focus': 'Balanced nitrogen, phosphorus and potassium',
      'note': 'Avoid excessive nitrogen because it can encourage excess vegetative growth. Nutrient planning should consider soil type, rainfall, irrigation and crop growth.',
      'organic': 'Use compost, farmyard manure and crop-residue management to support soil health.',
    },
    'Soybean': {
      'focus': 'Phosphorus, potassium and crop-specific nitrogen management',
      'note': 'Soybean is a legume. Its nutrient plan should account for nodulation, seed treatment recommendations and soil-test results. Do not assume extra nitrogen is always needed.',
      'organic': 'Use suitable legume-compatible biofertilizer only according to its label and local agricultural advice.',
    },
    'Sugarcane': {
      'focus': 'Nitrogen, phosphorus, potassium and organic matter',
      'note': 'Sugarcane is a long-duration crop. Nutrient planning and split applications should follow local recommendations and the crop cycle.',
      'organic': 'Well-decomposed farmyard manure, compost and suitable press mud may be considered where locally recommended.',
    },
    'Chickpea': {
      'focus': 'Phosphorus, sulphur and balanced crop nutrition',
      'note': 'Chickpea is a pulse crop. Nutrient needs depend on soil fertility, nodulation and local recommendations. Avoid unnecessary nitrogen application.',
      'organic': 'Use suitable Rhizobium inoculant only as recommended for the crop and region.',
    },
    'Groundnut': {
      'focus': 'Calcium, phosphorus, potassium and sulphur',
      'note': 'Groundnut nutrient management should consider soil type, pegging and pod development. Calcium availability near the pod zone can be important; follow local advice.',
      'organic': 'Compost and well-decomposed farmyard manure can support soil structure and organic matter.',
    },
    'Pearl Millet (Bajra)': {
      'focus': 'Balanced nitrogen and phosphorus',
      'note': 'Nutrient planning depends on rainfall, soil fertility and variety. Avoid applying fertilizer when heavy rain may cause runoff.',
      'organic': 'Use compost, farmyard manure and crop residues where practical.',
    },
    'Mustard': {
      'focus': 'Nitrogen, phosphorus, sulphur and potassium',
      'note': 'Sulphur can be important for oilseed crops. Confirm soil status before choosing a sulphur-containing fertilizer.',
      'organic': 'Include suitable organic manure and crop-residue management in the soil fertility plan.',
    },
  };

  String get _stageAdvice {
    switch (_selectedStage) {
      case 'Before sowing':
        return 'Review the latest soil test report. Plan basal nutrients and incorporate well-decomposed organic manure according to local recommendations.';
      case 'Early growth':
        return 'Check seedling establishment and soil moisture. Apply only the nutrients scheduled for this stage; keep fertilizer away from direct contact with seeds.';
      case 'Vegetative growth':
        return 'Observe plant growth and leaf colour. Follow the crop-specific schedule for any planned top-dressing. Avoid excess nitrogen.';
      case 'Flowering':
        return 'Avoid unnecessary fertilizer application. Maintain suitable soil moisture and follow local advice for nutrients required during flowering.';
      case 'Fruiting / grain filling':
        return 'Monitor crop development and water availability. Apply additional nutrients only if the crop schedule or a confirmed deficiency requires them.';
      default:
        return 'Avoid late, unnecessary fertilizer applications. Focus on crop maturity, field hygiene and planning soil testing for the next season.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final guidance = _cropGuidance[_selectedCrop]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fertilizer Guidance'),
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
                    'Feed your soil, support your crop',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Explore basic nutrient guidance for common Indian crops.',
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
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _selectedCrop,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.grass),
              ),
              items: _crops.map((crop) {
                return DropdownMenuItem(
                  value: crop,
                  child: Text(crop),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCrop = value);
                }
              },
            ),
            const SizedBox(height: 20),

            const Text(
              '2. Select crop growth stage',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _selectedStage,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.timeline),
              ),
              items: _stages.map((stage) {
                return DropdownMenuItem(
                  value: stage,
                  child: Text(stage),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStage = value);
                }
              },
            ),
            const SizedBox(height: 20),

            _sectionCard(
              icon: Icons.science,
              title: 'Nutrient focus',
              content: guidance['focus']!,
              color: Colors.green,
            ),
            _sectionCard(
              icon: Icons.calendar_month,
              title: 'Guidance for selected stage',
              content: _stageAdvice,
              color: Colors.blue,
            ),
            _sectionCard(
              icon: Icons.agriculture,
              title: 'Crop-specific information',
              content: guidance['note']!,
              color: Colors.orange,
            ),
            _sectionCard(
              icon: Icons.compost,
              title: 'Organic nutrient options',
              content: guidance['organic']!,
              color: Colors.teal,
            ),

            const SizedBox(height: 8),
            const Text(
              'Understand NPK',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _nutrientTile(
              'N',
              'Nitrogen',
              'Supports leafy and vegetative growth.',
              Colors.green,
            ),
            _nutrientTile(
              'P',
              'Phosphorus',
              'Supports root development and energy transfer.',
              Colors.deepOrange,
            ),
            _nutrientTile(
              'K',
              'Potassium',
              'Supports water regulation and overall plant function.',
              Colors.blue,
            ),

            const SizedBox(height: 12),
            Card(
              color: Colors.amber.withValues(alpha: 0.12),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Important fertilizer safety',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      '• Do not use a fixed fertilizer dose for every field.\n'
                      '• Get your soil tested and follow your Soil Health Card.\n'
                      '• Follow the fertilizer packet label and local crop recommendations.\n'
                      '• Do not mix fertilizers or chemicals unless the label or an expert confirms compatibility.\n'
                      '• Store fertilizers safely, away from children, animals, food and drinking water.\n'
                      '• Avoid application before heavy rain or into water bodies.',
                      style: TextStyle(height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: Text(
                  'This screen provides general educational information, not an exact fertilizer prescription. The correct fertilizer type and quantity depend on soil test results, crop variety, location, season, irrigation and previous applications. Consult your nearest Krishi Vigyan Kendra (KVK) or State Agricultural University for field-specific advice.',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String content,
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
                  Text(content, style: const TextStyle(height: 1.45)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nutrientTile(
    String symbol,
    String name,
    String description,
    Color color,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Text(
            symbol,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }
}
