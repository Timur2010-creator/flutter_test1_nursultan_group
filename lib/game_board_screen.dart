import 'package:flutter/material.dart';
import 'memory_card.dart';

class GameBoardScreen extends StatefulWidget {
  const GameBoardScreen({super.key});

  @override
  State<GameBoardScreen> createState() => _GameBoardScreenState();
}

class _GameBoardScreenState extends State<GameBoardScreen> {
  late List<MemoryCard> cards;

  int? firstSelectedIndex;
  int errorCount = 0;
  final int maxErrors = 2;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    cards = [
      MemoryCard(color: Colors.blue),
      MemoryCard(color: Colors.red),
      MemoryCard(color: Colors.blue),
      MemoryCard(color: Colors.red),
    ];
    // При желании карточки можно раскомментировать для случайного порядка:
    // cards.shuffle();

    firstSelectedIndex = null;
    errorCount = 0;
    isProcessing = false;
  }

  void _onCardTap(int index) {
    if (cards[index].isFaceUp ||
        cards[index].isMatched ||
        errorCount >= maxErrors ||
        isProcessing) {
      return;
    }

    setState(() {
      cards[index].isFaceUp = true;
    });

    if (firstSelectedIndex == null) {
      firstSelectedIndex = index;
    } else {
      int previousIndex = firstSelectedIndex!;

      if (cards[previousIndex].color == cards[index].color) {
        // Совпадение
        setState(() {
          cards[previousIndex].isMatched = true;
          cards[index].isMatched = true;
          firstSelectedIndex = null;
        });
      } else {
        // Ошибка
        setState(() {
          errorCount++;
          isProcessing = true;
        });

        Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted) {
            setState(() {
              cards[previousIndex].isFaceUp = false;
              cards[index].isFaceUp = false;
              firstSelectedIndex = null;
              isProcessing = false;
            });
          }
        });
      }
    }
  }

  String _getStatusText() {
    bool isAllMatched = cards.every((card) => card.isMatched);

    if (isAllMatched) {
      return 'Успешно';
    } else if (errorCount >= maxErrors) {
      return 'У вас не осталось попыток';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    String statusText = _getStatusText();
    int remainingAttempts = maxErrors - errorCount;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Игра "Найти пару"'),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Счетчик ошибок и подсказка с количеством оставшихся попыток
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Количество ошибочных попыток: $errorCount',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Подсказка об оставшихся попытках
                    Text(
                      'Осталось попыток: $remainingAttempts',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: remainingAttempts > 0
                            ? Colors.blueGrey
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Сетка карточек
            Expanded(
              child: GridView.builder(
                itemCount: cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  final card = cards[index];

                  return GestureDetector(
                    onTap: () => _onCardTap(index),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: card.isMatched ? 0.6 : 1.0,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: card.isFaceUp || card.isMatched
                              ? card.color
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: card.isFaceUp || card.isMatched
                                ? Colors.transparent
                                : Colors.blueGrey.shade200,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: card.isMatched
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 40,
                                )
                              : (!card.isFaceUp
                                  ? Icon(
                                      Icons.help_outline,
                                      color: Colors.blueGrey[300],
                                      size: 36,
                                    )
                                  : null),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Вывод статуса игры
            if (statusText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: statusText == 'Успешно' ? Colors.green : Colors.red,
                  ),
                ),
              ),

            // Кнопка перезапуска
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _resetGame();
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'Сбросить игру',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}