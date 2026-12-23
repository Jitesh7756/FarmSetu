
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../services/disease_detection_service.dart';

class DiseaseDetectionScreen extends StatefulWidget {
  const DiseaseDetectionScreen({super.key});

  @override
  State<DiseaseDetectionScreen> createState() =>
      _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState
    extends State<DiseaseDetectionScreen> {
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  bool _isUploading = false;
  Map<String, dynamic>? _result;
  String? _errorMessage;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
        _result = null;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to select image: $e';
      });
    }
  }

  Future<void> _analyseImage() async {
    if (_selectedImage == null || _imageBytes == null) return;

    setState(() {
      _isUploading = true;
      _result = null;
      _errorMessage = null;
    });

    try {
      final response = await DiseaseDetectionService.uploadImage(
        filename: _selectedImage!.name,
        imageBytes: _imageBytes!,
      );

      if (!mounted) return;

      setState(() {
        _result = response;
        _isUploading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isUploading = false;
      });
    }
  }

  Widget _buildTopPredictions() {
    final rawPredictions = _result?['top_predictions'];

    if (rawPredictions is! List || rawPredictions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Other closest model matches',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ...rawPredictions.skip(1).map((item) {
          if (item is! Map) return const SizedBox.shrink();

          final label = item['label']?.toString() ?? 'Unknown';
          final score = item['confidence']?.toString() ?? '0';

          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                Expanded(child: Text(label)),
                Text('$score%'),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildResult() {
    if (_result == null) return const SizedBox.shrink();

    final status = _result!['analysis_status']?.toString() ?? '';
    final isAvailable = status == 'prediction_available';

    final prediction =
        _result!['prediction']?.toString() ?? 'Not available';

    final confidence =
        _result!['confidence']?.toString() ?? '0';

    final secondPrediction =
        _result!['second_prediction']?.toString() ?? '';

    final secondConfidence =
        _result!['second_confidence']?.toString() ?? '';

    final analysisMessage =
        _result!['analysis_message']?.toString() ?? '';

    final modelNotice =
        _result!['model_notice']?.toString() ?? '';

    final thresholdNotice =
        _result!['threshold_notice']?.toString() ?? '';

    final modelName =
        _result!['model_name']?.toString() ?? 'AI classification model';

    return Card(
      color: (isAvailable ? Colors.green : Colors.orange)
          .withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isAvailable
                      ? Icons.info_outline
                      : Icons.warning_amber,
                  color: isAvailable ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    isAvailable
                        ? 'AI Screening Suggestion'
                        : 'Uncertain Classification',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text(
              isAvailable
                  ? 'Most likely supported class'
                  : 'Closest supported class — NOT a diagnosis',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),

            Text(
              prediction,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),
            Text('Model confidence score: $confidence%'),
            const SizedBox(height: 10),
            Text('Second closest class: $secondPrediction'),
            Text('Second class score: $secondConfidence%'),

            _buildTopPredictions(),

            const SizedBox(height: 16),
            const Divider(),

            Text(
              analysisMessage,
              style: const TextStyle(height: 1.5),
            ),

            const SizedBox(height: 14),
            Text(
              'Model: $modelName',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),

            if (modelNotice.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                modelNotice,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],

            if (thresholdNotice.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                thresholdNotice,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],

            const SizedBox(height: 14),
            const Divider(),

            const Text(
              'Important safety guidance',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'This result is for preliminary screening and educational '
              'purposes only. It is not a confirmed diagnosis. Do not '
              'apply pesticides, chemicals or other treatments based '
              'only on this result. Consult a local agricultural officer '
              'or qualified plant pathologist before taking action.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Disease Detection'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.document_scanner,
                size: 65,
                color: Colors.green,
              ),
              const SizedBox(height: 12),

              const Text(
                'AI Crop Disease Screening',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Upload a clear leaf photograph for preliminary '
                'AI classification.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),

              const SizedBox(height: 22),

              Container(
                height: 250,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.06),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.4),
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _imageBytes == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 65,
                            color: Colors.green,
                          ),
                          SizedBox(height: 12),
                          Text('Your selected image will appear here'),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(
                          _imageBytes!,
                          fit: BoxFit.contain,
                          width: double.infinity,
                        ),
                      ),
              ),

              const SizedBox(height: 18),

              OutlinedButton.icon(
                onPressed: _isUploading
                    ? null
                    : () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose from Gallery'),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: _isUploading
                    ? null
                    : () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take a Photo'),
              ),

              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: _isUploading || _selectedImage == null
                    ? null
                    : _analyseImage,
                icon: _isUploading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.analytics),
                label: Text(
                  _isUploading ? 'Analysing...' : 'Analyse Crop Image',
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.red.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),
              _buildResult(),
              const SizedBox(height: 18),

              const Text(
                'Model training categories include apple, blueberry, '
                'cherry, corn, grape, orange, peach, bell pepper, potato, '
                'raspberry, soybean, squash, strawberry and tomato. '
                'This list describes the model training categories; '
                'it does not mean every disease or field condition '
                'in these crops can be identified.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
