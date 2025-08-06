
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user.dart';
import '../../models/story.dart';
import '../../models/call_log.dart';
import '../../widgets/user_avatar.dart';
import '../story/story_screen.dart';
import '../../utils/colors.dart';

class StoriesTab extends StatefulWidget {
  const StoriesTab({super.key});
  @override
  State<StoriesTab> createState() => _StoriesTabState();
}

class _StoriesTabState extends State<StoriesTab> {
  List<Story> _stories = [];
  List<CallLog> _callLogs = [];

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    final user1 = User(id: '1', name: 'Sophia Carter', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704d');
    final user2 = User(id: '2', name: 'Ethan Bennett', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704e');
    final user3 = User(id: '3', name: 'Olivia Harper', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704f');
    
    setState(() {
      _stories = [
        Story(user: user1, items: [StoryItem(url: 'https://picsum.photos/id/10/1080/1920', mediaType: MediaType.image)]),
        Story(user: user2, items: [StoryItem(url: 'https://picsum.photos/id/20/1080/1920', mediaType: MediaType.image)]),
        Story(user: user3, items: [StoryItem(url: 'https://picsum.photos/id/30/1080/1920', mediaType: MediaType.image)]),
      ];

      _callLogs = [
        CallLog(id: 'c1', user: user1, timestamp: DateTime.now().subtract(const Duration(hours: 1)), type: CallType.video, status: CallStatus.missed),
        CallLog(id: 'c2', user: user2, timestamp: DateTime.now().subtract(const Duration(hours: 3)), type: CallType.audio, status: CallStatus.outgoing, duration: const Duration(minutes: 5, seconds: 21)),
        CallLog(id: 'c3', user: user3, timestamp: DateTime.now().subtract(const Duration(days: 1)), type: CallType.video, status: CallStatus.incoming, duration: const Duration(minutes: 12, seconds: 45)),
        CallLog(id: 'c4', user: user1, timestamp: DateTime.now().subtract(const Duration(days: 2)), type: CallType.audio, status: CallStatus.missed),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _buildStoriesCarousel(),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Appels Récents',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        ..._callLogs.map((log) => _CallLogRow(log: log)),
      ],
    );
  }

  // --- CORRECTION APPLIQUÉE ICI ---
  Widget _buildStoriesCarousel() {
    // Si la liste est vide, on retourne un conteneur vide de la bonne hauteur
    // pour éviter les erreurs et ne pas perturber le layout.
    if (_stories.isEmpty) {
      return const SizedBox(height: 110);
    }
    
    // Si la liste contient des données, on construit le ListView.
    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        // On utilise la variable _stories, ce qui corrige l'avertissement "unused_field".
        itemCount: _stories.length,
        itemBuilder: (context, index) {
          final story = _stories[index];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => StoryScreen(stories: _stories, initialStoryIndex: index),
              ));
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Column(
                children: [
                  UserAvatar(imageUrl: story.user.profileImage, name: story.user.name, radius: 32, showBorder: true),
                  const SizedBox(height: 8),
                  Text(story.user.name.split(' ')[0], style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  // --- FIN DE LA CORRECTION ---
}

class _CallLogRow extends StatelessWidget {
  final CallLog log;
  const _CallLogRow({required this.log});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMissed = log.status == CallStatus.missed;
    final subtitleColor = isMissed ? AppColors.error : theme.textTheme.bodySmall?.color;

    return ListTile(
      leading: UserAvatar(imageUrl: log.user.profileImage, name: log.user.name, radius: 24),
      title: Text(log.user.name, style: TextStyle(fontWeight: FontWeight.w500, color: subtitleColor)),
      subtitle: Row(
        children: [
          Icon(_getStatusIcon(), size: 16, color: subtitleColor),
          const SizedBox(width: 4),
          Text(_formatTimestamp(log.timestamp), style: TextStyle(color: subtitleColor)),
        ],
      ),
      trailing: IconButton(
        icon: Icon(log.type == CallType.video ? Icons.videocam : Icons.call, color: AppColors.primary),
        onPressed: () {},
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (log.status) {
      case CallStatus.incoming:
        return Icons.call_received;
      case CallStatus.outgoing:
        return Icons.call_made;
      case CallStatus.missed:
        return Icons.call_missed;
    }
  }

  String _formatTimestamp(DateTime ts) {
    final now = DateTime.now();
    if (ts.year == now.year && ts.month == now.month && ts.day == now.day) {
      return DateFormat('HH:mm').format(ts);
    } else {
      return DateFormat('dd MMM').format(ts);
    }
  }
}