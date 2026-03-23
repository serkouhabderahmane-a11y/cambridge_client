import 'dart:async';
import 'package:get/get.dart';
import 'package:canbridge_clean/src/domain/chat_repo/chat_repo.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';

class ChatContactsController extends GetxController {
  final ChatRepo _chatRepo;

  ChatContactsController({required ChatRepo chatRepo}) : _chatRepo = chatRepo;

  final RxList<ChatContact> contacts = <ChatContact>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  Timer? _pollingTimer;
  int _consecutiveEmptyPolls = 0;

  static const Duration _normalPollingInterval = Duration(seconds: 5);
  static const Duration _idlePollingInterval = Duration(seconds: 15);

  void setScreenVisible(bool visible) {
    if (visible) {
      fetchContacts();
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  void _startPolling() {
    _stopPolling();
    _pollingTimer = Timer.periodic(_normalPollingInterval, (_) => _pollContacts());
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> _pollContacts() async {
    try {
      final newContacts = await _chatRepo.getChatContacts();

      if (newContacts == null) {
        _consecutiveEmptyPolls++;
        _adjustPollingForIdle();
        return;
      }

      _consecutiveEmptyPolls = 0;
      
      if (_hasContactsChanged(newContacts)) {
        contacts.value = newContacts;
      }
    } catch (e) {
      _consecutiveEmptyPolls++;
      _adjustPollingForIdle();
    }
  }

  bool _hasContactsChanged(List<ChatContact> newContacts) {
    if (contacts.length != newContacts.length) return true;
    
    for (int i = 0; i < contacts.length; i++) {
      final existing = contacts[i];
      final incoming = newContacts[i];
      
      if (existing.chatId != incoming.chatId ||
          existing.lastMessage != incoming.lastMessage ||
          existing.isRead != incoming.isRead) {
        return true;
      }
    }
    
    return false;
  }

  void _adjustPollingForIdle() {
    if (_consecutiveEmptyPolls >= 5 && _pollingTimer?.isActive == true) {
      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(_idlePollingInterval, (_) => _pollContacts());
    }
  }

  Future<void> fetchContacts() async {
    if (isLoading.value) return;

    isLoading.value = true;
    error.value = '';

    try {
      final result = await _chatRepo.getChatContacts();

      if (result != null) {
        contacts.value = result;
      } else {
        error.value = 'Failed to load chats';
      }
    } catch (e) {
      error.value = 'Failed to load chats';
    } finally {
      isLoading.value = false;
    }
  }

  void refreshContacts() {
    _consecutiveEmptyPolls = 0;
    if (_pollingTimer?.isActive != true) {
      _startPolling();
    }
    fetchContacts();
  }

  int get unreadCount => contacts.where((c) => !c.isRead).length;

  @override
  void onClose() {
    _stopPolling();
    super.onClose();
  }
}
