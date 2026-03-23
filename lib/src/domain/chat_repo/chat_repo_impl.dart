import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';

class ChatRepoImpl implements ChatRepo {
  static const String _baseUrl = 'https://canbridge.devarch-digital.com/api';

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message) {
    print('[$_timestamp] [CHAT REPO $prefix] $message');
  }

  @override
  Future<String?> getMyId() async {
    _log('AUTH', '>>> getMyId()');
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Try multiple possible keys
      final userId = prefs.get('user_idCustumer') ?? 
                     prefs.get('customer_id') ??
                     prefs.getInt('customer_id');
      
      _log('AUTH', 'user_idCustumer raw: ${prefs.get('user_idCustumer')}');
      _log('AUTH', 'customer_id raw: ${prefs.get('customer_id')}');
      _log('AUTH', 'Final userId: $userId (type: ${userId?.runtimeType})');
      
      if (userId == null) {
        _log('AUTH', '<<< getMyId() returning null');
        return null;
      }
      
      final result = userId.toString();
      _log('AUTH', '<<< getMyId() returning: $result');
      return result;
    } catch (e) {
      _log('ERROR', 'Exception in getMyId(): $e');
      return null;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('tokenClient');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<int?> getOrCreateConversation({
    required int providerId,
  }) async {
    _log('CONVERSATION', '>>> getOrCreateConversation(providerId: $providerId)');
    
    try {
      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation/user/$providerId';
      
      _log('CONVERSATION', 'Request URL: $url');
      
      // First, try to GET existing conversation
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      
      _log('CONVERSATION', 'Response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          _log('CONVERSATION', 'Response JSON keys: ${json.keys.toList()}');
          
          // Extract conversation ID from response
          int? conversationId;
          
          if (json.containsKey('data') && json['data'] is Map) {
            final data = json['data'] as Map<String, dynamic>;
            conversationId = data['id'];
            _log('CONVERSATION', 'Found conversation ID in data.id: $conversationId');
          }
          
          // Try other possible locations
          conversationId ??= json['id'];
          _log('CONVERSATION', 'Found conversation ID in root: $conversationId');
          
          if (conversationId != null) {
            _log('CONVERSATION SUCCESS', '<<< getOrCreateConversation returning: $conversationId');
            return conversationId;
          }
        } catch (e) {
          _log('PARSE ERROR', 'Failed to parse conversation response: $e');
        }
      }
      
      // If no conversation exists, try to create one
      _log('CONVERSATION', 'No existing conversation, attempting to create...');
      
      final createResponse = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode({}),
      );
      
      _log('CONVERSATION', 'Create response status: ${createResponse.statusCode}');

      if (createResponse.statusCode == 200 || createResponse.statusCode == 201) {
        try {
          final json = jsonDecode(createResponse.body) as Map<String, dynamic>;
          _log('CONVERSATION', 'Create response JSON: $json');
          
          int? conversationId;
          
          if (json.containsKey('data') && json['data'] is Map) {
            conversationId = json['data']['id'];
          }
          conversationId ??= json['id'];
          conversationId ??= json['conversation_id'];
          
          _log('CONVERSATION SUCCESS', '<<< Created conversation with ID: $conversationId');
          return conversationId;
        } catch (e) {
          _log('PARSE ERROR', 'Failed to parse create response: $e');
        }
      }
      
      _log('CONVERSATION ERROR', 'Failed to get or create conversation');
      return null;
    } catch (e) {
      _log('NETWORK ERROR', 'Exception: $e');
      return null;
    }
  }

  @override
  Future<ChatConversationResponse?> getMessages({
    required int providerId,
    int? conversationId,
    int? afterTimestamp,
  }) async {
    _log('API', '>>> getMessages(providerId: $providerId, conversationId: $conversationId, afterTimestamp: $afterTimestamp)');
    
    try {
      final myId = await getMyId();
      _log('API', 'myId: $myId');
      
      if (myId == null) {
        _log('API ERROR', 'myId is null, cannot proceed');
        return null;
      }

      String url = '$_baseUrl/customer/conversation/user/$providerId';
      if (afterTimestamp != null) {
        url += '?after=$afterTimestamp';
      }
      
      _log('API', 'Request URL: $url');
      
      final headers = await _getHeaders();
      _log('API', 'Has auth token: ${headers.containsKey('Authorization')}');

      final stopwatch = Stopwatch()..start();
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );
      stopwatch.stop();
      
      _log('API', 'Response received in ${stopwatch.elapsedMilliseconds}ms');
      _log('API', 'Status code: ${response.statusCode}');
      _log('API', 'Response body preview: ${response.body.length > 200 ? response.body.substring(0, 200) + "..." : response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          _log('API', 'JSON parsed successfully');
          _log('API', 'Response keys: ${json.keys.toList()}');
          
          // Debug the full response structure
          if (json.containsKey('data')) {
            final data = json['data'];
            _log('API', 'data type: ${data.runtimeType}');
            if (data is Map) {
              _log('API', 'data keys: ${data.keys.toList()}');
              _log('API', 'data content: $data');
            } else if (data is List) {
              _log('API', 'data is a list with ${data.length} items');
            }
          }
          
          final result = ChatConversationResponse.fromJson(json, myId);
          _log('API SUCCESS', '<<< getMessages() returning ChatConversationResponse');
          _log('API SUCCESS', '  conversationId: ${result.id}');
          _log('API SUCCESS', '  messages count: ${result.messages?.length ?? 0}');
          return result;
        } catch (e, stack) {
          _log('PARSE ERROR', 'Failed to parse JSON: $e');
          _log('PARSE ERROR', 'Stack: $stack');
          return null;
        }
      } else {
        _log('API ERROR', 'Status code ${response.statusCode} not 200/201');
        try {
          final errorBody = jsonDecode(response.body);
          _log('API ERROR', 'Error body: $errorBody');
        } catch (_) {}
        return null;
      }
    } catch (e) {
      _log('NETWORK ERROR', 'Exception: $e');
      return null;
    }
  }

  @override
  Future<SendMessageResponse?> sendMessage({
    required int providerId,
    required String content,
  }) async {
    _log('API', '>>> sendMessage(providerId: $providerId, content: "$content")');
    
    try {
      final myId = await getMyId();
      if (myId == null) {
        _log('API ERROR', 'myId is null');
        return SendMessageResponse(success: false, error: 'Not authenticated');
      }

      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation/send-message/$providerId';
      
      _log('API', 'Request URL: $url');

      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode({'content': content}),
      );
      stopwatch.stop();
      
      _log('API', 'Response received in ${stopwatch.elapsedMilliseconds}ms');
      _log('API', 'Status code: ${response.statusCode}');
      _log('API', 'Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final json = jsonDecode(response.body);
          _log('API', 'Decoded type: ${json.runtimeType}');
          _log('API', 'JSON keys: ${json is Map ? json.keys.toList() : "not a map"}');
          
          // Treat ANY successful status code as success if we got here
          _log('API', 'Treating as success (status 200/201)');
          _log('API SUCCESS', '<<< Returning success=true');
          
          return SendMessageResponse(success: true, message: null, error: null);
        } catch (e) {
          _log('PARSE ERROR', 'Failed to parse response: $e');
          // Even if parsing fails, if status is 200, message was sent
          return SendMessageResponse(success: true, error: null);
        }
      } else {
        _log('API ERROR', 'Status code: ${response.statusCode}');
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          _log('API ERROR', 'Error: ${json['error'] ?? json['message']}');
          return SendMessageResponse(
            success: false,
            error: json['error'] ?? json['message'] ?? 'Unknown error',
          );
        } catch (_) {
          return SendMessageResponse(success: false, error: 'Unknown error');
        }
      }
    } catch (e) {
      _log('NETWORK ERROR', 'Exception: $e');
      return SendMessageResponse(success: false, error: 'Network error');
    }
  }

  @override
  Future<bool> markAsRead(int conversationId) async {
    _log('API', '>>> markAsRead(conversationId: $conversationId)');
    
    try {
      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation/$conversationId/mark-as-read';

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
      );

      _log('API', 'Status code: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        _log('API SUCCESS', '<<< markAsRead() returning true');
        return true;
      } else {
        _log('API ERROR', '<<< markAsRead() returning false');
        return false;
      }
    } catch (e) {
      _log('NETWORK ERROR', 'Exception: $e');
      return false;
    }
  }

  @override
  Future<List<ChatContact>?> getChatContacts() async {
    _log('API', '>>> getChatContacts()');
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final customerId = int.tryParse(prefs.getString('customer_id') ?? '0') ?? 0;
      _log('API', 'customerId: $customerId');

      final headers = await _getHeaders();
      final url = '$_baseUrl/customer/conversation';

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      _log('API', 'Status code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as List?;
        
        if (data == null) {
          _log('API SUCCESS', 'data is null, returning empty list');
          return [];
        }
        
        _log('API SUCCESS', 'Returning ${data.length} contacts');
        return data
            .map((c) => ChatContact.fromJson(c as Map<String, dynamic>, customerId))
            .toList();
      } else {
        _log('API ERROR', 'Status code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _log('NETWORK ERROR', 'Exception: $e');
      return null;
    }
  }
}
