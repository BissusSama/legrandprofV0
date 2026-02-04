import 'package:flutter/material.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  final String? highlightedParent;

  const MessagesScreen({Key? key, this.highlightedParent}) : super(key: key);

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final List<Conversation> families = [
    Conversation(
      id: '1',
      name: 'DJOU',
      role: 'Famille - Anaë, Junior',
      location: 'Biyem Assi Lac',
      hasNotification: true,
    ),
    Conversation(
      id: '2',
      name: 'MBIDA',
      role: 'Famille - Chloe',
      location: 'Obili Chapelle',
      hasNotification: false,
    ),
    Conversation(
      id: '3',
      name: 'NAMENI',
      role: 'Famille - Herman',
      location: 'Mendong',
      hasNotification: false,
    ),
  ];

  final List<Conversation> support = [
    Conversation(
      id: '4',
      name: 'Dominique FOTSING',
      role: 'Conseiller(e) pédagogique',
      location: '',
      hasNotification: false,
    ),
    Conversation(
      id: '5',
      name: 'Celine BELINGA',
      role: 'Chef référence',
      location: '',
      hasNotification: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFE8E5F5),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Section Familles
            const Text(
              'Familles',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: families.length,
              itemBuilder: (context, index) {
                final conv = families[index];
                return _buildConversationCard(conv);
              },
            ),
            
            const SizedBox(height: 32),
            
            // Section Support
            const Text(
              'Support',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: support.length,
              itemBuilder: (context, index) {
                final conv = support[index];
                return _buildConversationCard(conv);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationCard(Conversation conv) {
    final isHighlighted = widget.highlightedParent != null && 
        conv.name.contains(widget.highlightedParent!);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(conversation: conv),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isHighlighted ? const Color(0xFFE9D8FD) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: isHighlighted 
              ? Border.all(color: const Color(0xFF6B46C1), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                // Photo - Carrée 65x65px avec border radius 18
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.person, size: 24, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                
                // Informations
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom principal
                      Text(
                        conv.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        conv.role,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (conv.location.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          conv.location,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B46C1),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            
            // Notification badge en top right
            if (conv.hasNotification)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class Conversation {
  final String id;
  final String name;
  final String role;
  final String location;
  final bool hasNotification;

  Conversation({
    required this.id,
    required this.name,
    required this.role,
    required this.location,
    required this.hasNotification,
  });
}