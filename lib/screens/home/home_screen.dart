import 'package:flutter/material.dart';
import 'chats_tab.dart';
import 'meet_tab.dart';
import 'profile_tab.dart';
import '../../utils/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  final List<Tab> _tabs = [
    const Tab(
      icon: Icon(Icons.chat_bubble_outline),
      text: 'Chats',
    ),
    const Tab(
      icon: Icon(Icons.video_call_outlined),
      text: 'Meet',
    ),
    const Tab(
      icon: Icon(Icons.person_outline),
      text: 'Profil',
    ),
  ];

  final List<Widget> _tabViews = [
    const ChatsTab(),
    const MeetTab(),
    const ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        actions: _buildAppBarActions(),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabViews,
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'WhatsApp Meet';
      case 1:
        return 'Réunions';
      case 2:
        return 'Profil';
      default:
        return 'WhatsApp Meet';
    }
  }

  List<Widget>? _buildAppBarActions() {
    switch (_currentIndex) {
      case 0:
        return [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Implémenter la recherche
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Implémenter le menu
            },
          ),
        ];
      case 1:
        return [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // Implémenter le calendrier
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Implémenter le menu
            },
          ),
        ];
      case 2:
        return [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Implémenter les paramètres
            },
          ),
        ];
      default:
        return null;
    }
  }

  Widget? _buildFloatingActionButton() {
    switch (_currentIndex) {
      case 0:
        return FloatingActionButton(
          onPressed: () {
            // Implémenter nouveau chat
          },
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add_comment),
        );
      case 1:
        return FloatingActionButton.extended(
          onPressed: () {
            // Implémenter nouvelle réunion
          },
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.video_call),
          label: const Text('Nouvelle réunion'),
        );
      default:
        return null;
    }
  }
}