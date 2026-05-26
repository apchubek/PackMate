import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/trip_provider.dart';
import '../../../../core/router/app_router.dart';

class ActivityItem {
  final String name;
  final IconData icon;

  const ActivityItem(this.name, this.icon);
}

class TripConditionsPage extends ConsumerStatefulWidget {
  const TripConditionsPage({super.key});

  @override
  ConsumerState<TripConditionsPage> createState() => _TripConditionsPageState();
}

class _TripConditionsPageState extends ConsumerState<TripConditionsPage> {
  final _promptController = TextEditingController();
  final Set<String> _selectedActivities = {};
  final List<String> _customActivities = [];
  late String _randomHeader;

  // Custom theme colors for dark premium styling
  static const Color _bgColor = Color(0xFF0B0B0E);
  static const Color _cardBg = Color(0xFF15151D);
  static const Color _accentColor = Color(0xFF00E5FF); // Neon turquoise/cyan
  static const Color _accentColorDim = Color(0x1F00E5FF); // 12% opacity accent

  final List<String> _headers = [
    'Куда летит твоя душа? Расскажи PackMate подробности...',
    'Добавь перца в свою поездку! Опиши ожидания парой фраз...',
    'Едешь налегке или планируешь ни в чем себе не отказывать? Черкни пару строк...',
    'Давай конкретику: какой вайб у этой поездки?',
  ];

  final List<String> _quickTags = [
    'С детьми',
    'Беру ноутбук',
    'Будет тусовка',
    'Только ручная кладь',
    'Еду на авто',
  ];

  final Map<String, List<ActivityItem>> _categories = {
    'Бизнес и Работа': [
      ActivityItem('Повседневно-деловой', Icons.business_center),
      ActivityItem('Официально-деловой', Icons.work_history),
      ActivityItem('Удаленка', Icons.laptop_mac),
      ActivityItem('Выставки', Icons.storefront),
      ActivityItem('Интервью', Icons.record_voice_over),
    ],
    'Активный отдых и Спорт': [
      ActivityItem('Пешеходный туризм', Icons.directions_walk),
      ActivityItem('Кемпинг', Icons.terrain),
      ActivityItem('Альпинизм', Icons.filter_hdr),
      ActivityItem('Бег', Icons.directions_run),
      ActivityItem('Велотуризм', Icons.directions_bike),
      ActivityItem('Фитнес', Icons.fitness_center),
      ActivityItem('Плавание', Icons.pool),
      ActivityItem('Зимний спорт', Icons.ac_unit),
      ActivityItem('Водный спорт', Icons.sailing),
      ActivityItem('Мотоциклы', Icons.motorcycle),
    ],
    'Развлечения и Досуг': [
      ActivityItem('Ресторан/Вечерний выход', Icons.local_dining),
      ActivityItem('Музеи/Экскурсии', Icons.museum),
      ActivityItem('Фестивали/Концерты', Icons.music_note),
      ActivityItem('Клубы', Icons.nightlife),
      ActivityItem('Пляж', Icons.beach_access),
      ActivityItem('Аквапарки', Icons.water),
      ActivityItem('Фотоохота', Icons.camera_alt),
    ],
    'Специфика поездки': [
      ActivityItem('Роуд-трип', Icons.directions_car),
      ActivityItem('Поезд', Icons.directions_railway),
      ActivityItem('Стыковочные рейсы', Icons.connecting_airports),
      ActivityItem('Дикарем', Icons.backpack),
      ActivityItem('Шопинг', Icons.shopping_bag),
    ],
    'Семья и Быт': [
      ActivityItem('Младенцы', Icons.child_friendly),
      ActivityItem('Дети постарше', Icons.child_care),
      ActivityItem('Домашние животные', Icons.pets),
      ActivityItem('Романтика', Icons.favorite),
      ActivityItem('К родственникам', Icons.people_outline),
      ActivityItem('SPA/Санаторий', Icons.spa),
    ],
    'Хобби и Нишевые': [
      ActivityItem('Рыбалка/Охота', Icons.phishing),
      ActivityItem('Настолки', Icons.casino),
      ActivityItem('Йога/Ретриты', Icons.self_improvement),
      ActivityItem('Экстремальный холод', Icons.severe_cold),
      ActivityItem('Волонтерство', Icons.volunteer_activism),
      ActivityItem('Барбекю', Icons.outdoor_grill),
      ActivityItem('Астрономия', Icons.star_border),
      ActivityItem('Дайвинг', Icons.scuba_diving),
      ActivityItem('Яхтинг', Icons.directions_boat),
      ActivityItem('Свадьба', Icons.church),
      ActivityItem('Косплей', Icons.theater_comedy),
      ActivityItem('Обучение', Icons.school),
    ],
  };

  @override
  void initState() {
    super.initState();
    // Select a random header
    _randomHeader = _headers[Random().nextInt(_headers.length)];

    final trip = ref.read(currentTripProvider);
    if (trip != null) {
      _selectedActivities.addAll(trip.activities);
      if (trip.weatherConditions != null && trip.weatherConditions!.startsWith('Prompt: ')) {
        _promptController.text = trip.weatherConditions!.replaceFirst('Prompt: ', '');
      }
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _appendTag(String tag) {
    setState(() {
      final text = _promptController.text.trim();
      if (text.isEmpty) {
        _promptController.text = tag;
      } else {
        _promptController.text = '$text, $tag';
      }
      // Put cursor at the end of the text
      _promptController.selection = TextSelection.fromPosition(
        TextPosition(offset: _promptController.text.length),
      );
    });
  }

  void _toggleActivity(String activityName) {
    setState(() {
      if (_selectedActivities.contains(activityName)) {
        _selectedActivities.remove(activityName);
      } else {
        _selectedActivities.add(activityName);
      }
    });
  }

  void _showAddCustomActivityDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10),
        ),
        title: const Text(
          'Свое действие',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Например: Серфинг на закате',
            hintStyle: TextStyle(color: Colors.white30),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: _accentColor),
            ),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              if (val.isNotEmpty) {
                setState(() {
                  _customActivities.add(val);
                  _selectedActivities.add(val);
                });
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.black,
            ),
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  void _proceed() {
    final promptText = _promptController.text.trim();
    final activitiesList = _selectedActivities.toList();

    // Show temporary dialog with current details
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Детали сборки',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Выбранные теги: ${activitiesList.isEmpty ? 'Нет' : activitiesList.join(', ')}\n\nПромпт: ${promptText.isEmpty ? 'Не указан' : promptText}',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog

              // Update state in riverpod provider
              final tripNotifier = ref.read(currentTripProvider.notifier);
              tripNotifier.updateActivities(activitiesList);
              if (promptText.isNotEmpty) {
                // Safely save the prompt into the weatherConditions description field
                tripNotifier.updateWeather('Prompt: $promptText', '+20');
              }

              // Navigate forward
              context.push(AppRoutes.generatedList);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.black,
            ),
            child: const Text('Поехали!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: _bgColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: _bgColor,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Активности',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            onPressed: () => context.pop(),
          ),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: 110, // Padding for bottom bar
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- BLOCK 1: AI PROMPT ---
                  Text(
                    _randomHeader,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TextField(
                      controller: _promptController,
                      maxLines: 4,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.4,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Пример: Еду на выходные с детьми за город. Будет прохладно, планируем жарить барбекю и гулять у озера.',
                        hintStyle: TextStyle(color: Colors.white24, fontSize: 14),
                        border: InputBorder.none,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Horizontally scrolling Quick Tags
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickTags.length,
                      itemBuilder: (context, index) {
                        final tag = _quickTags[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(tag),
                            labelStyle: const TextStyle(
                              color: _accentColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            backgroundColor: _accentColorDim,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(color: Colors.white10),
                            ),
                            onPressed: () => _appendTag(tag),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- BLOCK 2: CATEGORIES & ACTIVITIES ---
                  ..._categories.entries.map((entry) {
                    final categoryName = entry.key;
                    final items = entry.value;

                    return _buildCategorySection(
                      title: categoryName,
                      items: items,
                    );
                  }),

                  // Category 7: Пользовательское
                  _buildCustomCategorySection(),
                ],
              ),
            ),

            // --- BLOCK 3: BOTTOM FIXED ACTION BAR ---
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _bgColor.withOpacity(0.0),
                      _bgColor.withOpacity(0.95),
                      _bgColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: _accentColor.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _proceed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentColor,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'Начать сбор',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection({
    required String title,
    required List<ActivityItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 12),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.8,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = _selectedActivities.contains(item.name);

            return _buildActivityCard(
              name: item.name,
              icon: item.icon,
              isSelected: isSelected,
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCustomCategorySection() {
    final itemsCount = _customActivities.length + 1; // custom ones + add action button

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 12),
          child: Text(
            'ПОЛЬЗОВАТЕЛЬСКОЕ',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.8,
          ),
          itemCount: itemsCount,
          itemBuilder: (context, index) {
            if (index == itemsCount - 1) {
              // Add Custom Activity card
              return InkWell(
                onTap: _showAddCustomActivityDialog,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: _bgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24, style: BorderStyle.dashed),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: _accentColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Свое действие',
                        style: TextStyle(
                          color: _accentColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final customName = _customActivities[index];
            final isSelected = _selectedActivities.contains(customName);

            return _buildActivityCard(
              name: customName,
              icon: Icons.local_activity_outlined,
              isSelected: isSelected,
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildActivityCard({
    required String name,
    required IconData icon,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => _toggleActivity(name),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isSelected ? _accentColorDim : _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _accentColor : Colors.white10,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? _accentColor : Colors.white54,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: isSelected ? _accentColor : Colors.white70,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
