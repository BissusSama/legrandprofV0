// 📍 Emplacement : lib/widgets/admin_init_button.dart
// Widget temporaire pour initialiser le compte admin

import 'package:flutter/material.dart';
import '../config/init_admin.dart';

class AdminInitButton extends StatefulWidget {
  const AdminInitButton({Key? key}) : super(key: key);

  @override
  State<AdminInitButton> createState() => _AdminInitButtonState();
}

class _AdminInitButtonState extends State<AdminInitButton> {
  bool _isLoading = false;
  String _message = '';

  Future<void> _initAdmin() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      await quickInitAdmin();
      
      setState(() {
        _message = '✅ Compte admin initialisé avec succès !';
        _isLoading = false;
      });

      // Afficher un snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Compte admin créé avec succès !'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _message = '❌ Erreur: $e';
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(),
        const SizedBox(height: 16),
        
        const Text(
          '🔧 Mode développement',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        
        const SizedBox(height: 8),
        
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _initAdmin,
          icon: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Icon(Icons.admin_panel_settings, size: 18),
          label: Text(
            _isLoading ? 'Initialisation...' : 'Initialiser compte admin',
            style: const TextStyle(fontSize: 12),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
        
        if (_message.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            _message,
            style: TextStyle(
              fontSize: 11,
              color: _message.startsWith('✅') ? Colors.green : Colors.red,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        
        const SizedBox(height: 8),
        
        const Text(
          'Cliquez après vous être connecté',
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}