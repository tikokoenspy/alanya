
import 'user.dart';

enum CallType { video, audio }
enum CallStatus { missed, outgoing, incoming }

/// Représente une entrée dans l'historique des appels.
class CallLog {
  final String id;
  final User user; // L'interlocuteur principal
  final DateTime timestamp;
  final CallType type;
  final CallStatus status;
  final Duration duration;

  CallLog({
    required this.id,
    required this.user,
    required this.timestamp,
    required this.type,
    required this.status,
    this.duration = Duration.zero,
  });
}