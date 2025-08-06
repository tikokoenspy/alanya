
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../widgets/user_avatar.dart';
import '../../utils/colors.dart';
import '../meet/meeting_screen.dart';

class Meeting {
  final String id;
  final String title;
  final DateTime startTime;
  final Duration duration;
  final List<User> participants;
  final String? description;
  final bool isRecurring;
  final String? recurringPattern;
  final bool isActive;

  Meeting({
    required this.id,
    required this.title,
    required this.startTime,
    required this.duration,
    required this.participants,
    this.description,
    this.isRecurring = false,
    this.recurringPattern,
    this.isActive = false,
  });

  bool get isLive {
    final now = DateTime.now();
    final endTime = startTime.add(duration);
    return now.isAfter(startTime.subtract(const Duration(minutes: 5))) && 
           now.isBefore(endTime);
  }

  bool get isUpcoming {
    return DateTime.now().isBefore(startTime.subtract(const Duration(minutes: 5)));
  }

  bool get isPast {
    final endTime = startTime.add(duration);
    return DateTime.now().isAfter(endTime);
  }
}

class MeetTab extends StatefulWidget {
  const MeetTab({Key? key}) : super(key: key);
  
  @override
  MeetTabState createState() => MeetTabState();
}

class MeetTabState extends State<MeetTab> with TickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  late TabController _tabController;
  
  // Données enrichies pour les réunions
  final List<Meeting> _allMeetings = [
    Meeting(
      id: 'meet-sync-001',
      title: 'Daily Stand-up',
      startTime: DateTime.now().add(const Duration(minutes: 30)),
      duration: const Duration(minutes: 15),
      participants: [
        User(id: '1', name: 'Alice Martin', email: 'alice@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=alice_martin'),
        User(id: '2', name: 'Bob Wilson', email: 'bob@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=bob_wilson'),
      ],
      description: 'Point quotidien de l\'équipe dev',
      isRecurring: true,
      recurringPattern: 'Tous les jours à 9h30',
    ),
    Meeting(
      id: 'meet-review-002',
      title: 'Sprint Review',
      startTime: DateTime.now().add(const Duration(hours: 2, minutes: 30)),
      duration: const Duration(hours: 1),
      participants: [
        User(id: '3', name: 'Sophia Carter', email: 'sophia@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=sophia_carter'),
        User(id: '4', name: 'Ethan Bennett', email: 'ethan@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=ethan_bennett'),
        User(id: '5', name: 'Olivia Harper', email: 'olivia@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=olivia_harper'),
      ],
      description: 'Revue des fonctionnalités du sprint',
      isRecurring: true,
      recurringPattern: 'Chaque vendredi à 14h00',
    ),
    Meeting(
      id: 'meet-live-003',
      title: 'Réunion d\'équipe',
      startTime: DateTime.now().subtract(const Duration(minutes: 10)),
      duration: const Duration(hours: 1),
      participants: [
        User(id: '6', name: 'Liam Foster', email: 'liam@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=liam_foster'),
        User(id: '7', name: 'Emma Davis', email: 'emma@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=emma_davis'),
      ],
      description: 'Réunion en cours',
      isActive: true,
    ),
    Meeting(
      id: 'meet-client-004',
      title: 'Présentation Client - Projet Alpha',
      startTime: DateTime.now().add(const Duration(days: 1, hours: 3)),
      duration: const Duration(hours: 1, minutes: 30),
      participants: [
        User(id: '8', name: 'Noah Johnson', email: 'noah@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=noah_johnson'),
        User(id: '9', name: 'Ava Brown', email: 'ava@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=ava_brown'),
      ],
      description: 'Démonstration des nouvelles fonctionnalités',
    ),
    Meeting(
      id: 'meet-planning-004',
      title: 'Planification Sprint',
      startTime: DateTime.now().add(const Duration(days: 2, hours: 1)),
      duration: const Duration(hours: 2),
      participants: [
        User(id: '10', name: 'Mason Taylor', email: 'mason@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=mason_taylor'),
        User(id: '11', name: 'Isabella Wilson', email: 'isabella@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=isabella_wilson'),
      ],
      description: 'Planification des tâches du prochain sprint',
      isRecurring: true,
    ),
  ];

  // Liste complète des utilisateurs disponibles pour les réunions
  final List<User> _allUsers = [
    User(id: '1', name: 'Alice Martin', email: 'alice@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=alice_martin'),
    User(id: '2', name: 'Bob Wilson', email: 'bob@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=bob_wilson'),
    User(id: '3', name: 'Sophia Carter', email: 'sophia@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=sophia_carter'),
    User(id: '4', name: 'Ethan Bennett', email: 'ethan@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=ethan_bennett'),
    User(id: '5', name: 'Olivia Harper', email: 'olivia@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=olivia_harper'),
    User(id: '6', name: 'Liam Foster', email: 'liam@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=liam_foster'),
    User(id: '7', name: 'Emma Davis', email: 'emma@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=emma_davis'),
    User(id: '8', name: 'Noah Johnson', email: 'noah@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=noah_johnson'),
    User(id: '9', name: 'Ava Brown', email: 'ava@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=ava_brown'),
    User(id: '10', name: 'Mason Taylor', email: 'mason@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=mason_taylor'),
    User(id: '11', name: 'Isabella Wilson', email: 'isabella@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=isabella_wilson'),
    User(id: '12', name: 'Lucas Garcia', email: 'lucas@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=lucas_garcia'),
  ];

  List<Meeting> get _liveMeetings => _allMeetings.where((m) => m.isLive).toList();
  List<Meeting> get _upcomingMeetings => _allMeetings.where((m) => m.isUpcoming).toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
  List<Meeting> get _pastMeetings => _allMeetings.where((m) => m.isPast).toList()
    ..sort((a, b) => b.startTime.compareTo(a.startTime));

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  '',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, Colors.blueAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () => _showJoinWithCodeDialog(),
                  icon: const Icon(Icons.add_box_outlined, color: Colors.white),
                  tooltip: 'Rejoindre avec un code',
                ),
                IconButton(
                  onPressed: () => _showSearchDialog(),
                  icon: const Icon(Icons.search, color: Colors.white),
                  tooltip: 'Rechercher',
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('En direct'),
                        if (_liveMeetings.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              _liveMeetings.length.toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Tab(text: 'À venir'),
                  const Tab(text: 'Passées'),
                ],
              ),
            ),
          ];
        },
        body: Column(
          children: [
            // Actions rapides
            Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
                child: _buildQuickActions(),
              ),
            ),
            // Contenu des onglets
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLiveMeetingsTab(),
                  _buildUpcomingMeetingsTab(),
                  _buildPastMeetingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton.extended(
          onPressed: () => _showInstantMeetingOptions(),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.video_call),
          label: const Text('Réunion rapide'),
          elevation: 8,
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _ActionButton(
            icon: Icons.video_call_rounded,
            label: 'Réunion instantanée',
            subtitle: 'Démarrer maintenant',
            onTap: () => showAddParticipantsSheet(context),
            color: AppColors.primary,
          ),
          const Divider(height: 1),
          _ActionButton(
            icon: Icons.calendar_today_rounded,
            label: 'Planifier une réunion',
            subtitle: 'Programmer pour plus tard',
            onTap: () => _showScheduleMeetingSheet(context),
            color: Colors.blue,
          ),
          const Divider(height: 1),
          _ActionButton(
            icon: Icons.add_box_rounded,
            label: 'Rejoindre avec un code',
            subtitle: 'Entrer un ID de réunion',
            onTap: () => _showJoinWithCodeDialog(),
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMeetingsTab() {
    if (_liveMeetings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.video_call_outlined,
        title: 'Aucune réunion en direct',
        subtitle: 'Les réunions en cours apparaîtront ici',
        actionText: 'Démarrer une réunion',
        onActionPressed: () => showAddParticipantsSheet(context),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshMeetings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _liveMeetings.length,
        itemBuilder: (context, index) {
          final meeting = _liveMeetings[index];
          return _MeetingCard(
            meeting: meeting,
            isDetailed: true,
            onJoin: () => _joinMeeting(meeting),
          );
        },
      ),
    );
  }

  Widget _buildUpcomingMeetingsTab() {
    if (_upcomingMeetings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.event_outlined,
        title: 'Aucune réunion prévue',
        subtitle: 'Planifiez votre prochaine réunion',
        actionText: 'Planifier une réunion',
        onActionPressed: () => _showScheduleMeetingSheet(context),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshMeetings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _upcomingMeetings.length,
        itemBuilder: (context, index) {
          final meeting = _upcomingMeetings[index];
          return _MeetingCard(
            meeting: meeting,
            isDetailed: true,
            onEdit: () => _editMeeting(meeting),
            onDelete: () => _deleteMeeting(meeting),
            onJoin: meeting.isLive ? () => _joinMeeting(meeting) : null,
          );
        },
      ),
    );
  }

  Widget _buildPastMeetingsTab() {
    if (_pastMeetings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history_outlined,
        title: 'Aucune réunion passée',
        subtitle: 'L\'historique de vos réunions apparaîtra ici',
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshMeetings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _pastMeetings.length,
        itemBuilder: (context, index) {
          final meeting = _pastMeetings[index];
          return _MeetingCard(
            meeting: meeting,
            isDetailed: false,
            onDelete: () => _deleteMeeting(meeting),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionText,
    VoidCallback? onActionPressed,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && onActionPressed != null) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onActionPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: Text(actionText),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _refreshMeetings() async {
    // Simulation d'un rafraîchissement des données
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        // Ici vous pouvez actualiser les données depuis votre API
      });
    }
  }

  void _joinMeeting(Meeting meeting) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => MeetingScreen(
        meetingId: meeting.id,
        meetingTitle: meeting.title,
        initialParticipants: meeting.participants,
      ),
    ));
  }

  void _editMeeting(Meeting meeting) {
    _showScheduleMeetingSheet(context, editingMeeting: meeting);
  }

  void _deleteMeeting(Meeting meeting) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la réunion'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${meeting.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _allMeetings.removeWhere((m) => m.id == meeting.id);
              });
              Navigator.pop(context);
              _showSnackbar(context, 'Réunion supprimée');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setState) {
            final filteredMeetings = _allMeetings
                .where((meeting) => meeting.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
                                   meeting.description?.toLowerCase().contains(searchQuery.toLowerCase()) == true)
                .toList();

            return AlertDialog(
              title: const Text('Rechercher une réunion'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Rechercher...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() => searchQuery = value),
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    if (searchQuery.isNotEmpty) ...[
                      SizedBox(
                        height: 300,
                        child: filteredMeetings.isEmpty
                            ? const Center(child: Text('Aucun résultat trouvé'))
                            : ListView.builder(
                                shrinkWrap: true,
                                itemCount: filteredMeetings.length,
                                itemBuilder: (context, index) {
                                  final meeting = filteredMeetings[index];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: meeting.isLive
                                          ? Colors.red
                                          : meeting.isUpcoming
                                              ? AppColors.primary
                                              : Colors.grey,
                                      child: Icon(
                                        meeting.isLive
                                            ? Icons.play_arrow
                                            : Icons.event,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                    title: Text(meeting.title),
                                    subtitle: Text(_MeetingCard(meeting: meeting)._formatMeetingTimestamp(meeting.startTime)),
                                    onTap: () {
                                      Navigator.pop(context);
                                      if (meeting.isLive || meeting.isUpcoming) {
                                        _joinMeeting(meeting);
                                      }
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Fermer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showInstantMeetingOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Démarrer une réunion',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.group_add, color: Colors.white),
              ),
              title: const Text('Avec participants'),
              subtitle: const Text('Inviter des personnes'),
              onTap: () {
                Navigator.pop(context);
                showAddParticipantsSheet(context);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, color: Colors.grey[600]),
              ),
              title: const Text('Solo'),
              subtitle: const Text('Démarrer seul'),
              onTap: () {
                Navigator.pop(context);
                _joinMeeting(Meeting(
                  id: 'solo-${DateTime.now().millisecondsSinceEpoch}',
                  title: 'Réunion Solo',
                  startTime: DateTime.now(),
                  duration: const Duration(hours: 1),
                  participants: [User(id: 'me', name: 'Moi', email: '', lastSeen: DateTime.now())],
                ));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinWithCodeDialog() {
    final codeController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Rejoindre une réunion'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Entrez l\'ID de la réunion :'),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'ID de réunion',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
                hintText: 'Ex: ABC-123-DEF',
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (codeController.text.isNotEmpty) {
                Navigator.pop(context);
                _joinMeeting(Meeting(
                  id: codeController.text,
                  title: 'Réunion ${codeController.text}',
                  startTime: DateTime.now(),
                  duration: const Duration(hours: 1),
                  participants: [],
                ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Rejoindre'),
          ),
        ],
      ),
    );
  }

  void _showScheduleMeetingSheet(BuildContext context, {Meeting? editingMeeting}) {
    final titleController = TextEditingController(text: editingMeeting?.title);
    final descriptionController = TextEditingController(text: editingMeeting?.description);
    DateTime? selectedDate = editingMeeting?.startTime;
    Duration selectedDuration = editingMeeting?.duration ?? const Duration(hours: 1);
    final Set<User> selectedUsers = Set.from(editingMeeting?.participants ?? []);
    bool isRecurring = editingMeeting?.isRecurring ?? false;
    String? recurringPattern = editingMeeting?.recurringPattern;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      editingMeeting != null ? 'Modifier la réunion' : 'Planifier une réunion',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Titre de la réunion *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title),
                      ),
                      onChanged: (value) => setModalState(() {}),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description (optionnelle)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month, color: AppColors.primary),
                      title: Text(
                        selectedDate == null
                          ? 'Choisir une date et une heure *'
                          : DateFormat('dd MMMM yyyy à HH:mm', 'fr_FR').format(selectedDate!),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () async {
                        final now = DateTime.now();
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? now.add(const Duration(hours: 1)),
                          firstDate: now,
                          lastDate: now.add(const Duration(days: 365)),
                        );
                        if (date == null) return;
                        
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedDate != null 
                            ? TimeOfDay.fromDateTime(selectedDate!)
                            : TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
                        );
                        if (time == null) return;
                        
                        setModalState(() {
                          selectedDate = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.timer, color: AppColors.primary),
                      title: Text('Durée: ${_formatDuration(selectedDuration)}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _showDurationPicker(setModalState, selectedDuration, (duration) => selectedDuration = duration),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.people, color: AppColors.primary),
                      title: Text(
                        selectedUsers.isEmpty
                          ? 'Ajouter des participants'
                          : '${selectedUsers.length} participant(s) sélectionné(s)',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _showParticipantSelector(setModalState, selectedUsers),
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.repeat, color: AppColors.primary),
                      title: const Text('Réunion récurrente'),
                      subtitle: isRecurring && recurringPattern != null ? Text(recurringPattern!, style: TextStyle(color: Colors.grey[600])) : const Text('Une seule fois'),
                      value: isRecurring,
                      activeColor: AppColors.primary,
                      onChanged: (value) {
                        setModalState(() { isRecurring = value; if (!value) recurringPattern = null; });
                        if (value) _showRecurrenceOptions(setModalState, (pattern) => recurringPattern = pattern);
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        if (editingMeeting != null) ...[
                          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(modalContext), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 56), side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Annuler', style: TextStyle(color: AppColors.primary)))),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          flex: editingMeeting != null ? 2 : 1,
                          child: ElevatedButton(
                            onPressed: (titleController.text.isNotEmpty && selectedDate != null) ? () {
                                if (editingMeeting != null) {
                                  final index = _allMeetings.indexWhere((m) => m.id == editingMeeting.id);
                                  if (index != -1) {
                                    setState(() {
                                      _allMeetings[index] = Meeting(id: editingMeeting.id, title: titleController.text, startTime: selectedDate!, duration: selectedDuration, participants: selectedUsers.toList(), description: descriptionController.text.isNotEmpty ? descriptionController.text : null, isRecurring: isRecurring, recurringPattern: recurringPattern);
                                      _allMeetings.sort((a, b) => a.startTime.compareTo(b.startTime));
                                    });
                                  }
                                } else {
                                  final newMeeting = Meeting(id: 'meet-${DateTime.now().millisecondsSinceEpoch}', title: titleController.text, startTime: selectedDate!, duration: selectedDuration, participants: selectedUsers.toList(), description: descriptionController.text.isNotEmpty ? descriptionController.text : null, isRecurring: isRecurring, recurringPattern: recurringPattern);
                                  setState(() {
                                    _allMeetings.add(newMeeting);
                                    _allMeetings.sort((a, b) => a.startTime.compareTo(b.startTime));
                                  });
                                }
                                if (context.mounted) {
                                  Navigator.pop(modalContext);
                                  _showSnackbar(context, editingMeeting != null ? 'Réunion modifiée avec succès !' : 'Réunion planifiée avec succès !');
                                }
                              } : null,
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            child: Text(editingMeeting != null ? 'Modifier la réunion' : 'Planifier la réunion', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRecurrenceOptions(StateSetter setModalState, Function(String) onPatternSelected) {
    final patterns = ['Tous les jours', 'Tous les jours ouvrables', 'Toutes les semaines', 'Toutes les 2 semaines', 'Tous les mois'];
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Récurrence', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ...patterns.map((pattern) => ListTile(
              title: Text(pattern),
              onTap: () {
                setModalState(() => onPatternSelected(pattern));
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showDurationPicker(StateSetter setModalState, Duration currentDuration, Function(Duration) onChanged) {
    final durations = [const Duration(minutes: 15), const Duration(minutes: 30), const Duration(minutes: 45), const Duration(hours: 1), const Duration(hours: 1, minutes: 30), const Duration(hours: 2)];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('Choisir la durée', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ...durations.map((duration) => ListTile(
              title: Text(_formatDuration(duration)),
              trailing: currentDuration == duration ? const Icon(Icons.check, color: AppColors.primary) : null,
              onTap: () {
                setModalState(() => onChanged(duration));
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showParticipantSelector(StateSetter setModalState, Set<User> selectedUsers) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7, maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              const Text('Sélectionner les participants', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _allUsers.length,
                  itemBuilder: (context, index) {
                    final user = _allUsers[index];
                    final isSelected = selectedUsers.contains(user);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: CheckboxListTile(
                        secondary: UserAvatar(name: user.name, imageUrl: user.profileImage, radius: 20),
                        title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: Text(user.email),
                        value: isSelected,
                        activeColor: AppColors.primary,
                        onChanged: (bool? value) {
                          setModalState(() {
                            if (value == true) { selectedUsers.add(user); }
                            else { selectedUsers.remove(user); }
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 48)),
                child: Text('Confirmer (${selectedUsers.length})'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      if (minutes == 0) return '${hours}h';
      return '${hours}h ${minutes}min';
    }
    return '${duration.inMinutes}min';
  }

  void showAddParticipantsSheet(BuildContext context) {
    final Set<User> selectedUsers = {};
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
              child: DraggableScrollableSheet(
                expand: false, initialChildSize: 0.7, maxChildSize: 0.9,
                builder: (_, scrollController) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                        const SizedBox(height: 16),
                        Text('Inviter des participants', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ListView.builder(
                            controller: scrollController,
                            itemCount: _allUsers.length,
                            itemBuilder: (context, index) {
                              final user = _allUsers[index];
                              final isSelected = selectedUsers.contains(user);
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: CheckboxListTile(
                                  secondary: UserAvatar(name: user.name, imageUrl: user.profileImage, radius: 20),
                                  title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                  subtitle: Text(user.email),
                                  value: isSelected,
                                  activeColor: AppColors.primary,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      if (value == true) { selectedUsers.add(user); }
                                      else { selectedUsers.remove(user); }
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(modalContext), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50), side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Annuler', style: TextStyle(color: AppColors.primary)))),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: selectedUsers.isEmpty ? null : () {
                                    Navigator.pop(modalContext);
                                    Navigator.of(context).push(MaterialPageRoute(
                                      builder: (context) => MeetingScreen(meetingId: 'instant-${DateTime.now().millisecondsSinceEpoch}', meetingTitle: 'Réunion instantanée', initialParticipants: [User(id: 'me', name: 'Moi', email: 'me@example.com', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=current_user'), ...selectedUsers]),
                                    ));
                                  },
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                                child: Text(selectedUsers.isEmpty ? 'Sélectionner des participants' : 'Démarrer (${selectedUsers.length})', style: const TextStyle(fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({required this.icon, required this.label, this.subtitle, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: (color ?? AppColors.primary).withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: color ?? AppColors.primary, size: 24),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle!, style: TextStyle(color: Colors.grey[600], fontSize: 12)) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
class _MeetingCard extends StatelessWidget {
  final Meeting meeting;
  final bool isDetailed;
  final VoidCallback? onJoin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _MeetingCard({required this.meeting, this.isDetailed = false, this.onJoin, this.onEdit, this.onDelete});

  String _formatMeetingTimestamp(DateTime ts) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final dateToCheck = DateTime(ts.year, ts.month, ts.day);
    final timeFormat = DateFormat('HH:mm').format(ts);

    if (dateToCheck == today) return 'Aujourd\'hui, $timeFormat';
    if (dateToCheck == tomorrow) return 'Demain, $timeFormat';
    return DateFormat('dd MMM, HH:mm', 'fr_FR').format(ts);
  }

  String _getTimeUntilMeeting(DateTime meetingTime) {
    final now = DateTime.now();
    final difference = meetingTime.difference(now);
    if (difference.isNegative) {
      final endTime = meetingTime.add(meeting.duration);
      if (now.isBefore(endTime)) return 'En cours';
      return 'Terminée';
    }
    if (difference.inDays > 0) return 'Dans ${difference.inDays}j';
    if (difference.inHours > 0) return 'Dans ${difference.inHours}h';
    if (difference.inMinutes > 0) return 'Dans ${difference.inMinutes}min';
    return 'Maintenant';
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      if (minutes == 0) return '${hours}h';
      return '${hours}h ${minutes}min';
    }
    return '${duration.inMinutes}min';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeUntil = _getTimeUntilMeeting(meeting.startTime);
    final isLive = meeting.isLive;
    final isPast = meeting.isPast;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isLive ? 4 : 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: isLive ? Border.all(color: Colors.red.withOpacity(0.5), width: 2) : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (isLive) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                                child: Row(mainAxisSize: MainAxisSize.min, children: const [
                                    Icon(Icons.circle, color: Colors.white, size: 8),
                                    SizedBox(width: 4),
                                    Text('EN DIRECT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(child: Text(meeting.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: isPast ? Colors.grey[600] : null), maxLines: 2, overflow: TextOverflow.ellipsis)),
                            if (meeting.isRecurring)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.repeat, size: 12, color: Colors.blue),
                              ),
                          ],
                        ),
                        if (meeting.description != null && isDetailed) ...[
                          const SizedBox(height: 4),
                          Text(meeting.description!, style: theme.textTheme.bodySmall?.copyWith(color: isPast ? Colors.grey[500] : theme.colorScheme.onSurface.withOpacity(0.7)), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ],
                    ),
                  ),
                  if (!isPast && !isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Text(timeUntil, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time_filled, size: 16, color: isPast ? Colors.grey[400] : theme.colorScheme.onSurface.withOpacity(0.7)),
                  const SizedBox(width: 6),
                  Text('${_formatMeetingTimestamp(meeting.startTime)} • ${_formatDuration(meeting.duration)}', style: theme.textTheme.bodyMedium?.copyWith(color: isPast ? Colors.grey[500] : theme.colorScheme.onSurface.withOpacity(0.7))),
                ],
              ),
              if (meeting.participants.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 16, color: isPast ? Colors.grey[400] : theme.colorScheme.onSurface.withOpacity(0.7)),
                    const SizedBox(width: 6),
                    Expanded(child: _buildParticipantAvatars()),
                  ],
                ),
              ],
              if (!isPast) ...[
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onDelete != null) TextButton(onPressed: onDelete, child: const Text('Supprimer', style: TextStyle(color: Colors.red))),
                    if (onEdit != null) TextButton(onPressed: onEdit, child: const Text('Modifier')),
                    const SizedBox(width: 8),
                    if (onJoin != null) ElevatedButton.icon(
                      onPressed: onJoin,
                      icon: const Icon(Icons.video_call),
                      label: const Text('Rejoindre'),
                      style: ElevatedButton.styleFrom(backgroundColor: isLive ? Colors.red : AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticipantAvatars() {
    final participantsToShow = meeting.participants.take(4).toList();
    final remainingCount = meeting.participants.length - participantsToShow.length;

    return Row(
      children: [
        ...participantsToShow.map((user) => Padding(
          padding: const EdgeInsets.only(right: 4.0),
          child: UserAvatar(name: user.name, radius: 14, imageUrl: user.profileImage),
        )),
        if (remainingCount > 0)
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary.withOpacity(0.2),
            child: Text('+$remainingCount', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ),
      ],
    );
  }
}