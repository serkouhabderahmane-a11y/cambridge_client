import 'package:flutter/material.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("FAQ")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _buildFaqItem(
            context,
            'How do I create an account?',
            'Tap on the Sign Up button on the welcome screen and fill in your details to create an account.',
          ),
          _buildFaqItem(
            context,
            'How do I book a service?',
            'Browse through available services on the home screen, select the service you need, choose your preferred date and time, and confirm your booking.',
          ),
          _buildFaqItem(
            context,
            'Can I cancel my booking?',
            'Yes, go to Order History, select the booking you want to cancel, and tap on the cancel button. Please note that cancellation policies may apply.',
          ),
          _buildFaqItem(
            context,
            'How do I contact a service provider?',
            'You can use the in-app chat feature to communicate with service providers directly.',
          ),
          _buildFaqItem(
            context,
            'What payment methods are accepted?',
            'We accept major credit cards, debit cards, and digital wallets.',
          ),
          _buildFaqItem(
            context,
            'How do I update my profile?',
            'Go to Settings > Profile to update your personal information.',
          ),
          _buildFaqItem(
            context,
            'Is my data secure?',
            'Yes, we take data security seriously. All your personal information is encrypted and stored securely.',
          ),
          _buildFaqItem(
            context,
            'How do I reset my password?',
            'Go to Settings > Security > Change Password to reset your password.',
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(BuildContext context, String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
