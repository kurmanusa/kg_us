import 'package:flutter/material.dart';
import '../auth/auth_state.dart';
import '../classifieds/classifieds_repository.dart';
import '../classifieds/classified_model.dart';
import '../classifieds/widgets/classified_card.dart';
import '../classifieds/classified_detail_screen.dart';
import '../classifieds/edit_classified_screen.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_colors.dart';

class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({super.key});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen> {
  late List<Classified> _ads;
  late String _userId;

  void _refreshAds() {
    setState(() {
      if (_userId.isNotEmpty) {
        _ads = ClassifiedsRepository.instance.getByUser(_userId);
      } else {
        _ads = [];
      }
    });
  }

  @override
  void initState() {
    super.initState();
    final user = AuthState.instance.currentUser;
    _userId = user?.id ?? '';
    
    if (_userId.isNotEmpty) {
      _ads = ClassifiedsRepository.instance.getByUser(_userId);
    } else {
      _ads = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My ads'),
      ),
      body: _userId.isEmpty
          ? Center(
              child: Text(
                'Not authenticated',
                style: AppTextStyles.body(context).copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : _ads.isEmpty
              ? Center(
                  child: Text(
                    'No ads yet',
                    style: AppTextStyles.body(context).copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: _ads.length,
                  itemBuilder: (context, index) {
                    final ad = _ads[index];
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  final updated = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditClassifiedScreen(classified: ad),
                                    ),
                                  );
                                  if (updated != null) {
                                    _refreshAds();
                                  }
                                } else if (value == 'delete') {
                                  ClassifiedsRepository.instance.deleteClassified(ad.id);
                                  _refreshAds();
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ClassifiedCard(
                          classified: ad,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClassifiedDetailScreen(classified: ad),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}

