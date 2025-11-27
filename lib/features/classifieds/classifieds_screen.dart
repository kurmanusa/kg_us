import 'package:flutter/material.dart';
import 'classified_model.dart';
import 'classifieds_repository.dart';
import 'widgets/classified_card.dart';
import 'classified_detail_screen.dart';
import 'create_classified_screen.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../auth/auth_state.dart';

class ClassifiedsScreen extends StatefulWidget {
  const ClassifiedsScreen({super.key});

  @override
  State<ClassifiedsScreen> createState() => _ClassifiedsScreenState();
}

enum ClassifiedSortOption {
  newest,
  oldest,
  titleAsc,
  titleDesc,
}

class _ClassifiedsScreenState extends State<ClassifiedsScreen> {
  final ClassifiedsRepository _repository = ClassifiedsRepository.instance;
  String _selectedCategory = 'All';
  String _selectedState = 'All';
  ClassifiedSortOption _sortOption = ClassifiedSortOption.newest;

  final List<String> _categories = [
    'All',
    'Housing',
    'Jobs',
    'Services',
    'For Sale',
    'Currency',
    'Transport',
    'Help',
  ];

  final List<String> _states = [
    'All',
    'CA',
    'NY',
    'TX',
    'WA',
    'IL',
  ];

  @override
  void initState() {
    super.initState();
    final auth = AuthState.instance;
    _selectedState = auth.currentUser?.state ?? 'All';
  }

  String get _selectedStateLabel => _selectedState;

  List<Classified> get _filteredClassifieds {
    final all = _repository.items;
    
    var filtered = all;
    
    if (_selectedCategory != 'All') {
      filtered = filtered.where((c) {
        return c.category == _selectedCategory;
      }).toList();
    }
    
    if (_selectedState != 'All') {
      filtered = filtered.where((c) {
        return c.state == _selectedState;
      }).toList();
    }

    // Sort
    switch (_sortOption) {
      case ClassifiedSortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case ClassifiedSortOption.oldest:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case ClassifiedSortOption.titleAsc:
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case ClassifiedSortOption.titleDesc:
        filtered.sort((a, b) => b.title.compareTo(a.title));
        break;
    }
    
    return filtered;
  }

  void _openStateSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.medium),
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                itemCount: _states.length,
                itemBuilder: (context, index) {
                  final state = _states[index];
                  return RadioListTile<String>(
                    title: Text(
                      state,
                      style: AppTextStyles.body(context),
                    ),
                    value: state,
                    groupValue: _selectedState,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedState = value;
                        });
                        Navigator.pop(context);
                      }
                    },
                    activeColor: AppColors.accent,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final classifieds = _filteredClassifieds;

    return Scaffold(
      appBar: AppAppBar(
        title: Row(
          children: [
            const Text('Classifieds'),
            const Spacer(),
            PopupMenuButton<ClassifiedSortOption>(
              icon: const Icon(Icons.sort, size: 20),
              onSelected: (value) {
                setState(() {
                  _sortOption = value;
                });
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: ClassifiedSortOption.newest,
                  child: Text('Newest'),
                ),
                const PopupMenuItem(
                  value: ClassifiedSortOption.oldest,
                  child: Text('Oldest'),
                ),
                const PopupMenuItem(
                  value: ClassifiedSortOption.titleAsc,
                  child: Text('Title A-Z'),
                ),
                const PopupMenuItem(
                  value: ClassifiedSortOption.titleDesc,
                  child: Text('Title Z-A'),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: _openStateSelector,
              icon: const Icon(
                Icons.place_outlined,
                size: 18,
              ),
              label: Text(_selectedStateLabel),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final bool isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.small),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.large,
                        vertical: AppSpacing.small,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        category,
                        style: AppTextStyles.body(context).copyWith(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: classifieds.isEmpty
                ? Center(
                    child: Text(
                      'No classifieds found',
                      style: AppTextStyles.body(context).copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: classifieds.length,
                    itemBuilder: (context, index) {
                      final classified = classifieds[index];
                      return ClassifiedCard(
                        classified: classified,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClassifiedDetailScreen(classified: classified),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateClassifiedScreen(),
            ),
          ).then((_) {
            setState(() {});
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
