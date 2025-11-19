import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/core/config/supabase_config.dart';

class ChatMessageRow {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final String type;
  final String? mediaUrl;
  final bool isRead;
  final bool isDeleted;
  final DateTime createdAt;

  ChatMessageRow({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.type,
    this.mediaUrl,
    required this.isRead,
    required this.isDeleted,
    required this.createdAt,
  });

  factory ChatMessageRow.fromMap(Map<String, dynamic> map) {
    return ChatMessageRow(
      id: map['id'] as String,
      conversationId: map['conversation_id'] as String,
      senderId: map['sender_id'] as String,
      content: (map['content'] ?? '') as String,
      type: (map['type'] ?? 'text') as String,
      mediaUrl: map['media_url'] as String?,
      isRead: (map['is_read'] ?? false) as bool,
      isDeleted: (map['is_deleted'] ?? false) as bool,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class ConversationRow {
  final String id;
  final String type;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastMessageAt;

  ConversationRow({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    required this.lastMessageAt,
  });

  factory ConversationRow.fromMap(Map<String, dynamic> map) {
    return ConversationRow(
      id: map['id'] as String,
      type: map['type'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      lastMessageAt: map['last_message_at'] != null
          ? DateTime.parse(map['last_message_at'] as String)
          : null,
    );
  }
}

class SupabaseChatService {
  SupabaseClient get _client => SupabaseConfig.client;

  Future<String> getOrCreateDirectConversation({
    required String otherUserId,
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw StateError('Not authenticated');
    }

    final resp = await _client.rpc('get_or_create_conversation', params: {
      'user1_id': currentUser.id,
      'user2_id': otherUserId,
    });

    if (resp == null) {
      throw StateError('Failed to get/create conversation');
    }

    // Supabase returns the UUID as string
    return resp as String;
  }

  Future<void> sendTextMessage({
    required String conversationId,
    required String text,
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw StateError('Not authenticated');
    }

    // Insert message
    await _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': currentUser.id,
      'content': text,
      'type': 'text',
      'is_read': false,
      'is_deleted': false,
    });

    // Update conversation's last_message_at
    await _client.from('conversations').update({
      'last_message_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', conversationId);
  }

  Stream<List<ChatMessageRow>> watchMessages(String conversationId) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map((r) => ChatMessageRow.fromMap(r)).toList());
  }

  Future<List<ConversationRow>> listMyConversations() async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) return [];

    final rows = await _client
        .from('conversation_participants')
        .select('conversation_id, conversations!inner(*)')
        .eq('user_id', currentUser.id);

    return (rows as List)
        .map((r) => ConversationRow.fromMap(r['conversations'] as Map<String, dynamic>))
        .toList();
  }

  Stream<int> watchConversationsCount() {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) return Stream.value(0);

    return _client
        .from('conversation_participants')
        .stream(primaryKey: ['id'])
        .eq('user_id', currentUser.id)
        .map((rows) => rows.length);
  }

  Future<List<Map<String, dynamic>>> getMyConversationsWithDetails() async {
    final currentUser = _client.auth.currentUser;
    print('👤 Current user: ${currentUser?.id}');
    if (currentUser == null) {
      print('❌ No authenticated user');
      return [];
    }

    try {
      // Get all conversations for current user
      print('🔍 Fetching conversation_participants...');
      final participantsData = await _client
          .from('conversation_participants')
          .select('conversation_id')
          .eq('user_id', currentUser.id);

      print('📊 Found ${(participantsData as List).length} participant records');
      if (participantsData.isEmpty) {
        print('⚠️ No conversations found for user');
        return [];
      }

      final conversationIds = (participantsData as List)
          .map((p) => p['conversation_id'] as String)
          .toList();

      // Get conversation details with last message
      final conversations = await _client
          .from('conversations')
          .select('id, type, created_at, last_message_at')
          .inFilter('id', conversationIds)
          .order('last_message_at', ascending: false);

      List<Map<String, dynamic>> result = [];

      for (var conv in conversations as List) {
        final convId = conv['id'] as String;

        // Get other participant
        final otherParticipants = await _client
            .from('conversation_participants')
            .select('user_id')
            .eq('conversation_id', convId)
            .neq('user_id', currentUser.id)
            .limit(1);

        if (otherParticipants.isEmpty) continue;

        final otherUserId = otherParticipants[0]['user_id'] as String;

        // Get other user profile
        final profile = await _client
            .from('profiles')
            .select('id, first_name, last_name, email, avatar_url')
            .eq('id', otherUserId)
            .single();
        
        final fullName = profile['first_name'] != null && profile['last_name'] != null
            ? '${profile['first_name']} ${profile['last_name']}'
            : profile['first_name'] ?? profile['last_name'] ?? profile['email'] ?? 'Unknown';

        // Get last message
        final lastMessages = await _client
            .from('messages')
            .select('content, created_at, sender_id')
            .eq('conversation_id', convId)
            .order('created_at', ascending: false)
            .limit(1);

        // Get unread count
        final unreadMessages = await _client
            .from('messages')
            .select('id')
            .eq('conversation_id', convId)
            .eq('is_read', false)
            .neq('sender_id', currentUser.id);

        result.add({
          'conversation_id': convId,
          'other_user_id': otherUserId,
          'other_user_name': fullName,
          'other_user_email': profile['email'] ?? '',
          'other_user_avatar': profile['avatar_url'] ?? '',
          'last_message': lastMessages.isNotEmpty ? lastMessages[0]['content'] : '',
          'last_message_time': lastMessages.isNotEmpty ? lastMessages[0]['created_at'] : conv['created_at'],
          'unread_count': (unreadMessages as List).length,
        });
      }

      return result;
    } catch (e) {
      print('Error fetching conversations: $e');
      return [];
    }
  }
}
