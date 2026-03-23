import 'dart:async';
import 'package:get/get.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';

enum MessageStatus { sending, sent, delivered, failed }
enum InitState { idle, loading, success, error }

class ChatMessageItem {
  final int id;
  final String content;
  final String createdAt;
  final int senderId;
  final int receiverId;
  final bool mine;
  bool isRead;
  MessageStatus status;
  final bool isOptimistic;

  ChatMessageItem({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.senderId,
    required this.receiverId,
    required this.mine,
    this.isRead = false,
    this.status = MessageStatus.sent,
    this.isOptimistic = false,
  });

  factory ChatMessageItem.fromChatMessage(ChatMessage msg) {
    return ChatMessageItem(
      id: msg.id,
      content: msg.content,
      createdAt: msg.createdAt,
      senderId: msg.senderId,
      receiverId: msg.receiverId,
      mine: msg.mine,
      isRead: msg.isRead,
      status: MessageStatus.delivered,
      isOptimistic: false,
    );
  }

  ChatMessageItem copyWith({
    int? id,
    String? content,
    String? createdAt,
    int? senderId,
    int? receiverId,
    bool? mine,
    bool? isRead,
    MessageStatus? status,
    bool? isOptimistic,
  }) {
    return ChatMessageItem(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      mine: mine ?? this.mine,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      isOptimistic: isOptimistic ?? this.isOptimistic,
    );
  }
}

class ChatController extends GetxController {
  final ChatRepo _chatRepo;

  ChatController({required ChatRepo chatRepo}) : _chatRepo = chatRepo;

  final RxList<ChatMessageItem> messages = <ChatMessageItem>[].obs;
  final Rx<InitState> initState = InitState.idle.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final RxString error = ''.obs;
  final RxString customerProfileUrl = ''.obs;
  final RxString providerProfileUrl = ''.obs;
  final RxInt conversationId = 0.obs;

  Timer? _pollingTimer;
  final Set<int> _seenMessageIds = {};
  int? _lastMessageTimestamp;
  bool _isScreenVisible = false;
  bool _userIsTyping = false;
  int _consecutiveEmptyPolls = 0;

  static const Duration _normalPollingInterval = Duration(seconds: 5);
  static const Duration _activePollingInterval = Duration(seconds: 2);
  static const Duration _idlePollingInterval = Duration(seconds: 10);

  int? _currentProviderId;
  String? _myId;

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message) {
    print('[$_timestamp] [CHAT $prefix] $message');
  }

  void setScreenVisible(bool visible) {
    _isScreenVisible = visible;
    if (visible) {
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  void setUserTyping(bool isTyping) {
    _userIsTyping = isTyping;
    _updatePollingInterval();
  }

  void _updatePollingInterval() {
    if (!_isScreenVisible) return;
    
    final interval = _userIsTyping 
        ? _activePollingInterval 
        : _normalPollingInterval;
    
    if (_pollingTimer?.isActive == true) {
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(interval, (_) => _pollNewMessages());
    }
  }

  Future<void> initialize(int providerId) async {
    _log('INIT', '========================================');
    _log('INIT', '>>> STARTING INITIALIZATION');
    _log('INIT', 'Provider ID received: $providerId');
    
    // Step 1: Validate providerId
    if (providerId <= 0) {
      _log('INIT ERROR', 'Invalid provider ID: $providerId');
      error.value = 'Invalid provider';
      initState.value = InitState.error;
      isLoading.value = false;
      return;
    }
    
    _currentProviderId = providerId;
    
    // Step 2: Get customer ID
    _log('INIT', 'Step 1: Getting customer ID...');
    _myId = await _chatRepo.getMyId();
    
    if (_myId == null || _myId!.isEmpty) {
      _log('INIT ERROR', '!!! customerId is NULL or empty !!!');
      error.value = 'User not authenticated. Please log in again.';
      initState.value = InitState.error;
      isLoading.value = false;
      return;
    }
    _log('INIT', 'Customer ID: $_myId');
    
    // Step 3: Set loading state
    initState.value = InitState.loading;
    isLoading.value = true;
    _log('STATE', 'initState = loading, isLoading = true');
    
    // Step 4: Get or create conversation
    _log('INIT', 'Step 2: Getting or creating conversation...');
    final convId = await _chatRepo.getOrCreateConversation(
      providerId: providerId,
    );
    
    if (convId == null || convId <= 0) {
      _log('INIT ERROR', '!!! chatId/conversationId is NULL or invalid: $convId !!!');
      error.value = 'Failed to create conversation. Please try again.';
      initState.value = InitState.error;
      isLoading.value = false;
      return;
    }
    
    conversationId.value = convId;
    _log('INIT', 'Conversation ID obtained: $conversationId');
    
    // Step 5: Fetch messages
    _log('INIT', 'Step 3: Fetching messages...');
    final success = await _fetchMessagesInternal(initialFetch: true);
    
    if (!success) {
      _log('INIT WARNING', 'Failed to fetch messages, but continuing...');
      // Don't fail completely - we can still show the chat with empty messages
    }
    
    // Step 6: Mark as initialized
    initState.value = InitState.success;
    isLoading.value = false;
    _log('INIT', '========================================');
    _log('INIT SUCCESS', 'Initialization complete!');
    _log('STATE', 'Final state: initState=${initState.value}, isLoading=${isLoading.value}, messages=${messages.length}');
    _log('INIT', '========================================');
    
    // Step 7: Start polling for new messages
    _startPolling();
  }

  Future<bool> _fetchMessagesInternal({bool initialFetch = false}) async {
    if (_currentProviderId == null) {
      _log('FETCH', 'Skipped - no providerId');
      return false;
    }
    
    try {
      _log('API', '>>> Fetching messages for provider: $_currentProviderId');
      
      final response = await _chatRepo.getMessages(
        providerId: _currentProviderId!,
        conversationId: conversationId.value > 0 ? conversationId.value : null,
      );

      if (response == null) {
        _log('API ERROR', 'Response is NULL');
        if (initialFetch) {
          error.value = 'Failed to load messages. Please check your connection.';
        }
        return false;
      }

      _log('API SUCCESS', 'Response received');
      _log('DATA', '  Conversation ID: ${response.id}');
      _log('DATA', '  Customer: ${response.customer?.fullName}');
      _log('DATA', '  Provider: ${response.provider?.fullName}');
      _log('DATA', '  Messages count: ${response.messages?.length ?? 0}');

      // Update conversation data
      if (response.id != null && response.id! > 0) {
        conversationId.value = response.id!;
      }
      customerProfileUrl.value = response.customer?.profilePicture ?? '';
      providerProfileUrl.value = response.provider?.profilePicture ?? '';
      
      final newMessages = response.messages ?? [];
      
      if (initialFetch) {
        _seenMessageIds.clear();
        messages.clear();
        
        for (final msg in newMessages) {
          _seenMessageIds.add(msg.id);
          // Use createdAtFull for timestamps (parseable), not createdAt (human-readable)
          final timestamp = DateTime.tryParse(msg.createdAtFull)?.millisecondsSinceEpoch;
          if (timestamp != null && 
              (_lastMessageTimestamp == null || timestamp > _lastMessageTimestamp!)) {
            _lastMessageTimestamp = timestamp;
          }
        }
        
        messages.addAll(newMessages.map((m) => ChatMessageItem.fromChatMessage(m)));
        _log('FETCH', 'Loaded ${newMessages.length} messages');
        
        // Mark as read if needed
        final hasUnread = messages.any((m) => !m.mine && !m.isRead);
        if (hasUnread && conversationId.value > 0) {
          _markConversationAsRead();
        }
      } else {
        _addMessages(newMessages);
      }

      return true;
    } catch (e, stack) {
      _log('ERROR', 'Exception in _fetchMessagesInternal: $e');
      _log('ERROR', 'Stack: $stack');
      if (initialFetch) {
        error.value = 'Failed to load messages';
      }
      return false;
    }
  }

  void _startPolling() {
    if (!_isScreenVisible) {
      _log('POLLING', 'Not starting - screen not visible');
      return;
    }
    _stopPolling();
    _pollingTimer = Timer.periodic(_normalPollingInterval, (_) => _pollNewMessages());
    _log('POLLING', 'Started with interval: ${_normalPollingInterval.inSeconds}s');
  }

  void _stopPolling() {
    if (_pollingTimer?.isActive == true) {
      _log('POLLING', 'Stopping active timer');
    }
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _pollNewMessages() async {
    if (_currentProviderId == null) {
      _log('POLLING', 'Skipped - no providerId');
      return;
    }
    
    if (conversationId.value <= 0) {
      _log('POLLING', 'Skipped - no conversationId');
      return;
    }
    
    try {
      final response = await _chatRepo.getMessages(
        providerId: _currentProviderId!,
        conversationId: conversationId.value,
        afterTimestamp: _lastMessageTimestamp,
      );

      if (response == null) {
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      final newMessages = response.messages ?? [];
      
      if (newMessages.isEmpty) {
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      _consecutiveEmptyPolls = 0;
      _addMessages(newMessages);
      
      // Update conversation data if changed
      if (response.id != null && response.id! > 0 && conversationId.value <= 0) {
        conversationId.value = response.id!;
      }
      customerProfileUrl.value = response.customer?.profilePicture ?? customerProfileUrl.value;
      providerProfileUrl.value = response.provider?.profilePicture ?? providerProfileUrl.value;
    } catch (e) {
      _log('ERROR', 'Poll failed: $e');
    }
  }

  void _adjustPollingForIdle() {
    if (_consecutiveEmptyPolls >= 3 && _pollingTimer?.isActive == true) {
      _log('POLLING', 'Switching to idle mode (${_consecutiveEmptyPolls} empty polls)');
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(_idlePollingInterval, (_) => _pollNewMessages());
    }
  }

  void _addMessages(List<ChatMessage> newMessages) {
    final toAdd = <ChatMessageItem>[];
    
    for (final msg in newMessages) {
      if (!_seenMessageIds.contains(msg.id)) {
        _seenMessageIds.add(msg.id);
        toAdd.add(ChatMessageItem.fromChatMessage(msg));
        
        // Use createdAtFull for timestamps
        final timestamp = DateTime.tryParse(msg.createdAtFull)?.millisecondsSinceEpoch;
        if (timestamp != null && 
            (_lastMessageTimestamp == null || timestamp > _lastMessageTimestamp!)) {
          _lastMessageTimestamp = timestamp;
        }
      }
    }

    if (toAdd.isEmpty) return;

    toAdd.sort((a, b) {
      final aTime = DateTime.tryParse(a.createdAt)?.millisecondsSinceEpoch ?? 0;
      final bTime = DateTime.tryParse(b.createdAt)?.millisecondsSinceEpoch ?? 0;
      return aTime.compareTo(bTime);
    });

    messages.addAll(toAdd);
    _log('MESSAGES', 'Added ${toAdd.length} messages. Total: ${messages.length}');

    final hasUnread = toAdd.any((m) => !m.mine && !m.isRead);
    if (hasUnread && conversationId.value > 0) {
      _markConversationAsRead();
    }
  }

  Future<void> refreshMessages() async {
    _log('REFRESH', 'Manual refresh triggered');
    await _fetchMessagesInternal(initialFetch: false);
  }

  Future<bool> sendMessage(String content) async {
    _log('SEND', '>>> sendMessage: "$content"');
    
    if (initState.value != InitState.success) {
      _log('SEND', 'Blocked - not initialized (state: ${initState.value})');
      return false;
    }
    
    if (!isInitialized || _currentProviderId == null || content.trim().isEmpty) {
      _log('SEND', 'Blocked - missing data');
      return false;
    }

    if (isSending.value) {
      _log('SEND', 'Blocked - already sending');
      return false;
    }

    isSending.value = true;
    
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final optimisticMessage = ChatMessageItem(
      id: tempId,
      content: content.trim(),
      createdAt: DateTime.now().toIso8601String(),
      senderId: int.tryParse(_myId ?? '') ?? 0,
      receiverId: _currentProviderId!,
      mine: true,
      isRead: false,
      status: MessageStatus.sending,
      isOptimistic: true,
    );

    messages.add(optimisticMessage);
    _log('SEND', 'Added optimistic message. Total: ${messages.length}');

    try {
      final result = await _chatRepo.sendMessage(
        providerId: _currentProviderId!,
        content: content.trim(),
      );

      if (result != null && result.success == true) {
        final sentMessage = result.message;
        if (sentMessage != null) {
          final index = messages.indexWhere((m) => m.id == tempId);
          if (index != -1) {
            messages[index] = ChatMessageItem.fromChatMessage(sentMessage)
                .copyWith(isOptimistic: false);
          }
        }
        _log('SEND SUCCESS', 'Message sent');
        isSending.value = false;
        return true;
      } else {
        _log('SEND ERROR', 'Failed: ${result?.error}');
        _updateMessageStatus(tempId, MessageStatus.failed);
        isSending.value = false;
        return false;
      }
    } catch (e) {
      _log('ERROR', 'Send exception: $e');
      _updateMessageStatus(tempId, MessageStatus.failed);
      isSending.value = false;
      return false;
    }
  }

  void _updateMessageStatus(int tempId, MessageStatus status) {
    final index = messages.indexWhere((m) => m.id == tempId);
    if (index != -1) {
      messages[index] = messages[index].copyWith(status: status);
    }
  }

  Future<void> _markConversationAsRead() async {
    if (conversationId.value <= 0) return;
    
    try {
      await _chatRepo.markAsRead(conversationId.value);
      for (int i = 0; i < messages.length; i++) {
        if (!messages[i].mine) {
          messages[i] = messages[i].copyWith(isRead: true);
        }
      }
    } catch (e) {
      // Silent fail
    }
  }

  bool get isInitialized => initState.value == InitState.success;

  void clearCache() {
    messages.clear();
    _seenMessageIds.clear();
    _lastMessageTimestamp = null;
    conversationId.value = 0;
    customerProfileUrl.value = '';
    providerProfileUrl.value = '';
    error.value = '';
    initState.value = InitState.idle;
  }

  @override
  void onClose() {
    _log('LIFECYCLE', 'onClose');
    _stopPolling();
    clearCache();
    super.onClose();
  }
}
