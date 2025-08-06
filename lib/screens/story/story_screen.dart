
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/story.dart';
import '../../widgets/user_avatar.dart';

/// Un écran plein écran pour visionner les stories.
/// Gère la progression automatique, la navigation entre les stories (précédent/suivant)
/// et les interactions utilisateur (tap, long press).
class StoryScreen extends StatefulWidget {
  final List<Story> stories;
  final int initialStoryIndex;

  const StoryScreen({
    super.key,
    required this.stories,
    this.initialStoryIndex = 0,
  });

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentStoryIndex = 0;
  int _currentItemIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentStoryIndex = widget.initialStoryIndex;
    _pageController = PageController(initialPage: _currentStoryIndex);
    
    _animationController = AnimationController(vsync: this);
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextItem();
      }
    });
    
    _loadStory(story: widget.stories[_currentStoryIndex], animateToPage: false);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _loadStory({required Story story, bool animateToPage = true}) {
    _animationController.stop();
    _animationController.reset();
    if (story.items.isNotEmpty) {
      _animationController.duration = story.items[_currentItemIndex].duration;
      _animationController.forward();
    }

    if (animateToPage) {
      _pageController.animateToPage(
        _currentStoryIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
  
  void _nextStory() {
    if (_currentStoryIndex < widget.stories.length - 1) {
      setState(() {
        _currentStoryIndex++;
        _currentItemIndex = 0;
      });
      _loadStory(story: widget.stories[_currentStoryIndex]);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _previousStory() {
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex--;
        _currentItemIndex = 0;
      });
      _loadStory(story: widget.stories[_currentStoryIndex]);
    } else {
       Navigator.of(context).pop();
    }
  }

  void _nextItem() {
    final story = widget.stories[_currentStoryIndex];
    if (_currentItemIndex < story.items.length - 1) {
      setState(() => _currentItemIndex++);
      _loadStory(story: story, animateToPage: false);
    } else {
      _nextStory();
    }
  }
  
  void _previousItem() {
    if (_currentItemIndex > 0) {
      setState(() => _currentItemIndex--);
      _loadStory(story: widget.stories[_currentStoryIndex], animateToPage: false);
    } else {
      _previousStory();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty) {
      return const Scaffold(backgroundColor: Colors.black, body: Center(child: Text("Pas de stories", style: TextStyle(color: Colors.white))));
    }
    
    final story = widget.stories[_currentStoryIndex];
    final item = story.items.isNotEmpty ? story.items[_currentItemIndex] : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapUp: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.globalPosition.dx < width / 3) {
            _previousItem();
          } else {
            _nextItem();
          }
        },
        onLongPressStart: (_) => _animationController.stop(),
        onLongPressEnd: (_) => _animationController.forward(),
        child: Stack(
          children: [
            Positioned.fill(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.stories.length,
                onPageChanged: (index) {
                  if (_currentStoryIndex != index) {
                    setState(() {
                      _currentStoryIndex = index;
                      _currentItemIndex = 0;
                    });
                    _loadStory(story: widget.stories[index], animateToPage: false);
                  }
                },
                itemBuilder: (context, pageIndex) {
                  if (pageIndex == _currentStoryIndex && item != null) {
                    return CachedNetworkImage(
                      imageUrl: item.url,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: Colors.black87),
                      errorWidget: (context, url, error) => const Center(child: Icon(Icons.error, color: Colors.white)),
                    );
                  }
                  return Container(color: Colors.black);
                },
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Row(
                    children: List.generate(story.items.length, (index) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return LinearProgressIndicator(
                                value: (index == _currentItemIndex) 
                                  ? _animationController.value 
                                  : (index < _currentItemIndex ? 1.0 : 0.0),
                                backgroundColor: Colors.white38,
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              );
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: UserAvatar(imageUrl: story.user.profileImage, name: story.user.name, radius: 20),
                    title: Text(story.user.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 30),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}