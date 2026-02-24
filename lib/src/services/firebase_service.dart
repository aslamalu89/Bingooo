import 'dart:async';
import 'dart:math';

import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Future<String> createGame(String playerId) async {
    final roomId = _generateRoomId();
    final gameRef = _db.child('games/$roomId');
    final playerCard = _generateBingoCard();

    await gameRef.set({
      'createdAt': ServerValue.timestamp,
      'caller': playerId,
      'numbersCalled': [0], // Initial value
      'winner': null,
      'players': {
        playerId: {
          'name': 'Player 1',
          'card': playerCard,
          'markedNumbers': [0], // Initial value
        }
      },
    });
    return roomId;
  }

  Future<void> joinGame(String roomId, String playerId) async {
    final playerRef = _db.child('games/$roomId/players/$playerId');
    final playerCard = _generateBingoCard();

    await playerRef.set({
      'name': 'Player ${Random().nextInt(100) + 2}',
      'card': playerCard,
      'markedNumbers': [0], // Initial value
    });
  }

  Future<void> markNumber(String roomId, String playerId, int number) async {
    final markedNumbersRef = _db.child('games/$roomId/players/$playerId/markedNumbers');
    final snapshot = await markedNumbersRef.once();
    
    List<dynamic> markedNumbers = (snapshot.snapshot.value as List<dynamic>?) ?? [];
    if (!markedNumbers.contains(number)) {
        markedNumbers.add(number);
        await markedNumbersRef.set(markedNumbers);
    }
  }

  Future<void> callNumber(String roomId) async {
    final gameRef = _db.child('games/$roomId');
    final snapshot = await gameRef.once();
    final gameData = snapshot.snapshot.value as Map<dynamic, dynamic>;

    final calledNumbers = (gameData['numbersCalled'] as List<dynamic>).cast<int>();
    
    List<int> availableNumbers = List.generate(75, (i) => i + 1)
        .where((n) => !calledNumbers.contains(n))
        .toList();

    if (availableNumbers.isNotEmpty) {
      availableNumbers.shuffle();
      final newNumber = availableNumbers.first;
      calledNumbers.add(newNumber);
      await _db.child('games/$roomId/numbersCalled').set(calledNumbers);
    }
  }

  Future<void> checkForBingo(String roomId, String playerId) async {
    final gameRef = _db.child('games/$roomId');
    final snapshot = await gameRef.once();
    final gameData = snapshot.snapshot.value as Map<dynamic, dynamic>;

    final players = gameData['players'] as Map<dynamic, dynamic>;
    final playerData = players[playerId] as Map<dynamic, dynamic>;
    final playerCard = (playerData['card'] as List<dynamic>).cast<int>();
    final markedNumbers = (playerData['markedNumbers'] as List<dynamic>).cast<int>();
    final calledNumbers = (gameData['numbersCalled'] as List<dynamic>).cast<int>();

    List<int> effectiveMarked = markedNumbers.where((n) => calledNumbers.contains(n)).toList();
    // Add free space
    if (playerCard[12] == 0) effectiveMarked.add(0);

    // Check rows, columns, and diagonals
    for (int i = 0; i < 5; i++) {
      // Check row
      if (_isBingoSet(playerCard.sublist(i * 5, i * 5 + 5), effectiveMarked)) {
        await _setWinner(roomId, playerId);
        return;
      }
      // Check column
      if (_isBingoSet([playerCard[i], playerCard[i+5], playerCard[i+10], playerCard[i+15], playerCard[i+20]], effectiveMarked)) {
        await _setWinner(roomId, playerId);
        return;
      }
    }
    // Check diagonals
    if (_isBingoSet([playerCard[0], playerCard[6], playerCard[12], playerCard[18], playerCard[24]], effectiveMarked)) {
        await _setWinner(roomId, playerId);
        return;
    }
    if (_isBingoSet([playerCard[4], playerCard[8], playerCard[12], playerCard[16], playerCard[20]], effectiveMarked)) {
        await _setWinner(roomId, playerId);
        return;
    }
  }

  bool _isBingoSet(List<int> line, List<int> marked) {
      return line.every((number) => marked.contains(number) || number == 0);
  }

  Future<void> _setWinner(String roomId, String playerId) async {
      await _db.child('games/$roomId/winner').set(playerId);
  }

  Stream<DatabaseEvent> getGameStream(String roomId) {
    return _db.child('games/$roomId').onValue;
  }

  Future<bool> roomExists(String roomId) async {
    final snapshot = await _db.child('games/$roomId').once();
    return snapshot.snapshot.exists;
  }

  String _generateRoomId() {
    return (10000 + Random().nextInt(90000)).toString();
  }

  List<int> _generateBingoCard() {
    List<int> card = List.generate(75, (i) => i + 1);
    card.shuffle();
    List<int> finalCard = card.sublist(0, 24);
    finalCard.insert(12, 0); // Free space
    return finalCard;
  }
}
