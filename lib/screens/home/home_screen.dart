//---> PATH: lib/screens/home/home_screen.dart
// [REMPLACEZ L'INTÉGRALITÉ DE CE FICHIER]

import 'package:flutter/material.dart';
import 'chats_tab.dart';
import 'meet_tab.dart';
import 'profile_tab.dart';
import 'story_tab.dart';
import '../../utils/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final GlobalKey<MeetTabState> _meetTabKey = GlobalKey<MeetTabState>();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const ChatsTab(),
      const StoriesTab(),
      MeetTab(key: _meetTabKey),
      const ProfileTab(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.amp_stories_outlined), activeIcon: Icon(Icons.amp_stories), label: 'Actus'),
          BottomNavigationBarItem(icon: Icon(Icons.video_call_outlined), activeIcon: Icon(Icons.video_call), label: 'Meet'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
        ],
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final title = _getAppBarTitle();
    final bool showLogo = _currentIndex == 0 || _currentIndex == 1;

    return AppBar(
      title: showLogo 
        ? Row(children: [Image.asset('assets/images/logo.png', height: 32), const SizedBox(width: 12), Text(title)])
        : Text(title),
      actions: _buildAppBarActions(),
      centerTitle: false,
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0: return 'Chats';
      case 1: return 'Actus';
      case 2: return 'Réunions';
      case 3: return 'Profil';
      default: return 'Alanya';
    }
  }

  List<Widget>? _buildAppBarActions() {
    switch (_currentIndex) {
      case 0: return [IconButton(icon: const Icon(Icons.search), onPressed: () {}), IconButton(icon: const Icon(Icons.more_vert), onPressed: () {})];
      case 1: return [IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () {})];
      case 2: return [IconButton(icon: const Icon(Icons.calendar_today), onPressed: () {}), IconButton(icon: const Icon(Icons.more_vert), onPressed: () {})];
      case 3: return [IconButton(icon: const Icon(Icons.settings), onPressed: () {})];
      default: return null;
    }
  }

  Widget? _buildFloatingActionButton() {
    switch (_currentIndex) {
      case 0: return FloatingActionButton(onPressed: () {}, backgroundColor: AppColors.primary, child: const Icon(Icons.add_comment, color: Colors.white));
      case 1: return FloatingActionButton(onPressed: () {}, backgroundColor: AppColors.primary, child: const Icon(Icons.add_a_photo_outlined, color: Colors.white));
      case 2: 
        return FloatingActionButton.extended(
          onPressed: () => _meetTabKey.currentState?.showAddParticipantsSheet(context), 
          backgroundColor: AppColors.primary, 
          icon: const Icon(Icons.video_call, color: Colors.white), 
          label: const Text('Nouvelle réunion', style: TextStyle(color: Colors.white))
        );
      default: 
        return null;
    }
  }
}