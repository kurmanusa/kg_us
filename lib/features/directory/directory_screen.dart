import 'package:flutter/material.dart';
import 'company_model.dart';
import 'directory_repository.dart';
import 'widgets/company_card.dart';
import 'company_detail_screen.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../auth/auth_state.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final DirectoryRepository _repository = DirectoryRepository.instance;
  String _selectedCategory = 'All';
  String _selectedState = 'All';
  List<Company> _companies = [];
  bool _isLoading = true;

  final List<String> _categories = [
    'All',
    'Restaurant',
    'Grocery',
    'Services',
    'Legal',
    'Beauty',
    'Other',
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
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final companies = await _repository.getCompaniesAsync(
        category: _selectedCategory == 'All' ? null : _getCategoryFilter(_selectedCategory),
        locationCountry: _selectedState == 'All' ? null : _selectedState,
      );
      
      setState(() {
        _companies = companies;
        _isLoading = false;
      });
    } catch (e) {
      // Fallback to mock data on error
      setState(() {
        _companies = _repository.getMockCompanies();
        _isLoading = false;
      });
    }
  }

  String? _getCategoryFilter(String category) {
    if (category == 'All') return null;
    if (category == 'Legal') return 'Lawyer';
    if (category == 'Beauty') return 'Salon';
    return category;
  }

  List<Company> get _filteredCompanies {
    var filtered = _companies;
    
    if (_selectedState != 'All') {
      filtered = filtered.where((c) {
        return c.state == _selectedState;
      }).toList();
    }
    
    if (_selectedCategory != 'All') {
      String categoryFilter = _getCategoryFilter(_selectedCategory) ?? '';
      filtered = filtered.where((c) {
        return c.category == categoryFilter;
      }).toList();
    }
    
    return filtered;
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _loadCompanies();
  }

  void _onStateChanged(String state) {
    setState(() {
      _selectedState = state;
    });
    _loadCompanies();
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
                        Navigator.pop(context);
                        _onStateChanged(value);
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
    final companies = _filteredCompanies;

    return Scaffold(
      appBar: AppAppBar(
        title: Row(
          children: [
            const Text('Directory'),
            const Spacer(),
            TextButton.icon(
              onPressed: _openStateSelector,
              icon: const Icon(
                Icons.place_outlined,
                size: 18,
              ),
              label: Text(_selectedState),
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
                      _onCategoryChanged(category);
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : companies.isEmpty
                    ? Center(
                        child: Text(
                          'No companies found',
                          style: AppTextStyles.body(context).copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: companies.length,
                        itemBuilder: (context, index) {
                          final company = companies[index];
                          return CompanyCard(
                            company: company,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CompanyDetailScreen(company: company),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
