import 'package:canbridge_clean/src/data/storage/storage_keys.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selectedLanguage = 'English';
  final Map<String, Locale> _languages = {
    'English': const Locale('en', 'US'),
    'French': const Locale('fr', 'FR'),
    'Arabic': const Locale('ar', 'SA'),
  };

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(StorageKeys.language) ?? 'English';
    setState(() {
      _selectedLanguage = savedLanguage;
    });
  }

  Future<void> _changeLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.language, language);
    
    final locale = _languages[language];
    if (locale != null) {
      Get.updateLocale(locale);
    }
    
    setState(() {
      _selectedLanguage = language;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$language selected'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Language")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLanguageOption(context, 'English'),
          _buildLanguageOption(context, 'French'),
          _buildLanguageOption(context, 'Arabic'),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, String language) {
    final isSelected = _selectedLanguage == language;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected ? Colors.blue.shade50 : null,
      child: ListTile(
        title: Text(
          language,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(_getSubtitle(language)),
        trailing: isSelected 
            ? const Icon(Icons.check, color: Colors.blue)
            : null,
        onTap: () => _changeLanguage(language),
      ),
    );
  }

  String _getSubtitle(String language) {
    switch (language) {
      case 'English':
        return 'English (US)';
      case 'French':
        return 'Français';
      case 'Arabic':
        return 'العربية';
      default:
        return '';
    }
  }
}
