import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Security and Confidentiality")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSecurityOption(
            context,
            Icons.lock_outline,
            'Change Password',
            'Update your account password',
            () => _showComingSoon(context),
          ),
          _buildSecurityOption(
            context,
            Icons.fingerprint,
            'Biometric Authentication',
            'Use fingerprint or face ID to login',
            () => _showComingSoon(context),
          ),
          _buildSecurityOption(
            context,
            Icons.key,
            'Two-Factor Authentication',
            'Add an extra layer of security',
            () => _showComingSoon(context),
          ),
          _buildSecurityOption(
            context,
            Icons.devices,
            'Active Sessions',
            'Manage devices logged into your account',
            () => _showComingSoon(context),
          ),
          _buildSecurityOption(
            context,
            Icons.privacy_tip_outlined,
            'Privacy Settings',
            'Control your data and visibility',
            () => _showComingSoon(context),
          ),
          const SizedBox(height: 20),
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Danger Zone',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                          fontSize: responsiveFontSize15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: Icon(Icons.delete_forever, color: Colors.red.shade700),
                    title: Text(
                      'Delete Account',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                    subtitle: const Text('Permanently delete your account and data'),
                    onTap: () => _showDeleteConfirmation(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityOption(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon!')),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This action cannot be undone. All your data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deletion not implemented')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
