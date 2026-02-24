import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/src/services/firebase_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _roomIdController = TextEditingController();
  final _firebaseService = FirebaseService();
  late final String _playerId;

  @override
  void initState() {
    super.initState();
    // In a real app, this would be the authenticated user's ID.
    _playerId = 'player_${Random().nextInt(10000)}';
  }


  @override
  void dispose() {
    _roomIdController.dispose();
    super.dispose();
  }

  Future<void> _createGame() async {
    final roomId = await _firebaseService.createGame(_playerId);
    context.go('/game/$roomId');
  }

  Future<void> _joinGame() async {
    if (_roomIdController.text.isNotEmpty) {
      final roomId = _roomIdController.text;
      if (await _firebaseService.roomExists(roomId)) {
        await _firebaseService.joinGame(roomId, _playerId);
        context.go('/game/$roomId');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Room not found. Please check the ID and try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a Room ID.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyles = theme.textTheme;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Real-Time Bingo',
                  textAlign: TextAlign.center,
                  style: textStyles.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 60),
                ElevatedButton(
                  onPressed: _createGame,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    textStyle: textStyles.titleLarge,
                  ),
                  child: const Text('Create Game'),
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text('OR', style: textStyles.titleMedium),
                    ),
                    Expanded(
                      child: Divider(color: theme.colorScheme.onSurface.withOpacity(0.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _roomIdController,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'Enter Room ID',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _joinGame,
                   style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                     textStyle: textStyles.titleLarge,
                  ),
                  child: const Text('Join Game'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
