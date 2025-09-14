import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/utils/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/crop_recommendation.dart';
import '../../widgets/recommendation_card.dart';
import '../../widgets/filter_chips.dart';

class CropRecommendationScreen extends StatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  State<CropRecommendationScreen> createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  List<CropRecommendation> _recommendations = [];
  bool _isLoading = false;
  String _selectedSeason = 'Kharif';
  String _selectedSoilType = 'Alluvial';
  double _farmSize = 1.0;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
      });
      _getRecommendations();
    } catch (e) {
      // Use default location if can't get current position
      _getRecommendations();
    }
  }

  Future<void> _getRecommendations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call - replace with actual service
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _recommendations = _getMockRecommendations();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<CropRecommendation> _getMockRecommendations() {
    return [
      CropRecommendation(
        cropName: 'Rice (Basmati)',
        cropType: 'Cereals',
        season: 'Kharif',
        suitabilityScore: 0.92,
        soilTypes: ['Alluvial', 'Black'],
        climateRequirements: {
          'temperature': 25.0,
          'rainfall': 1200.0,
          'humidity': 70.0,
        },
        advantages: [
          'High market demand',
          'Premium quality variety',
          'Good export potential',
          'Disease resistant',
        ],
        challenges: [
          'Requires adequate water supply',
          'Longer growth period',
          'Market price fluctuations',
        ],
        growthPeriod: 120,
        expectedYield: 4.5,
        fertilizerRequirements: {
          'Nitrogen': '120 kg/ha',
          'Phosphorus': '60 kg/ha',
          'Potassium': '40 kg/ha',
        },
        pestManagement: [
          'Regular monitoring for stem borer',
          'Integrated pest management',
          'Biological control methods',
        ],
        marketPrice: 45.0,
        imageUrl: 'https://example.com/rice.jpg',
      ),
      CropRecommendation(
        cropName: 'Tomato (Hybrid)',
        cropType: 'Vegetables',
        season: 'Rabi',
        suitabilityScore: 0.88,
        soilTypes: ['Red', 'Alluvial'],
        climateRequirements: {
          'temperature': 22.0,
          'rainfall': 600.0,
          'humidity': 65.0,
        },
        advantages: [
          'High yield potential',
          'Year-round demand',
          'Good profit margins',
          'Multiple harvests',
        ],
        challenges: [
          'Disease susceptibility',
          'Requires skilled management',
          'High input costs',
        ],
        growthPeriod: 90,
        expectedYield: 35.0,
        fertilizerRequirements: {
          'Nitrogen': '150 kg/ha',
          'Phosphorus': '75 kg/ha',
          'Potassium': '100 kg/ha',
        },
        pestManagement: [
          'Early blight management',
          'Whitefly control',
          'Integrated approach',
        ],
        marketPrice: 25.0,
        imageUrl: 'https://example.com/tomato.jpg',
      ),
    ];
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Recommendations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Season Selection
              const Text('Season',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AppConstants.seasons
                    .map((season) => FilterChip(
                          label: Text(season),
                          selected: _selectedSeason == season,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedSeason = season;
                              });
                            }
                          },
                        ))
                    .toList(),
              ),

              const SizedBox(height: 16),

              // Soil Type Selection
              const Text('Soil Type',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AppConstants.soilTypes
                    .map((soil) => FilterChip(
                          label: Text(soil),
                          selected: _selectedSoilType == soil,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedSoilType = soil;
                              });
                            }
                          },
                        ))
                    .toList(),
              ),

              const SizedBox(height: 16),

              // Farm Size
              const Text('Farm Size (Hectares)',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              Slider(
                value: _farmSize,
                min: 0.5,
                max: 10.0,
                divisions: 19,
                label: '${_farmSize.toStringAsFixed(1)} ha',
                onChanged: (value) {
                  setState(() {
                    _farmSize = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Apply Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _getRecommendations();
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Recommendations'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Current Filters Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            color: AppColors.backgroundColor,
            child: Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text('Season: $_selectedSeason'),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                ),
                Chip(
                  label: Text('Soil: $_selectedSoilType'),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                ),
                Chip(
                  label: Text('${_farmSize.toStringAsFixed(1)} ha'),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                ),
              ],
            ),
          ),

          // Recommendations List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Analyzing your farm conditions...'),
                      ],
                    ),
                  )
                : _recommendations.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No recommendations found'),
                            SizedBox(height: 8),
                            Text(
                              'Try adjusting your filters',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _getRecommendations,
                        child: ListView.builder(
                          padding:
                              const EdgeInsets.all(AppConstants.defaultPadding),
                          itemCount: _recommendations.length,
                          itemBuilder: (context, index) {
                            return RecommendationCard(
                              recommendation: _recommendations[index],
                              onTap: () =>
                                  _showDetailDialog(_recommendations[index]),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(CropRecommendation recommendation) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Text(
                  recommendation.cropName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailSection(
                          'Advantages', recommendation.advantages),
                      _buildDetailSection(
                          'Challenges', recommendation.challenges),
                      _buildDetailSection(
                          'Pest Management', recommendation.pestManagement),

                      const SizedBox(height: 16),

                      // Growth Info
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              'Growth Period',
                              '${recommendation.growthPeriod} days',
                              Icons.schedule,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildInfoCard(
                              'Expected Yield',
                              '${recommendation.expectedYield} tons/ha',
                              Icons.trending_up,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(item)),
                ],
              ),
            )),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryColor),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
