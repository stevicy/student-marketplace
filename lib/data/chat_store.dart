import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/marketplace_item.dart';
import 'auth_store.dart';

class ConversationMessage {
  final String senderId;
  final String text;
  final String time;

  const ConversationMessage({
    required this.senderId,
    required this.text,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'senderId': senderId,
        'text': text,
        'time': time,
      };

  factory ConversationMessage.fromJson(Map<String, dynamic> json) =>
      ConversationMessage(
        senderId: json['senderId'] as String? ?? '',
        text: json['text'] as String? ?? '',
        time: json['time'] as String? ?? '',
      );
}

class CampusConversation {
  final String id;
  final String itemName;
  final String sellerId;
  final String sellerName;
  final String buyerId;
  final String buyerName;
  final List<ConversationMessage> messages;

  CampusConversation({
    required this.id,
    required this.itemName,
    required this.sellerId,
    required this.sellerName,
    required this.buyerId,
    required this.buyerName,
    required this.messages,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'buyerId': buyerId,
        'buyerName': buyerName,
        'messages': messages.map((entry) => entry.toJson()).toList(),
      };

  factory CampusConversation.fromJson(Map<String, dynamic> json) =>
      CampusConversation(
        id: json['id'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        sellerId: json['sellerId'] as String? ?? '',
        sellerName: json['sellerName'] as String? ?? '',
        buyerId: json['buyerId'] as String? ?? '',
        buyerName: json['buyerName'] as String? ?? '',
        messages: ((json['messages'] as List<dynamic>?) ?? [])
            .map((entry) => ConversationMessage.fromJson(
                Map<String, dynamic>.from(entry as Map)))
            .toList(),
      );
}

/// A shared inbox for accounts used on the same device. No network involved.
class ChatStore extends ChangeNotifier {
  ChatStore._();
  static final ChatStore instance = ChatStore._();

  static const _key = 'campusmart_conversations_v2';
  static const _oldKey = 'campusmart_messages_v1';
  static const _readKey = 'campusmart_message_read_counts_v1';
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  final List<CampusConversation> _threads = [];
  final Map<String, int> _readCounts = {};

  String _readId(CampusConversation conversation, String accountId) =>
      '$accountId|${conversation.id}';

  int _receivedCount(CampusConversation conversation, String accountId) =>
      conversation.messages
          .where((message) => message.senderId != accountId)
          .length;

  int unreadForThread(CampusConversation conversation, String accountId) {
    if (accountId.isEmpty ||
        (accountId != conversation.sellerId &&
            accountId != conversation.buyerId)) {
      return 0;
    }
    final incoming = _receivedCount(conversation, accountId);
    final seen = _readCounts[_readId(conversation, accountId)] ?? 0;
    return incoming > seen ? incoming - seen : 0;
  }

  int unreadCountFor(String accountId) {
    if (accountId.isEmpty) return 0;
    var total = 0;
    for (final conversation in _threads) {
      total += unreadForThread(conversation, accountId);
    }
    return total;
  }

  CampusConversation? find(String id) {
    for (final entry in _threads) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  List<CampusConversation> forAccount(String email) {
    return _threads
        .where((entry) => entry.buyerId == email || entry.sellerId == email)
        .toList()
        .reversed
        .toList();
  }

  Future<void> load() async {
    try {
      final saved = await _prefs.getString(_key);
      _threads.clear();
      if (saved != null) {
        final rows = jsonDecode(saved) as List<dynamic>;
        _threads.addAll(rows.map((entry) => CampusConversation.fromJson(
            Map<String, dynamic>.from(entry as Map))));
      } else {
        await _seedFirstConversation();
        await _save();
      }
      await _loadReadCounts();
      notifyListeners();
    } catch (error) {
      debugPrint('Unable to restore conversations: $error');
    }
  }

  Future<void> _loadReadCounts() async {
    _readCounts.clear();
    final raw = await _prefs.getString(_readKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _readCounts.addAll(decoded.map((key, value) =>
            MapEntry(key, (value as num).toInt())));
        return;
      } catch (error) {
        debugPrint('Unable to restore read status: $error');
      }
    }
    // Previously saved conversations start as read, so the app doesn't
    // suddenly show unread numbers for old sample chat history.
    for (final conversation in _threads) {
      _readCounts[_readId(conversation, conversation.buyerId)] =
          _receivedCount(conversation, conversation.buyerId);
      _readCounts[_readId(conversation, conversation.sellerId)] =
          _receivedCount(conversation, conversation.sellerId);
    }
    await _saveReadCounts();
  }

  Future<void> _saveReadCounts() async =>
      _prefs.setString(_readKey, jsonEncode(_readCounts));

  Future<void> markRead(String conversationId) async {
    final conversation = find(conversationId);
    final accountId = AuthStore.instance.email;
    if (conversation == null || accountId.isEmpty ||
        (accountId != conversation.sellerId &&
            accountId != conversation.buyerId)) {
      return;
    }
    final id = _readId(conversation, accountId);
    final latest = _receivedCount(conversation, accountId);
    if ((_readCounts[id] ?? 0) >= latest) return;
    _readCounts[id] = latest;
    notifyListeners();
    try {
      await _saveReadCounts();
    } catch (error) {
      debugPrint('Could not save read status: $error');
    }
  }

  Future<void> _seedFirstConversation() async {
    const sellerId = AuthStore.sellerEmail;
    const buyerId = AuthStore.buyerEmail;
    final messages = <ConversationMessage>[
      const ConversationMessage(
        senderId: buyerId,
        text: 'Hi! Is the P.E. uniform available?',
        time: '10:20 AM',
      ),
      const ConversationMessage(
        senderId: sellerId,
        text: 'Yes, size Medium.',
        time: '10:22 AM',
      ),
      const ConversationMessage(
        senderId: buyerId,
        text: 'Can we meet at school?',
        time: '10:23 AM',
      ),
      const ConversationMessage(
        senderId: sellerId,
        text: 'Sure, at the library.',
        time: '10:25 AM',
      ),
    ];

    // Preserve messages previously sent in the first version of CampusMart.
    final old = await _prefs.getString(_oldKey);
    if (old != null) {
      try {
        final previous = jsonDecode(old) as Map<String, dynamic>;
        final entries = previous['Kyle|P.E. Uniform'] as List<dynamic>?;
        if (entries != null && entries.isNotEmpty) {
          messages
            ..clear()
            ..addAll(entries.map((entry) {
              final value = Map<String, dynamic>.from(entry as Map);
              return ConversationMessage(
                senderId: value['isMe'] == true ? sellerId : buyerId,
                text: value['text'] as String? ?? '',
                time: value['time'] as String? ?? '',
              );
            }));
        }
      } catch (error) {
        debugPrint('Previous sample conversation could not be migrated: $error');
      }
    }

    _threads.add(CampusConversation(
      id: 'buyer@campusmart.app|seller@campusmart.app|Kyle|P.E. Uniform|350',
      itemName: 'P.E. Uniform',
      sellerId: sellerId,
      sellerName: 'Kyle',
      buyerId: buyerId,
      buyerName: 'Campus Buyer',
      messages: messages,
    ));
  }

  String _keyFor(MarketplaceItem item, String buyerId, String sellerId) {
    final listingKey = item.id ?? '${item.seller}|${item.name}|${item.price}';
    return '$buyerId|$sellerId|$listingKey';
  }

  Future<CampusConversation?> openForItem(MarketplaceItem item) async {
    final userId = AuthStore.instance.email;
    final sellerId = item.sellerId == 'demo@campusmart.app'
        ? AuthStore.sellerEmail
        : (item.sellerId ?? AuthStore.sellerEmail);
    if (userId.isEmpty || userId == sellerId) return null;
    final id = _keyFor(item, userId, sellerId);
    final found = find(id);
    if (found != null) return found;

    final created = CampusConversation(
      id: id,
      itemName: item.name,
      sellerId: sellerId,
      sellerName: item.seller,
      buyerId: userId,
      buyerName: AuthStore.instance.displayName,
      messages: [],
    );
    _threads.add(created);
    notifyListeners();
    try {
      await _save();
    } catch (error) {
      debugPrint('Conversation not saved yet: $error');
    }
    return created;
  }

  Future<bool> send(String threadId, String text, String time) async {
    final conversation = find(threadId);
    final userId = AuthStore.instance.email;
    if (conversation == null || userId.isEmpty || text.trim().isEmpty ||
        (conversation.buyerId != userId && conversation.sellerId != userId)) {
      return false;
    }
    final newMessage = ConversationMessage(
      senderId: userId,
      text: text.trim(),
      time: time,
    );
    conversation.messages.add(newMessage);
    notifyListeners();
    try {
      await _save();
      _threads.remove(conversation);
      _threads.add(conversation);
      notifyListeners();
      return true;
    } catch (error) {
      conversation.messages.remove(newMessage);
      notifyListeners();
      debugPrint('Message could not be saved on this device: $error');
      return false;
    }
  }

  Future<void> _save() => _prefs.setString(
        _key,
        jsonEncode(_threads.map((entry) => entry.toJson()).toList()),
      );
}
