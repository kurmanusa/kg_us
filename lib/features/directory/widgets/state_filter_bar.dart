import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class StateFilterBar extends StatelessWidget {
  final String selectedState;
  final Function(String) onStateSelected;

  const StateFilterBar({
    super.key,
    required this.selectedState,
    required this.onStateSelected,
  });

  static const List<String> states = [
    'All',
    'CA',
    'NY',
    'TX',
    'WA',
    'IL',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
        itemCount: states.length,
        itemBuilder: (context, index) {
          final state = states[index];
          final bool isSelected = state == selectedState;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.small),
            child: ChoiceChip(
              label: Text(state),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onStateSelected(state);
                }
              },
              selectedColor: AppColors.accent,
              labelStyle: AppTextStyles.body(context).copyWith(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              backgroundColor: AppColors.borderSubtle,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.small,
              ),
            ),
          );
        },
      ),
    );
  }
}
