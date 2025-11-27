import 'package:flutter/material.dart';
import 'classified_model.dart';
import 'classifieds_repository.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/app_button.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class EditClassifiedScreen extends StatefulWidget {
  final Classified classified;

  const EditClassifiedScreen({
    super.key,
    required this.classified,
  });

  @override
  State<EditClassifiedScreen> createState() => _EditClassifiedScreenState();
}

class _EditClassifiedScreenState extends State<EditClassifiedScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  late String _selectedCategory;
  late String _selectedState;

  final List<String> _categories = [
    'Housing',
    'Jobs',
    'Services',
    'For Sale',
    'Currency',
    'Transport',
    'Help',
  ];

  final List<String> _states = [
    'CA',
    'NY',
    'TX',
    'WA',
    'IL',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.classified.title);
    _descriptionController = TextEditingController(text: widget.classified.description);
    _selectedCategory = widget.classified.category;
    _selectedState = widget.classified.state;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _selectedCategory.isNotEmpty &&
        _titleController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _selectedState.isNotEmpty;
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate() || !_isFormValid) {
      return;
    }

    final updated = Classified(
      id: widget.classified.id,
      userId: widget.classified.userId,
      communityId: widget.classified.communityId,
      category: _selectedCategory,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      imageUrls: widget.classified.imageUrls,
      state: _selectedState,
      createdAt: widget.classified.createdAt,
      expiresAt: widget.classified.expiresAt,
      isPromoted: widget.classified.isPromoted,
    );

    ClassifiedsRepository.instance.updateClassified(updated);
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit ad'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      filled: true,
                      fillColor: AppColors.borderSubtle.withOpacity(0.3),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.large,
                        vertical: AppSpacing.large,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: AppColors.accent,
                          width: 2,
                        ),
                      ),
                    ),
                    items: _categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(
                          category,
                          style: AppTextStyles.body(context),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.large),
                  AppTextField(
                    controller: _titleController,
                    labelText: 'Title',
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                    onChanged: (_) {
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.large),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 6,
                    minLines: 4,
                    style: AppTextStyles.body(context),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      filled: true,
                      fillColor: AppColors.borderSubtle.withOpacity(0.3),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.large,
                        vertical: AppSpacing.large,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: AppColors.accent,
                          width: 2,
                        ),
                      ),
                      labelStyle: AppTextStyles.body(context).copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a description';
                      }
                      return null;
                    },
                    onChanged: (_) {
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.large),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedState,
                    decoration: InputDecoration(
                      labelText: 'State',
                      filled: true,
                      fillColor: AppColors.borderSubtle.withOpacity(0.3),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.large,
                        vertical: AppSpacing.large,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: AppColors.accent,
                          width: 2,
                        ),
                      ),
                    ),
                    items: _states.map((state) {
                      return DropdownMenuItem(
                        value: state,
                        child: Text(
                          state,
                          style: AppTextStyles.body(context),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedState = value;
                        });
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a state';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppButton(
                    text: 'Save',
                    onPressed: _isFormValid ? _handleSave : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

