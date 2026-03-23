import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/presentation/screens/chat/widgets/message.dart';
import 'package:canbridge_clean/src/presentation/controllers/chat_controller.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:get/get.dart';

class ChatScreen extends StatefulWidget {
  static const routeName = "/Chat-Screen";
  final ServiceProvider? provider;

  const ChatScreen({super.key, this.provider});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  late final ChatController _chatController;
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();

  String get _timestamp => DateTime.now().toIso8601String().substring(11, 19);

  void _log(String prefix, String message) {
    print('[$_timestamp] [CHAT SCREEN $prefix] $message');
  }

  @override
  void initState() {
    super.initState();
    _log('LIFECYCLE', '>>> initState()');
    WidgetsBinding.instance.addObserver(this);
    
    _log('LIFECYCLE', 'Provider info - id: ${widget.provider?.id}, name: ${widget.provider?.fullName}');
    
    _chatController = getIt<ChatController>();
    _log('LIFECYCLE', 'ChatController created');
    
    _scrollController.addListener(_onScroll);
    _log('LIFECYCLE', 'ScrollController attached');
    
    _log('LIFECYCLE', 'Calling _chatController.initialize(${widget.provider?.id ?? 0})');
    _chatController.initialize(widget.provider?.id ?? 0);
    
    _log('LIFECYCLE', 'Setting screen visible = true');
    _chatController.setScreenVisible(true);
    
    _log('LIFECYCLE', '<<< initState() complete');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _log('LIFECYCLE', 'AppLifecycleState changed to: $state');
    switch (state) {
      case AppLifecycleState.resumed:
        _log('LIFECYCLE', 'App resumed - setting screen visible = true');
        _chatController.setScreenVisible(true);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _log('LIFECYCLE', 'App paused/hidden - setting screen visible = false');
        _chatController.setScreenVisible(false);
        break;
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels < 50) {
      _chatController.setUserTyping(false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chatController.onClose();
    messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _log('UI', '>>> build() called');
    _log('UI', 'Controller state - isLoading: ${_chatController.isLoading.value}, messages: ${_chatController.messages.length}, isInitialized: ${_chatController.isInitialized}');
    
    final widget = Scaffold(
      appBar: _buildAppBar(),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildMessageList()),
            _buildInputArea(),
          ],
        ),
      ),
    );
    
    _log('UI', '<<< build() complete');
    return widget;
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 86,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(
                widget.provider?.profilePicture ??
                    "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.provider?.fullName ?? "",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: responsiveFontSize13,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.shield_outlined,
                  color: ColorConstants().primaryColor,
                )
              ],
            ),
          ),
        ],
      ),
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: SizedBox(
            width: 80,
            height: 38,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF2F2F2),
                foregroundColor: Colors.black,
                elevation: 0,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 15),
              ),
              child: const Text('Details'),
            ),
          ),
        ),
      ],
      backgroundColor: Colors.white,
      elevation: 3,
    );
  }

  Widget _buildMessageList() {
    _log('UI', '>>> _buildMessageList()');
    _log('UI', 'State check - isLoading: ${_chatController.isLoading.value}, error: "${_chatController.error.value}", messages: ${_chatController.messages.length}');
    
    return Obx(() {
      _log('UI', 'Inside Obx - isLoading: ${_chatController.isLoading.value}');
      
      if (_chatController.isLoading.value) {
        _log('UI', 'Showing loading indicator');
        return const Center(child: CircularProgressIndicator());
      }

      if (_chatController.error.value.isNotEmpty && _chatController.messages.isEmpty) {
        _log('UI', 'Showing error state');
        return _buildErrorState();
      }

      if (_chatController.messages.isEmpty) {
        _log('UI', 'Showing empty state');
        return _buildEmptyState();
      }

      final messages = _chatController.messages;
      _log('UI', 'Rendering ${messages.length} messages');
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });

      return ListView.builder(
        key: const PageStorageKey('chat_messages'),
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: messages.length,
        cacheExtent: 500,
        itemExtent: null,
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final message = messages[index];
          final isLastFromUser = index == messages.length - 1 ||
              (index + 1 < messages.length &&
                  messages[index + 1].mine != message.mine);

          return MessageWidget(
            condition: message.mine,
            message: message.content,
            client: _chatController.customerProfileUrl.value,
            seller: _chatController.providerProfileUrl.value,
            showAvatar: isLastFromUser,
            isRead: message.isRead,
          );
        },
      );
    });
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _chatController.error.value.isNotEmpty 
                ? _chatController.error.value 
                : 'Failed to load messages',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              _chatController.error.value = '';
              _chatController.initialize(widget.provider?.id ?? 0);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            "assets/images/empty_chat.png",
            width: 120,
            height: 120,
          ),
          const SizedBox(height: 20),
          const Text(
            "No messages yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              "Start a conversation with your service provider",
              style: TextStyle(
                fontSize: 14,
                color: Colors.black45,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Column(
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Column(
            children: [
              Text(
                "Typical response time: 2 hours",
                style: TextStyle(
                  fontSize: responsiveFontSize11,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.image_outlined),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: messageController,
                              focusNode: _messageFocusNode,
                              decoration: const InputDecoration(
                                hintText: "Write a message",
                                border: InputBorder.none,
                              ),
                              onTap: () {
                                _chatController.setUserTyping(true);
                              },
                              onChanged: (_) {
                                _chatController.setUserTyping(true);
                              },
                              onSubmitted: (_) => _handleSend(),
                            ),
                          ),
                          _buildSendButton(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSendButton() {
    return Obx(() {
      final isInit = _chatController.isInitialized;
      final isSending = _chatController.isSending.value;
      final isLoading = _chatController.isLoading.value;
      final canSend = isInit && !isSending && !isLoading;
      
      return GestureDetector(
        onTap: canSend ? _handleSend : null,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: canSend ? const Color(0xFFE0E0E0) : Colors.grey[300],
          ),
          child: isSending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(
                  Icons.arrow_upward, 
                  size: 18,
                  color: canSend ? Colors.black : Colors.grey,
                ),
        ),
      );
    });
  }

  Future<void> _handleSend() async {
    final content = messageController.text.trim();
    if (content.isEmpty) return;

    _messageFocusNode.unfocus();
    _chatController.setUserTyping(false);
    messageController.clear();

    final success = await _chatController.sendMessage(content);
    
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to send message. Tap to retry.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}
