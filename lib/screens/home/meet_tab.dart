import 'package:flutter/material.dart';
import '../../utils/colors.dart';
import '../../widgets/user_avatar.dart';

class MeetTab extends StatefulWidget {
  const MeetTab({super.key});

  @override
  State<MeetTab> createState() => _MeetTabState();
}

class _MeetTabState extends State<MeetTab> {
  final List<Meeting> _upcomingMeetings = [
    Meeting(
      id: '1',
      title: 'Team Sync',
      description: 'Weekly team synchronization meeting',
      startTime: DateTime.now().add(const Duration(hours: 2)),
      duration: const Duration(hours: 1),
      participants: ['John Doe', 'Jane Smith', 'Bob Johnson'],
      isRecurring: true,
    ),
    Meeting(
      id: '2',
      title: 'Client Presentation',
      description: 'Quarterly business review with client',
      startTime: DateTime.now().add(const Duration(hours: 4, minutes: 30)),
      duration: const Duration(hours: 2),
      participants: ['Sarah Wilson', 'Mike Brown', 'Lisa Davis'],
      isRecurring: false,
    ),
    Meeting(
      id: '3',
      title: 'Project Review',
      description: 'Monthly project status and planning',
      startTime: DateTime.now().add(const Duration(days: 1)),
      duration: const Duration(minutes: 90),
      participants: ['Alex Thompson', 'Emma Garcia', 'Ryan Lee'],
      isRecurring: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuickActions(),
          const SizedBox(height: 24),
          _buildUpcomingSection(),
          const SizedBox(height: 16),
          Expanded(
            child: _buildMeetingsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.video_call,
                  label: 'Nouvelle réunion',
                  color: AppColors.primary,
                  onTap: () => _startInstantMeeting(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.calendar_today,
                  label: 'Planifier',
                  color: AppColors.primaryLight,
                  onTap: () => _scheduleMeeting(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.screen_share,
                  label: 'Partager écran',
                  color: Colors.green,
                  onTap: () => _shareScreen(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.link,
                  label: 'Rejoindre',
                  color: Colors.orange,
                  onTap: () => _joinMeeting(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Réunions à venir',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        TextButton(
          onPressed: () {
            // Voir toutes les réunions
          },
          child: const Text(
            'Voir tout',
            style: TextStyle(color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildMeetingsList() {
    if (_upcomingMeetings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_available,
              size: 64,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune réunion prévue',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _upcomingMeetings.length,
      itemBuilder: (context, index) {
        return _buildMeetingCard(_upcomingMeetings[index]);
      },
    );
  }

  Widget _buildMeetingCard(Meeting meeting) {
    final timeUntil = meeting.startTime.difference(DateTime.now());
    final isToday = meeting.startTime.day == DateTime.now().day;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: timeUntil.inMinutes <= 15 && timeUntil.inMinutes > 0
              ? AppColors.primary.withOpacity(0.5)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  meeting.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (meeting.isRecurring)
                const Icon(
                  Icons.repeat,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
          if (meeting.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              meeting.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: isToday ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                _formatMeetingTime(meeting),
                style: TextStyle(
                  fontSize: 14,
                  color: isToday ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              const Spacer(),
              Text(
                '${meeting.participants.length} participants',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...meeting.participants.take(3).map((name) => Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: UserAvatar(
                      name: name,
                      radius: 12,
                    ),
                  )),
              if (meeting.participants.length > 3)
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '+${meeting.participants.length - 3}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              if (timeUntil.inMinutes <= 15 && timeUntil.inMinutes > 0)
                ElevatedButton(
                  onPressed: () => _joinMeetingById(meeting.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('Rejoindre'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatMeetingTime(Meeting meeting) {
    final now = DateTime.now();
    final difference = meeting.startTime.difference(now);

    if (difference.inDays > 0) {
      return 'Dans ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'Dans ${difference.inHours}h ${difference.inMinutes % 60}min';
    } else if (difference.inMinutes > 0) {
      return 'Dans ${difference.inMinutes} minutes';
    } else if (difference.inMinutes > -30) {
      return 'En cours';
    } else {
      return 'Terminée';
    }
  }

  void _startInstantMeeting() {
    // Démarrer une réunion instantanée
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Démarrage de la réunion...')),
    );
  }

  void _scheduleMeeting() {
    // Planifier une réunion
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture du planificateur...')),
    );
  }

  void _shareScreen() {
    // Partager l'écran
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partage d\'écran...')),
    );
  }

  void _joinMeeting() {
    // Rejoindre une réunion avec un ID
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saisir l\'ID de réunion...')),
    );
  }

  void _joinMeetingById(String meetingId) {
    // Rejoindre une réunion spécifique
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Connexion à la réunion $meetingId...')),
    );
  }
}

class Meeting {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final Duration duration;
  final List<String> participants;
  final bool isRecurring;

  Meeting({
    required this.id,
    required this.title,
    this.description = '',
    required this.startTime,
    required this.duration,
    required this.participants,
    this.isRecurring = false,
  });
}