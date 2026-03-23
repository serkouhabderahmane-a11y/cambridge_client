import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ConnectScreen extends StatelessWidget {
  const ConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Let's Connect")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Follow us on social media',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Stay updated with our latest news and features',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          _buildSocialCard(
            context,
            'Facebook',
            'Follow us on Facebook',
            Icons.facebook,
            Colors.blue,
            'https://facebook.com/canbridge',
          ),
          _buildSocialCard(
            context,
            'Twitter',
            'Follow us on Twitter',
            Icons.flutter_dash,
            Colors.lightBlue,
            'https://twitter.com/canbridge',
          ),
          _buildSocialCard(
            context,
            'Instagram',
            'Follow us on Instagram',
            Icons.camera_alt,
            Colors.pink,
            'https://instagram.com/canbridge',
          ),
          _buildSocialCard(
            context,
            'LinkedIn',
            'Connect with us on LinkedIn',
            Icons.work,
            Colors.indigo,
            'https://linkedin.com/company/canbridge',
          ),
          _buildSocialCard(
            context,
            'YouTube',
            'Subscribe to our channel',
            Icons.play_circle_fill,
            Colors.red,
            'https://youtube.com/canbridge',
          ),
          const SizedBox(height: 32),
          const Text(
            'Community',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Join our community forums',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.forum, color: Colors.green),
              title: const Text('Community Forums'),
              subtitle: const Text('Connect with other users'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showComingSoon(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event, color: Colors.orange),
              title: const Text('Events'),
              subtitle: const Text('Join our upcoming events'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showComingSoon(context),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Newsletter',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Subscribe to our newsletter for updates',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _showComingSoon(context),
            icon: const Icon(Icons.email),
            label: const Text('Subscribe'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String url,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _launchUrl(context, url),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon!')),
    );
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link')),
        );
      }
    }
  }
}
