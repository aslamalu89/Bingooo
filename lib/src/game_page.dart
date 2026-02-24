import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/src/services/firebase_service.dart';
import 'package:myapp/src/widgets/bingo_card.dart';

class GamePage extends StatefulWidget {
  final String roomId;

  const GamePage({super.key, required this.roomId});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _firebaseService = FirebaseService();
  late final String _playerId;

  @override
  void initState() {
    super.initState();
    // In a real app, this would be from an auth service.
    _playerId = 'player_${Random().nextInt(10000)}';
  }

  void _onNumberTapped(int number) {
    _firebaseService.markNumber(widget.roomId, _playerId, number).then((_) {
      _firebaseService.checkForBingo(widget.roomId, _playerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Game Room: ${widget.roomId}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _firebaseService.getGameStream(widget.roomId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('Game data not found.'));
          }

          final gameData = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          final players = gameData['players'] as Map<dynamic, dynamic>? ?? {};
          final playerData = players[_playerId] as Map<dynamic, dynamic>?;

          if (playerData == null) {
            // This can happen briefly when joining a room
            return const Center(child: Text('Joining game...'));
          }

          final playerCard = (playerData['card'] as List<dynamic>?)?.cast<int>() ?? [];
          final calledNumbers = (gameData['numbersCalled'] as List<dynamic>?)?.cast<int>() ?? [];
          final callerId = gameData['caller'] as String? ?? '';
          final winner = gameData['winner'] as String?;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (winner != null)
                    _buildWinnerCard(context, winner, _playerId)
                  else
                    _buildGameUI(context, playerCard, calledNumbers, callerId),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameUI(BuildContext context, List<int> playerCard, List<int> calledNumbers, String callerId) {
    return Column(
      children: [
        Text(
          'Numbers Called:',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8.0,
          runSpacing: 8.0,
          children: calledNumbers.where((n) => n != 0).map((n) => Chip(label: Text(n.toString()))).toList(),
        ),
        const SizedBox(height: 30),
        BingoCard(
          numbers: playerCard,
          calledNumbers: calledNumbers,
          onNumberTapped: _onNumberTapped,
        ),
        const SizedBox(height: 30),
        if (callerId == _playerId)
          ElevatedButton(
            onPressed: () => _firebaseService.callNumber(widget.roomId),
            child: const Text('Call Next Number'),
          ),
      ],
    );
  }

  Widget _buildWinnerCard(BuildContext context, String winnerId, String currentPlayerId) {
    final isWinner = winnerId == currentPlayerId;
    return Card(
      color: isWinner ? Colors.green.shade100 : Colors.red.shade100,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              isWinner ? 'Congratulations!' : 'Game Over!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Text(
              isWinner ? 'You got BINGO!' : 'Player $winnerId won the game.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Play Again'),
            )
          ],
        ),
      ),
    );
  }
}
