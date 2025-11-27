import 'package:flutter/material.dart';
import 'widgets/post_card.dart';
import 'widgets/post_composer.dart';
import 'feed_state.dart';
import '../../core/widgets/app_app_bar.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _scrollController = ScrollController();
  late FeedState _feedState;

  @override
  void initState() {
    super.initState();
    _feedState = FeedState.instance;
    
    // Listen to feed state changes
    _feedState.addListener(_onFeedStateChanged);
    
    // Infinite scroll: load more when near bottom
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= 
          _scrollController.position.maxScrollExtent * 0.8) {
        _feedState.loadMore();
      }
    });
  }

  void _onFeedStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _feedState.removeListener(_onFeedStateChanged);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading only on initial load
    if (_feedState.isLoading && _feedState.posts.isEmpty) {
      return Scaffold(
        appBar: const AppAppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Show error state
    if (_feedState.error != null && _feedState.posts.isEmpty) {
      return Scaffold(
        appBar: const AppAppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error loading posts: ${_feedState.error}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _feedState.loadFeed(forceRefresh: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const AppAppBar(),
      body: RefreshIndicator(
        onRefresh: _feedState.refreshFeed,
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
          itemCount: _feedState.posts.length + 1 + (_feedState.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            // Post composer at top
            if (index == 0) {
              return PostComposer(
                onPostCreated: () {
                  _feedState.loadFeed(forceRefresh: true);
                },
              );
            }
            
            // Loading indicator for "load more"
            if (index == _feedState.posts.length + 1) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            
            // Post card
            final post = _feedState.posts[index - 1];
            return PostCard(
              key: ValueKey(post.id), // Key for efficient rebuilds
              post: post,
              onPostDeleted: () {
                _feedState.removePost(post.id);
              },
              onPostUpdated: (updatedPost) {
                _feedState.updatePost(updatedPost);
              },
            );
          },
        ),
      ),
    );
  }
}
