import 'package:flutter/material.dart';
import '../feed/post_repository.dart';
import '../feed/widgets/post_card.dart';
import '../classifieds/classifieds_repository.dart';
import '../classifieds/widgets/classified_card.dart';
import '../classifieds/classified_detail_screen.dart';
import '../../common/repositories/bookmark_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _bookmarkRepo = BookmarkRepository.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkedPostIds = _bookmarkRepo.getBookmarkedPosts();
    final bookmarkedClassifiedIds = _bookmarkRepo.getBookmarkedClassifieds();

    final bookmarkedPosts = bookmarkedPostIds
        .map((id) => PostRepository.instance.getPost(id))
        .whereType<dynamic>()
        .toList();

    final bookmarkedClassifieds = bookmarkedClassifiedIds
        .map((id) => ClassifiedsRepository.instance.items.firstWhere(
              (c) => c.id == id,
              orElse: () => throw StateError('Classified not found'),
            ))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'Ads'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          bookmarkedPosts.isEmpty
              ? Center(
                  child: Text(
                    'No saved posts yet',
                    style: AppTextStyles.bodyMuted(context),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
                  itemCount: bookmarkedPosts.length,
                  itemBuilder: (context, index) {
                    return PostCard(post: bookmarkedPosts[index]);
                  },
                ),
          bookmarkedClassifieds.isEmpty
              ? Center(
                  child: Text(
                    'No saved ads yet',
                    style: AppTextStyles.bodyMuted(context),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
                  itemCount: bookmarkedClassifieds.length,
                  itemBuilder: (context, index) {
                    return ClassifiedCard(
                      classified: bookmarkedClassifieds[index],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ClassifiedDetailScreen(classified: bookmarkedClassifieds[index]),
                          ),
                        );
                      },
                    );
                  },
                ),
        ],
      ),
    );
  }
}

