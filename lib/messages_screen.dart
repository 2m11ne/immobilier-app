import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_screen.dart';
import 'constants.dart';
import 'widgets.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                PageHeader(title: 'Messages', showBack: false),
                Expanded(child: EmptyState(icon: Icons.lock_outline, title: 'Login required', subtitle: 'Please create an account to view your messages.')),
              ],
            ),
          ),
        ),
      );
    }

    final String myId = user.id;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: kTeal,
          onRefresh: () async {
            await Future.delayed(const Duration(seconds: 1));
            setState(() {});
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              children: [
                const PageHeader(title: 'Messages', showBack: false),
                const SizedBox(height: 20),
                Expanded(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: Supabase.instance.client.from('chats').stream(primaryKey: ['id']).order('last_time', ascending: false),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return EmptyState(icon: Icons.error_outline, title: 'Something went wrong', subtitle: '${snapshot.error}');
                      if (!snapshot.hasData) return const LoadingView();

                      final allChats = snapshot.data ?? [];
                      final myChats = allChats.where((d) {
                        final participants = List<String>.from(d['participants'] ?? []);
                        return participants.contains(myId) && (d['last_message'] ?? '').toString().isNotEmpty;
                      }).toList();

                      if (myChats.isEmpty) {
                        return const EmptyState(icon: Icons.chat_bubble_outline, title: 'No conversations yet', subtitle: 'Open a property and tap "Rent Now" to contact the owner.');
                      }

                      return ListView.separated(
                        itemCount: myChats.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final data = myChats[i];
                          final participants = List<String>.from(data['participants'] ?? []);
                          final otherId = participants.firstWhere((p) => p != myId, orElse: () => myId);
                          final names = Map<String, dynamic>.from(data['names'] ?? {});
                          final otherName = (names[otherId] ?? 'User').toString();
                          final lastTimeStr = data['last_time'] as String?;
                          final lastTime = lastTimeStr != null ? DateTime.parse(lastTimeStr) : DateTime.now();

                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: data['id'], otherName: otherName))),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: kGlassWhite,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: kGlassBorder),
                                  ),
                                  child: Row(children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: kTealLight,
                                      child: Text(otherName.isEmpty ? '?' : otherName[0].toUpperCase(), style: const TextStyle(color: kTeal, fontWeight: FontWeight.w700, fontSize: 20)),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(otherName, style: const TextStyle(fontWeight: FontWeight.w700, color: kNavy, fontSize: 16)),
                                          const SizedBox(height: 4),
                                          Text((data['last_message'] ?? '') as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kGrey, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                    Text(formatTime(lastTime), style: const TextStyle(color: kGrey, fontSize: 12)),
                                  ]),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}