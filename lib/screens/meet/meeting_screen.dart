//---> PATH: lib/screens/meet/meeting_screen.dart
// [REMPLACEZ L'INTÉGRALITÉ DE CE FICHIER]

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../models/user.dart';
import '../../utils/colors.dart';
import '../../widgets/user_avatar.dart';

/// L'écran principal d'une réunion en cours.
/// Affiche la vue des participants et les contrôles de l'appel.
class MeetingScreen extends StatefulWidget {
  final String meetingId;
  final String? meetingTitle;
  final List<User>? initialParticipants;
  
  const MeetingScreen({
    super.key, 
    required this.meetingId,
    this.meetingTitle,
    this.initialParticipants,
  });

  @override
  State<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends State<MeetingScreen> {
  // État des contrôles de l'appel
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isSpeakerOn = true;
  bool _isScreenSharing = false;

  // Gestion du temps de l'appel
  Timer? _callTimer;
  int _callDurationSeconds = 0;

  // Données des participants
  late List<User> _participants;
  User? _mainParticipant;

  // Gestion de la visibilité des contrôles
  bool _areControlsVisible = true;
  Timer? _controlsVisibilityTimer;

  @override
  void initState() {
    super.initState();
    _initializeParticipants();
    _startCallTimer();
    
    // La barre de statut est masquée pour une immersion totale.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startControlsTimer();
  }

  void _initializeParticipants() {
    // Utilise les participants fournis ou des données par défaut
    _participants = widget.initialParticipants ?? [
      User(
        id: '1', 
        name: 'Moi', 
        email: 'moi@example.com', 
        lastSeen: DateTime.now(), 
        profileImage: 'https://i.pravatar.cc/150?u=current_user'
      ),
      User(
        id: '2', 
        name: 'Sophia Carter', 
        email: 'sophia@example.com', 
        lastSeen: DateTime.now(), 
        profileImage: 'https://i.pravatar.cc/150?u=sophia_carter'
      ),
      User(
        id: '3', 
        name: 'Ethan Bennett', 
        email: 'ethan@example.com', 
        lastSeen: DateTime.now(), 
        profileImage: 'https://i.pravatar.cc/150?u=ethan_bennett'
      ),
      User(
        id: '4', 
        name: 'Olivia Harper', 
        email: 'olivia@example.com', 
        lastSeen: DateTime.now(), 
        profileImage: 'https://i.pravatar.cc/150?u=olivia_harper'
      ),
    ];
    
    // Le premier participant est affiché en grand par défaut.
    _mainParticipant = _participants.first;
  }

  @override
  void dispose() {
    // On restaure la barre de statut en quittant l'écran.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controlsVisibilityTimer?.cancel();
    _callTimer?.cancel();
    super.dispose();
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _callDurationSeconds++;
        });
      }
    });
  }

  String _formatCallDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  /// Cache les contrôles après quelques secondes d'inactivité.
  void _startControlsTimer() {
    _controlsVisibilityTimer?.cancel();
    _controlsVisibilityTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _areControlsVisible = false);
      }
    });
  }

  /// Affiche les contrôles lorsque l'utilisateur touche l'écran.
  void _toggleControlsVisibility() {
    setState(() {
      _areControlsVisible = !_areControlsVisible;
    });
    if (_areControlsVisible) {
      _startControlsTimer();
    }
  }

  void _showParticipantsList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Participants (${_participants.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ..._participants.map((participant) => ListTile(
                leading: UserAvatar(
                  name: participant.name,
                  imageUrl: participant.profileImage,
                  radius: 20,
                ),
                title: Text(
                  participant.name,
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (participant.id == '1') // Moi
                      const Icon(Icons.mic_off, color: Colors.red, size: 16)
                    else
                      const Icon(Icons.mic, color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    const Icon(Icons.videocam, color: Colors.green, size: 16),
                  ],
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: GestureDetector(
        onTap: _toggleControlsVisibility,
        child: Stack(
          children: [
            // Vue principale du participant
            _buildParticipantView(_mainParticipant, isMainView: true),

            // Barre supérieure avec les infos de l'appel
            _buildTopBar(),
            
            // Barre inférieure avec les contrôles
            _buildBottomBar(),

            // Liste des autres participants en bas
            _buildParticipantThumbnails(),
          ],
        ),
      ),
    );
  }

  /// Construit la barre supérieure (infos et actions).
  Widget _buildTopBar() {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      top: _areControlsVisible ? 0 : -120,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 10, 
          left: 16, 
          right: 16, 
          bottom: 10
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: _buildCallInfo()),
            const SizedBox(width: 16),
            Row(
              children: [
                IconButton(
                  onPressed: _showParticipantsList,
                  icon: const Icon(Icons.people_outline),
                  color: Colors.white,
                  iconSize: 24,
                ),
                IconButton(
                  onPressed: () {
                    // Logique pour changer de caméra (avant/arrière)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Changement de caméra...')),
                    );
                  },
                  icon: const Icon(Icons.flip_camera_ios_outlined),
                  color: Colors.white,
                  iconSize: 24,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construit les informations de l'appel (ID et durée).
  Widget _buildCallInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.meetingTitle ?? "Réunion ${widget.meetingId}",
          style: const TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold, 
            fontSize: 16
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatCallDuration(_callDurationSeconds),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }

  /// Construit la barre inférieure avec les boutons de contrôle.
  Widget _buildBottomBar() {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      bottom: _areControlsVisible ? 0 : -180,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 20, 
          top: 20,
          left: 16,
          right: 16,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
            end: Alignment.topCenter,
            begin: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Première ligne de contrôles
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ControlButton(
                  icon: _isMuted ? Icons.mic_off : Icons.mic,
                  label: _isMuted ? 'Activé micro' : 'Couper micro',
                  isActive: _isMuted,
                  onTap: () => setState(() => _isMuted = !_isMuted),
                ),
                _ControlButton(
                  icon: _isCameraOff ? Icons.videocam_off : Icons.videocam,
                  label: _isCameraOff ? 'Activé caméra' : 'Couper caméra',
                  isActive: _isCameraOff,
                  onTap: () => setState(() => _isCameraOff = !_isCameraOff),
                ),
                _ControlButton(
                  icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                  label: _isSpeakerOn ? 'Couper audio' : 'Activé audio',
                  onTap: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
                _ControlButton(
                  icon: Icons.screen_share,
                  label: _isScreenSharing ? 'Arrêter partage' : 'Partager écran',
                  isActive: _isScreenSharing,
                  onTap: () => setState(() => _isScreenSharing = !_isScreenSharing),
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Bouton quitter centré
            _ControlButton(
              icon: Icons.call_end,
              label: 'Quitter',
              backgroundColor: AppColors.error,
              onTap: () => _showEndCallDialog(),
              isLarge: true,
            ),
          ],
        ),
      ),
    );
  }

  void _showEndCallDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkBackground,
        title: const Text(
          'Quitter la réunion',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir quitter cette réunion ?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Ferme le dialog
              Navigator.pop(context); // Ferme l'écran de réunion
            },
            child: const Text(
              'Quitter',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  /// Construit la liste des vignettes des autres participants.
  Widget _buildParticipantThumbnails() {
    final otherParticipants = _participants
        .where((p) => p.id != _mainParticipant?.id)
        .toList();
    
    if (otherParticipants.isEmpty) return const SizedBox.shrink();
    
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      bottom: _areControlsVisible ? 160 : 20,
      left: 0,
      right: 0,
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: otherParticipants.length,
        itemBuilder: (context, index) {
          final participant = otherParticipants[index];
          return GestureDetector(
            onTap: () {
              // Permet de changer le participant principal affiché.
              setState(() {
                _mainParticipant = participant;
              });
            },
            child: _buildParticipantView(participant, isMainView: false),
          );
        },
      ),
    );
  }

  /// Construit la vue vidéo d'un participant (principale ou vignette).
  Widget _buildParticipantView(User? user, {required bool isMainView}) {
    if (user == null) return Container();

    final view = Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: isMainView ? null : Border.all(color: Colors.white60, width: 2),
        borderRadius: isMainView ? null : BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Simuler une vue vidéo avec l'avatar de l'utilisateur
          Center(
            child: isMainView 
              ? UserAvatar(
                  name: user.name,
                  imageUrl: user.profileImage,
                  radius: 60,
                )
              : UserAvatar(
                  name: user.name,
                  imageUrl: user.profileImage,
                  radius: 25,
                ),
          ),
          // Nom du participant
          Positioned(
            bottom: isMainView ? 20 : 8,
            left: isMainView ? 20 : 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMainView ? 14 : 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          // Indicateur de statut micro
          if (user.id == '1' && _isMuted) // Moi et muté
            Positioned(
              top: isMainView ? 20 : 8,
              right: isMainView ? 20 : 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mic_off,
                  color: Colors.white,
                  size: isMainView ? 20 : 12,
                ),
              ),
            ),
        ],
      ),
    );

    return isMainView 
      ? Positioned.fill(child: view)
      : Container(
          width: 80, 
          margin: const EdgeInsets.only(right: 8), 
          child: view,
        );
  }
}

/// Widget privé pour un bouton de contrôle.
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final bool isActive;
  final bool isLarge;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.isActive = false,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isActive 
        ? AppColors.primary 
        : (backgroundColor ?? Colors.white.withOpacity(0.2));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(isLarge ? 20 : 16),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon, 
              color: Colors.white, 
              size: isLarge ? 32 : 24,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label, 
          style: TextStyle(
            color: Colors.white, 
            fontSize: isLarge ? 14 : 12,
            fontWeight: isLarge ? FontWeight.w500 : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}