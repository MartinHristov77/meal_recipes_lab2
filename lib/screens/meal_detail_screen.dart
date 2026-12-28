import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_detail.dart';
import '../services/meal_api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final MealDetail? initialMeal;

  const MealDetailScreen({
    super.key,
    this.mealId,
    this.initialMeal,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _apiService = MealApiService();
  MealDetail? _meal;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialMeal != null) {
      _meal = widget.initialMeal;
      _isLoading = false;
    } else if (widget.mealId != null) {
      _loadMealDetail(widget.mealId!);
    }
  }

  Future<void> _loadMealDetail(String id) async {
    try {
      final meal = await _apiService.fetchMealDetail(id);
      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_meal?.name ?? 'Рецепт'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _meal!.thumbnail,
                          width: double.infinity,
                          height: 240,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _meal!.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_meal!.category} • ${_meal!.area}',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      if (_meal!.youtubeUrl != null) ...[
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _openYoutube(_meal!.youtubeUrl!),
                          icon: const Icon(Icons.play_circle_fill),
                          label: const Text('Погледни на YouTube'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      const Text(
                        'Состојки',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._meal!.ingredients.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text('• $item'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Инструкции',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _meal!.instructions,
                        style: const TextStyle(height: 1.5),
                      ),
                    ],
                  ),
                ),
    );
  }
}
