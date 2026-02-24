import 'package:flutter/material.dart';

class BingoCard extends StatelessWidget {
  final List<int> numbers;
  final List<int> calledNumbers;
  final Function(int) onNumberTapped;

  const BingoCard({
    super.key,
    required this.numbers,
    required this.calledNumbers,
    required this.onNumberTapped,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 25,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 1.0,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        // The center square is a free space
        if (index == 12) {
          return Card(
            elevation: 4,
            color: theme.colorScheme.secondaryContainer,
            child: Center(
              child: Icon(
                Icons.star,
                color: theme.colorScheme.onSecondaryContainer,
                size: 30,
              ),
            ),
          );
        }

        final number = numbers[index];
        final isCalled = calledNumbers.contains(number);

        return GestureDetector(
          onTap: () => onNumberTapped(number),
          child: Card(
            elevation: 2,
            color: isCalled ? theme.colorScheme.primaryContainer : theme.cardColor,
            child: Center(
              child: Text(
                number.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isCalled ? theme.colorScheme.onPrimaryContainer : theme.textTheme.bodyLarge?.color,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
