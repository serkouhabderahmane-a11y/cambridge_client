import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Support")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.email, color: Colors.blue),
              title: const Text('Email Support'),
              subtitle: const Text('support@canbridge.com'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _launchEmail(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.phone, color: Colors.green),
              title: const Text('Phone Support'),
              subtitle: const Text('+1 (555) 123-4567'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _launchPhone(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.chat, color: Colors.orange),
              title: const Text('Live Chat'),
              subtitle: const Text('Chat with our support team'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showComingSoon(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.access_time, color: Colors.purple),
              title: const Text('Working Hours'),
              subtitle: const Text('Mon - Fri: 9AM - 6PM'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showComingSoon(context),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            title: const Text('How do I reset my password?'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Go to Settings > Security > Change Password to reset your password.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('How do I contact support?'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'You can email us at support@canbridge.com or call +1 (555) 123-4567.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon!')),
    );
  }

  Future<void> _launchEmail(BuildContext context) async {
    final Uri uri = Uri(scheme: 'mailto', path: 'support@canbridge.com');
    try {
      await launchUrl(uri);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch email')),
        );
      }
    }
  }

  Future<void> _launchPhone(BuildContext context) async {
    final Uri uri = Uri(scheme: 'tel', path: '+15551234567');
    try {
      await launchUrl(uri);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch phone')),
        );
      }
    }
  }
}
