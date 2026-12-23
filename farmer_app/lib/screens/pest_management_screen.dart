
import 'package:material_ui/material_ui.dart';

class PestManagementScreen extends StatefulWidget {
  const PestManagementScreen({super.key});

  @override
  State<PestManagementScreen> createState() => _PestManagementScreenState();
}

class _PestManagementScreenState extends State<PestManagementScreen> {
  String _crop = 'Rice';
  String _problem = 'Insects on leaves';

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

  final List<String> _problems = [
    'Insects on leaves',
    'Leaves turning yellow or brown',
    'Holes or chewed leaves',
    'Wilting or drying plants',
    'Spots, patches or unusual growth',
    'Damaged stems or roots',
    'Unknown symptoms',
  ];

  final Map<String, String> _cropNotes = {
    'Rice': 'Inspect leaves, stems and the base of plants. Look for leaf damage, dead or drying central shoots, discoloured patches and unusual insect activity. Check water management and field conditions.',
    'Wheat': 'Inspect leaves and stems regularly. Look for unusual spots, rust-like powder, yellowing, aphids and uneven crop growth. Check the underside of leaves too.',
    'Maize': 'Check the whorl, leaves, stems and ears. Look for feeding damage, caterpillars, holes, frass and discoloured patches. Inspect plants across different parts of the field.',
    'Cotton': 'Inspect the underside of leaves, tender shoots, squares and bolls. Look for sucking insects, sticky deposits, leaf curling, holes and damaged fruiting parts.',
    'Soybean': 'Inspect leaves, stems and pods. Look for leaf-feeding insects, defoliation, yellowing, spots and pod damage. Check whether beneficial insects are also present.',
    'Sugarcane': 'Inspect the base of shoots, stems and leaf joints. Look for dead hearts, holes, frass, drying leaves and unusual stalk damage.',
    'Chickpea': 'Inspect leaves, flowers and developing pods. Look for caterpillars, pod holes, wilting and unusual leaf spots. Check plants throughout the field.',
    'Groundnut': 'Inspect leaves, stems and the soil near plants. Look for leaf-feeding damage, spots, wilting and unusual drying. Check plant health before assuming a pest problem.',
    'Pearl Millet (Bajra)': 'Inspect leaves, stems and developing earheads. Look for feeding damage, discolouration, unusual spots and poor plant growth.',
    'Mustard': 'Inspect tender shoots, leaves, flowers and pods. Look for clusters of small insects, leaf curling, feeding damage and unusual spots.',
  };

  String get _problemAdvice {
    switch (_problem) {
      case 'Insects on leaves':
        return 'Check both sides of leaves and tender shoots. Observe whether insects are actually causing damage. Preserve helpful insects such as ladybird beetles, lacewings and parasitoids. Use locally recommended traps or biological controls when suitable.';
      case 'Leaves turning yellow or brown':
        return 'Yellowing can result from pests, diseases, nutrient deficiency, water stress or soil problems. Check whether the pattern is on older or younger leaves, inspect roots and compare affected plants with healthy plants. Do not spray pesticides based on colour alone.';
      case 'Holes or chewed leaves':
        return 'Inspect leaves, the plant whorl and nearby soil for caterpillars, eggs, larvae or droppings. Remove a small number of visibly affected parts where practical. Use crop-appropriate mechanical or biological controls recommended locally.';
      case 'Wilting or drying plants':
        return 'Check soil moisture, drainage, roots and stem bases. Wilting may be caused by water stress, root damage, disease or other conditions. Avoid assuming it is an insect problem. Seek diagnosis if several plants are affected.';
      case 'Spots, patches or unusual growth':
        return 'Record where spots occur and whether they spread. Check both leaf surfaces and inspect nearby plants. Avoid touching or moving infected plant material between fields. Ask an agricultural expert to identify the cause before treatment.';
      case 'Damaged stems or roots':
        return 'Inspect the stem base, roots and soil around affected plants. Look for holes, tunnelling, rotting, cut stems or root injury. Compare several affected and healthy plants and seek local expert identification.';
      default:
        return 'Take clear photographs of the whole plant and close-up symptoms. Record the crop, village, date, crop age, recent weather and how quickly the problem is spreading. Get the problem identified by a KVK or agriculture officer before applying any treatment.';
    }
  }

  final List<Map<String, String>> _ipmSteps = [
    {
      'title': '1. Monitor the field',
      'description': 'Inspect plants regularly. Check affected and healthy areas, leaf undersides, stems and soil near the roots. Record changes.',
    },
    {
      'title': '2. Identify the actual cause',
      'description': 'Distinguish insect damage, disease symptoms, nutrient problems and water stress. Do not decide on a pesticide from one symptom alone.',
    },
    {
      'title': '3. Use preventive practices',
      'description': 'Follow suitable crop rotation, timely sowing, field sanitation, resistant varieties where available and balanced crop nutrition.',
    },
    {
      'title': '4. Prefer suitable non-chemical controls',
      'description': 'Where recommended, use mechanical removal, suitable traps, biological controls and conservation of natural enemies.',
    },
    {
      'title': '5. Use chemicals only when justified',
      'description': 'Get a confirmed recommendation for the crop and target problem. Use only a legally registered product as directed on its label.',
    },
    {
      'title': '6. Monitor after action',
      'description': 'Check whether the problem is improving. Avoid repeating treatments without reassessing the cause and effectiveness.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pest & Disease Management'),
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
                  Icon(Icons.shield, color: Colors.white, size: 36),
                  SizedBox(height: 10),
                  Text(
                    'Protect crops the smarter way',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Recognize warning signs and explore responsible crop protection practices.',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Select your crop',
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
              'What are you observing?',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _problem,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              items: _problems.map((problem) {
                return DropdownMenuItem(
                  value: problem,
                  child: Text(problem),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _problem = value);
              },
            ),
            const SizedBox(height: 18),

            _infoCard(
              icon: Icons.visibility,
              title: 'What to inspect in $_crop',
              text: _cropNotes[_crop]!,
              color: Colors.green,
            ),
            _infoCard(
              icon: Icons.lightbulb_outline,
              title: 'Suggested next steps',
              text: _problemAdvice,
              color: Colors.blue,
            ),

            const SizedBox(height: 8),
            const Text(
              'Integrated Pest Management (IPM)',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              'Use a combination of monitoring, prevention and suitable controls instead of depending only on pesticides.',
              style: TextStyle(height: 1.4),
            ),
            const SizedBox(height: 10),

            ..._ipmSteps.map((step) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.eco, color: Colors.green),
                  ),
                  title: Text(
                    step['title']!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      step['description']!,
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                ),
              );
            }),

            Card(
              color: Colors.amber.withValues(alpha: 0.14),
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
                            'Pesticide safety',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 9),
                    Text(
                      '• Never use an unidentified or unapproved pesticide.\n'
                      '• Follow the product label and locally approved crop-specific advice.\n'
                      '• Use the protective equipment specified on the label.\n'
                      '• Do not spray in strong wind or when rain is expected, if the label advises against it.\n'
                      '• Keep people and animals away as directed by the label.\n'
                      '• Never reuse pesticide containers or dispose of residues in ponds, wells or drains.',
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
                  'Important: This guide provides general educational information. It does not diagnose a pest or disease and does not prescribe a pesticide. Similar symptoms can have different causes. For severe, spreading or uncertain problems, contact your nearest Krishi Vigyan Kendra (KVK), State Agriculture Department or qualified agricultural expert.',
                  style: TextStyle(fontSize: 12, height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Guidance basis: ICAR and National Institute of Plant Health Management (NIPHM) Integrated Pest Management resources.',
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
}