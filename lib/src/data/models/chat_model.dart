class ChatMessage {
  final int id;
  final String content;
  final String createdAt;        // Human-readable (e.g., "1 month ago")
  final String createdAtFull;    // ISO timestamp for sorting (e.g., "2026-02-15T17:16:34.000000Z")
  final int senderId;
  final int receiverId;
  final bool mine;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.createdAtFull,
    required this.senderId,
    required this.receiverId,
    required this.mine,
    required this.isRead,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, String myId) {
    // Use created_at_full for timestamps (parseable), fall back to created_at for display
    final createdAtFull = json['created_at_full'] ?? json['created_at'] ?? '';
    
    return ChatMessage(
      id: json['id'] ?? 0,
      content: json['content'] ?? '',
      createdAt: json['created_at'] ?? '',  // For display
      createdAtFull: createdAtFull,         // For sorting
      senderId: json['sender']?['id'] ?? 0,
      receiverId: json['receiver']?['id'] ?? 0,
      mine: myId == json['sender']?['id']?.toString(),
      isRead: json['is_read'] == 1,
    );
  }
}

class ChatParticipant {
  final int id;
  final String? fullName;
  final String? profilePicture;

  ChatParticipant({
    required this.id,
    this.fullName,
    this.profilePicture,
  });

  factory ChatParticipant.fromJson(Map<String, dynamic> json) {
    return ChatParticipant(
      id: json['id'] ?? 0,
      fullName: json['full_name'],
      profilePicture: json['profile_picture'],
    );
  }
}

class ChatConversationResponse {
  final int? id;
  final ChatParticipant? customer;
  final ChatParticipant? provider;
  final List<ChatMessage>? messages;

  ChatConversationResponse({
    this.id,
    this.customer,
    this.provider,
    this.messages,
  });

  factory ChatConversationResponse.fromJson(Map<String, dynamic> json, String myId) {
    // Handle nested data structure: API returns {data: {...}} or direct {...}
    final Map<String, dynamic>? data;
    
    if (json.containsKey('data') && json['data'] is Map) {
      data = json['data'] as Map<String, dynamic>;
    } else if (json.containsKey('id')) {
      data = json;
    } else {
      data = null;
    }
    
    if (data == null) {
      return ChatConversationResponse();
    }
    
    final List<dynamic>? msgData = data['messages'] as List?;
    
    return ChatConversationResponse(
      id: data['id'],
      customer: data['customer'] != null 
          ? ChatParticipant.fromJson(data['customer']) 
          : null,
      provider: data['provider'] != null 
          ? ChatParticipant.fromJson(data['provider']) 
          : null,
      messages: msgData?.map((m) => ChatMessage.fromJson(m, myId)).toList(),
    );
  }
}

class SendMessageResponse {
  final bool success;
  final ChatMessage? message;
  final String? error;

  SendMessageResponse({
    required this.success,
    this.message,
    this.error,
  });

  factory SendMessageResponse.fromJson(Map<String, dynamic> json, String myId) {
    // Handle nested data structure like {data: {...}} or direct {...}
    Map<String, dynamic>? data;
    
    if (json.containsKey('data') && json['data'] is Map) {
      data = json['data'] as Map<String, dynamic>;
    } else if (json.containsKey('id')) {
      data = json;
    } else {
      data = null;
    }
    
    // Check for success - various API response formats
    bool isSuccess = false;
    if (json['success'] == true) isSuccess = true;
    if (data != null && data['id'] != null) isSuccess = true;
    if (json['id'] != null) isSuccess = true;
    
    // Try to extract message if we have message data
    ChatMessage? msg;
    if (data != null && data['id'] != null && data['content'] != null) {
      msg = ChatMessage.fromJson(data, myId);
    } else if (json['id'] != null && json['content'] != null) {
      msg = ChatMessage.fromJson(json, myId);
    }
    
    return SendMessageResponse(
      success: isSuccess,
      message: msg,
      error: json['error'] ?? json['message'],
    );
  }
}

class ChatContact {
  final int chatId;
  final int providerId;
  final String customerName;
  final String customerProfileImage;
  final String providerName;
  final String providerProfileImage;
  final String lastMessage;
  final String lastMessageTime;
  final bool isRead;
  final int senderId;

  ChatContact({
    required this.chatId,
    required this.providerId,
    required this.customerName,
    required this.customerProfileImage,
    required this.providerName,
    required this.providerProfileImage,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.isRead,
    required this.senderId,
  });

  factory ChatContact.fromJson(Map<String, dynamic> json, int myCustomerId) {
    final List messages = json['messages'] ?? [];
    final lastMessage = messages.isNotEmpty ? messages.last : null;
    
    final senderId = lastMessage?['sender']?['id'] ?? 0;
    final isReadValue = lastMessage?['is_read'] ?? 0;
    
    final bool isRead = senderId == myCustomerId || isReadValue == 1;

    return ChatContact(
      chatId: json['id'] ?? 0,
      providerId: json['provider']?['id'] ?? 0,
      customerName: json['customer']?['full_name'] ?? '',
      customerProfileImage: json['customer']?['profile_picture'] ?? '',
      providerName: json['provider']?['full_name'] ?? '',
      providerProfileImage: json['provider']?['profile_picture'] ?? '',
      lastMessage: lastMessage?['content'] ?? '',
      lastMessageTime: lastMessage?['created_at'] ?? '',
      isRead: isRead,
      senderId: senderId,
    );
  }
}
