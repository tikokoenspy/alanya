// lib/models/message.dart
import 'package:equatable/equatable.dart';

class Message extends Equatable {
  final String id;
  final String senderId;
  final String? recipientId;
  final String content;
  final DateTime timestamp;
  final MessageType type;
  final MessageStatus status;
  final List<String>? attachments; // AJOUTÉ : Pour gérer les pièces jointes (images, etc.)

  const Message({
    required this.id,
    required this.senderId,
    this.recipientId,
    required this.content,
    required this.timestamp,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    this.attachments, // AJOUTÉ : Le paramètre dans le constructeur
  });

  @override
  // AJOUTÉ : 'attachments' ajouté aux props pour une comparaison correcte
  List<Object?> get props => [id, attachments, status];

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['senderId'],
      recipientId: json['recipientId'],
      content: json['content'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      type: MessageType.values.byName(json['type'] ?? 'text'),
      status: MessageStatus.values.byName(json['status'] ?? 'sent'),
      // AJOUTÉ : Logique pour lire les pièces jointes depuis le JSON
      attachments: json['attachments'] != null ? List<String>.from(json['attachments']) : null,
    );
  }

  // AJOUTÉ : La méthode toJson pour convertir l'objet en Map (pour l'envoyer au serveur)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'recipientId': recipientId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name, // .name est plus sûr que .toString()
      'status': status.name,
      'attachments': attachments,
    };
  }

  // AJOUTÉ : La méthode copyWith pour créer une copie modifiée de l'objet
  Message copyWith({
    String? id,
    String? senderId,
    String? recipientId,
    String? content,
    DateTime? timestamp,
    MessageType? type,
    MessageStatus? status,
    List<String>? attachments,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
    );
  }
}

enum MessageType { text, image, video }
enum MessageStatus { sending, sent, delivered, read, failed }