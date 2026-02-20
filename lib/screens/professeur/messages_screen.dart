import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  final String? highlightedParent;

  const MessagesScreen({Key? key, this.highlightedParent}) : super(key: key);

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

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
      body: uid == null
          ? const Center(child: Text('Non connecté'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: StreamBuilder<QuerySnapshot>(
                // Charger les missions du prof pour trouver ses familles
                stream: FirebaseFirestore.instance
                    .collection('missions')
                    .where('professeurId', isEqualTo: uid)
                    .snapshots(),
                builder: (context, missSnap) {
                  // Récupérer la liste des familleIds uniques
                  final familleIds = <String>{};
                  if (missSnap.hasData) {
                    for (final doc in missSnap.data!.docs) {
                      final d = doc.data() as Map<String, dynamic>;
                      final fid = d['familleId'] as String?;
                      if (fid != null) familleIds.add(fid);
                    }
                  }

                  return StreamBuilder<QuerySnapshot>(
                    // Conversations existantes pour savoir lesquelles ont des messages non lus
                    stream: FirebaseFirestore.instance
                        .collection('conversations')
                        .where('participants', arrayContains: uid)
                        .snapshots(),
                    builder: (context, convSnap) {
                      // Map familleId → hasUnread
                      final unreadMap = <String, bool>{};
                      if (convSnap.hasData) {
                        for (final doc in convSnap.data!.docs) {
                          final d =
                              doc.data() as Map<String, dynamic>;
                          final unreadBy = d['unreadBy']
                              as Map<String, dynamic>?;
                          final unread =
                              unreadBy?[uid] == true;
                          // Retrouver l'autre participant
                          final participants = List<String>.from(
                              d['participants'] ?? []);
                          for (final p in participants) {
                            if (p != uid) {
                              unreadMap[p] = unread;
                            }
                          }
                        }
                      }

                      return ListView(
                        children: [
                          // ── Section Familles ─────────────────────
                          const Text(
                            'Familles',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (familleIds.isEmpty &&
                              missSnap.connectionState ==
                                  ConnectionState.waiting)
                            const Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFF6B46C1)))
                          else if (familleIds.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 16),
                              child: Text('Aucune famille pour le moment',
                                  style: TextStyle(
                                      color: Colors.grey)),
                            )
                          else
                            ...familleIds.map((familleId) =>
                                _FamilleCard(
                                  familleId: familleId,
                                  myUid: uid,
                                  hasUnread:
                                      unreadMap[familleId] ?? false,
                                  highlightedParent:
                                      widget.highlightedParent,
                                )),

                          const SizedBox(height: 32),

                          // ── Section Support ──────────────────────
                          const Text(
                            'Support',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Contacts support fixes
                          _buildSupportCard(
                            Conversation(
                              id: 'support_dominique',
                              name: 'Dominique FOTSING',
                              role: 'Conseiller(e) pédagogique',
                              location: '',
                              hasNotification:
                                  unreadMap['support_dominique'] ??
                                      false,
                            ),
                          ),
                          _buildSupportCard(
                            Conversation(
                              id: 'support_celine',
                              name: 'Celine BELINGA',
                              role: 'Chef référence',
                              location: '',
                              hasNotification:
                                  unreadMap['support_celine'] ??
                                      false,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
    );
  }

  Widget _buildSupportCard(Conversation conv) {
    return _buildConversationCard(conv);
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
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.person,
                      size: 24, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                            fontSize: 14, color: Colors.grey[600]),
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
            if (conv.hasNotification)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Widget qui charge les infos d'une famille depuis Firestore ────────────────

class _FamilleCard extends StatelessWidget {
  final String familleId;
  final String myUid;
  final bool hasUnread;
  final String? highlightedParent;

  const _FamilleCard({
    required this.familleId,
    required this.myUid,
    required this.hasUnread,
    this.highlightedParent,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('familles')
          .doc(familleId)
          .get(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(height: 80);
        }
        final d = snap.data!.data() as Map<String, dynamic>? ?? {};
        final nomFamille = d['nomFamille'] ?? '—';
        final prenom = d['prenomParent'] ?? '';
        final quartier = d['quartier'] ?? '';

        // Trouver les élèves de cette famille pour le sous-titre
        return FutureBuilder<QuerySnapshot>(
          future: FirebaseFirestore.instance
              .collection('eleves')
              .where('familleId', isEqualTo: familleId)
              .get(),
          builder: (context, elevesSnap) {
            final elevesPrenom = <String>[];
            if (elevesSnap.hasData) {
              for (final e in elevesSnap.data!.docs) {
                final ed = e.data() as Map<String, dynamic>;
                final p = ed['prenom'] as String?;
                if (p != null) elevesPrenom.add(p);
              }
            }
            final role = 'Famille - ${elevesPrenom.join(', ')}';
            final isHighlighted = highlightedParent != null &&
                nomFamille.contains(highlightedParent!);

            final conv = Conversation(
              id: familleId,
              name: nomFamille,
              role: role,
              location: quartier,
              hasNotification: hasUnread,
            );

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
                  color: isHighlighted
                      ? const Color(0xFFE9D8FD)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: isHighlighted
                      ? Border.all(
                          color: const Color(0xFF6B46C1), width: 2)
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
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Center(
                            child: Text(
                              nomFamille.isNotEmpty
                                  ? nomFamille[0]
                                  : '?',
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(nomFamille,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black)),
                              const SizedBox(height: 4),
                              Text(role,
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600])),
                              if (quartier.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(quartier,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF6B46C1),
                                        fontWeight: FontWeight.w500)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (hasUnread)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Modèle (identique à l'original) ──────────────────────────────────────────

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