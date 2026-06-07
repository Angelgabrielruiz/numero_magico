import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < 1 || value > 50) {
      _shakeController.forward(from: 0);
      return;
    }
    context.read<GameProvider>().guess(value);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0D1A), Color(0xFF1A0D2E), Color(0xFF0D1A2E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            _GlassBlob(top: -60, left: -80, size: 280, color: const Color(0x33A78BFA)),
            _GlassBlob(bottom: -80, right: -60, size: 320, color: const Color(0x2238BDF8)),
            _GlassBlob(top: 200, right: 40, size: 160, color: const Color(0x1FF472B6)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const _TitleCard(),
                      const SizedBox(height: 28),
                      const _FeedbackCard(),
                      const SizedBox(height: 28),
                      _InputCard(
                        controller: _controller,
                        focusNode: _focusNode,
                        shakeAnimation: _shakeAnimation,
                        onSubmit: _submit,
                      ),
                      const SizedBox(height: 20),
                      const _ResetButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────

class _GlassBlob extends StatelessWidget {
  final double? top, bottom, left, right, size;
  final Color color;

  const _GlassBlob({this.top, this.bottom, this.left, this.right, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _TitleCard extends StatelessWidget {
  const _TitleCard();

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      child: Column(
        children: [
          Text('✦', style: TextStyle(fontSize: 36, color: Colors.white.withValues(alpha: 0.6))),
          const SizedBox(height: 8),
          const Text(
            'Número Mágico',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w300, color: Colors.white, letterSpacing: 2),
          ),
          const SizedBox(height: 4),
          Text(
            'Del 1 al 50',
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.4), letterSpacing: 1.5),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>().state;

    return _GlassCard(
      child: Column(
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: state.feedbackColor, letterSpacing: 0.5),
            child: Text(state.feedbackMessage, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final used = i < state.attempts;
              final isLast = used && i == state.attempts - 1;
              Color dotColor;
              if (!used) {
                dotColor = Colors.white.withValues(alpha: 0.2);
              } else if (state.won && isLast) {
                dotColor = const Color(0xFFA5D6A7);
              } else if (state.lost) {
                dotColor = const Color(0xFFEF9A9A);
              } else {
                dotColor = Colors.white.withValues(alpha: 0.6);
              }
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 10,
                height: 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final Animation<double> shakeAnimation;
  final VoidCallback onSubmit;

  const _InputCard({required this.controller, required this.focusNode, required this.shakeAnimation, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    final gameOver = context.watch<GameProvider>().state.gameOver;

    return AnimatedBuilder(
      animation: shakeAnimation,
      builder: (context, child) {
        final t = shakeAnimation.value;
        final offset = t == 0 || t == 1 ? 0.0 : 8.0 * (t % 1 < 0.5 ? t : 1 - t) * 2;
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: _GlassCard(
        child: Column(
          children: [
            TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: !gameOver,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w200, color: Colors.white, letterSpacing: 4),
              decoration: InputDecoration(
                hintText: '—',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 32),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: _GlassButton(label: 'Adivinar', onPressed: gameOver ? null : onSubmit),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _GlassButton({required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return GestureDetector(
      onTap: onPressed,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: disabled ? 0.04 : 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: disabled ? 0.06 : 0.2)),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                letterSpacing: 2,
                color: Colors.white.withValues(alpha: disabled ? 0.2 : 0.9),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.read<GameProvider>().reset(),
      child: Text(
        'Nueva partida',
        style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 13, letterSpacing: 1.5),
      ),
    );
  }
}
