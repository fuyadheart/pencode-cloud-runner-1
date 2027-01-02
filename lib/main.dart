import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C5CE7),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TicTacToePage(),
    );
  }
}

/// Immutable game state for a single round of Tic Tac Toe.
class _GameState {
  const _GameState({
    required this.board,
    required this.turn,
    required this.winner,
    required this.winningLine,
  });

  final List<String> board; // '' | 'X' | 'O'
  final String turn; // 'X' starts
  final String? winner; // 'X' | 'O' | 'Draw' | null
  final List<int>? winningLine;

  static const List<List<int>> _lines = <List<int>>[
    <int>[0, 1, 2],
    <int>[3, 4, 5],
    <int>[6, 7, 8],
    <int>[0, 3, 6],
    <int>[1, 4, 7],
    <int>[2, 5, 8],
    <int>[0, 4, 8],
    <int>[2, 4, 6],
  ];

  factory _GameState.initial() => const _GameState(
        board: <String>['', '', '', '', '', '', '', '', ''],
        turn: 'X',
        winner: null,
        winningLine: null,
      );

  bool get isOver => winner != null;

  _GameState play(int index) {
    if (isOver || board[index].isNotEmpty) return this;

    final List<String> next = List<String>.of(board);
    next[index] = turn;

    for (final List<int> line in _lines) {
      final String a = next[line[0]];
      if (a.isNotEmpty && a == next[line[1]] && a == next[line[2]]) {
        return _GameState(
          board: next,
          turn: turn,
          winner: a,
          winningLine: line,
        );
      }
    }

    if (!next.contains('')) {
      return _GameState(
        board: next,
        turn: turn,
        winner: 'Draw',
        winningLine: null,
      );
    }

    return _GameState(
      board: next,
      turn: turn == 'X' ? 'O' : 'X',
      winner: null,
      winningLine: null,
    );
  }
}

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  _GameState _game = _GameState.initial();
  int _xScore = 0;
  int _oScore = 0;
  int _draws = 0;

  static const Color _xColor = Color(0xFF6C5CE7);
  static const Color _oColor = Color(0xFF00D2A0);

  void _onTap(int index) {
    final _GameState next = _game.play(index);
    if (identical(next, _game)) return;

    setState(() {
      _game = next;
      if (next.winner == 'X') _xScore++;
      if (next.winner == 'O') _oScore++;
      if (next.winner == 'Draw') _draws++;
    });
  }

  void _restart() {
    setState(() {
      _game = _GameState.initial();
    });
  }

  void _resetScores() {
    setState(() {
      _xScore = 0;
      _oScore = 0;
      _draws = 0;
      _game = _GameState.initial();
    });
  }

  String get _statusText {
    if (_game.winner == 'X') return 'Player X wins! 🎉';
    if (_game.winner == 'O') return 'Player O wins! 🎉';
    if (_game.winner == 'Draw') return "It's a draw!";
    return "Player ${_game.turn}'s turn";
  }

  Color get _statusColor {
    if (_game.winner == 'X') return _xColor;
    if (_game.winner == 'O') return _oColor;
    if (_game.winner == 'Draw') return Colors.amber;
    return _game.turn == 'X' ? _xColor : _oColor;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF16162B), Color(0xFF0B0B17)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: <Widget>[
                const SizedBox(height: 8),
                Text(
                  'TIC TAC TOE',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Two players · one device',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white54,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 20),
                _buildScoreboard(theme),
                const SizedBox(height: 22),
                _buildBoard(),
                const SizedBox(height: 22),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    key: ValueKey<String>(_statusText),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: _statusColor.withValues(alpha: 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      _statusText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: _statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.refresh_rounded),
                      style: FilledButton.styleFrom(
                        backgroundColor: _xColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      label: const Text('New Round'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _resetScores,
                      icon: const Icon(Icons.delete_outline_rounded),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      label: const Text('Reset Scores'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreboard(ThemeData theme) {
    Widget cell(String label, int value, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$value',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: <Widget>[
        cell('X WINS', _xScore, _xColor),
        const SizedBox(width: 10),
        cell('DRAWS', _draws, Colors.amber),
        const SizedBox(width: 10),
        cell('O WINS', _oScore, _oColor),
      ],
    );
  }

  Widget _buildBoard() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = (constraints.maxWidth > 420)
            ? 420
            : constraints.maxWidth;
        const double gap = 12;
        final double cellSize = (size - gap * 2) / 3;

        return Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(gap),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white12, width: 1.5),
          ),
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: List<Widget>.generate(9, (int i) {
              return SizedBox(
                width: cellSize,
                height: cellSize,
                child: _buildCell(i),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildCell(int index) {
    final String value = _game.board[index];
    final bool isWinning =
        _game.winningLine != null && _game.winningLine!.contains(index);
    final Color markColor = value == 'X' ? _xColor : _oColor;

    return GestureDetector(
      onTap: () => _onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isWinning
              ? markColor.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isWinning
                ? markColor
                : Colors.white.withValues(alpha: 0.10),
            width: isWinning ? 2.5 : 1.5,
          ),
          boxShadow: isWinning
              ? <BoxShadow>[
                  BoxShadow(
                    color: markColor.withValues(alpha: 0.5),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Center(
          child: value.isEmpty
              ? Icon(
                  Icons.circle_outlined,
                  color: Colors.white.withValues(alpha: 0.07),
                  size: 26,
                )
              : AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: 1.0,
                  child: Icon(
                    value == 'X' ? Icons.close_rounded : Icons.circle_outlined,
                    color: markColor,
                    size: 62,
                  ),
                ),
        ),
      ),
    );
  }
}
