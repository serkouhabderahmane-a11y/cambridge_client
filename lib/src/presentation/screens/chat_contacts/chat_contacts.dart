import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/data/models/chat_model.dart';
import 'package:canbridge_clean/src/presentation/screens/chat/chat.dart';
import 'package:canbridge_clean/src/presentation/controllers/chat_contacts_controller.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:get/get.dart';

class ChatContactsScreen extends StatefulWidget {
  const ChatContactsScreen({super.key});

  static const routeName = "/Chat-Contact-Screen";

  @override
  State<ChatContactsScreen> createState() => _ChatContactsScreenState();
}

class _ChatContactsScreenState extends State<ChatContactsScreen>
    with WidgetsBindingObserver {
  late final ChatContactsController _controller;

  final List<String> _labels = [
    "All",
    "Airport pick-up",
    "Ride service",
    "Co-locate"
  ];

  late List<bool> _isSelected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _controller = getIt<ChatContactsController>();
    _isSelected = List.generate(_labels.length, (index) => index == 0);
    
    _controller.setScreenVisible(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _controller.setScreenVisible(true);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _controller.setScreenVisible(false);
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildFilterChips(),
              const SizedBox(height: 20),
              Expanded(child: _buildContactList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Inbox',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xFFF2F2F2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.search, size: 22),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: List.generate(
          _labels.length,
          (index) => _buildFilterChip(_labels[index], _isSelected[index], index),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _isSelected[index] = !_isSelected[index];
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : const Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactList() {
    return Obx(() {
      if (_controller.isLoading.value && _controller.contacts.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (_controller.contacts.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        onRefresh: () async {
          _controller.refreshContacts();
        },
        child: ListView.separated(
          itemCount: _controller.contacts.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final contact = _controller.contacts[index];
            return _buildChatItem(contact);
          },
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.inbox,
            size: 80,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Empty Inbox',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You have no messages at the moment.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChatItem(ChatContact contact) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              provider: _convertToServiceProvider(contact),
            ),
          ),
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(
              contact.providerProfileImage.isNotEmpty
                  ? contact.providerProfileImage
                  : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.providerName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  contact.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight:
                        contact.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                _formatTime(contact.lastMessageTime),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 6),
              _buildReadIndicator(contact),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReadIndicator(ChatContact contact) {
    if (contact.isRead) {
      return const Icon(Icons.check, size: 16, color: Colors.grey);
    } else {
      return Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
      );
    }
  }

  String _formatTime(String time) {
    if (time.isEmpty) return '';
    
    try {
      final dateTime = DateTime.parse(time);
      final now = DateTime.now();
      final diff = now.difference(dateTime);

      if (diff.inDays > 0) {
        return '${diff.inDays}d';
      } else if (diff.inHours > 0) {
        return '${diff.inHours}h';
      } else if (diff.inMinutes > 0) {
        return '${diff.inMinutes}m';
      } else {
        return 'now';
      }
    } catch (e) {
      return time;
    }
  }

  ServiceProvider _convertToServiceProvider(ChatContact contact) {
    return ServiceProvider(
      id: contact.providerId,
      profilePicture: contact.providerProfileImage,
      fullName: contact.providerName,
      feedbackAvgRating: null,
      feedbacks: [],
      languages: [],
    );
  }
}
