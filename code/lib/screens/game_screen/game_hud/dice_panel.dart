import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../model/dice_result.dart';
import '../../../conquer_ui/fonts.dart';

class DiceSummary extends StatefulWidget {
  const DiceSummary(
    this.data, {
    super.key,
    required this.attackerColor,
    required this.defenderColor,
    required this.attackerName,
    required this.defenderName,
  });
  final DiceResult data;
  final Color attackerColor;
  final Color defenderColor;
  final String attackerName;
  final String defenderName;

  @override
  State<DiceSummary> createState() => _DiceSummaryState();
}

class _DiceSummaryState extends State<DiceSummary> {
  bool _animationComplete = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _animationComplete = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    String title = '';
    const Color titleColor = Colors.white;

    if (_animationComplete) {
      if (widget.data.attackerLosses < widget.data.defenderLosses) {
        title = 'Attack Won!';
      } else if (widget.data.attackerLosses > widget.data.defenderLosses) {
        title = 'Attack Lost!';
      }
    } else {
      title = 'Rolling Dice...';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: ConquerFonts.sectionTitle.copyWith(
            fontSize: 18,
            color: titleColor,
          ),
        ),
        if (_animationComplete) ...[
          const SizedBox(height: 4),
          Text(
            'You lose ${widget.data.attackerLosses} unit(s), ${widget.defenderName} loses ${widget.data.defenderLosses} unit(s)',
            style: ConquerFonts.labelSmall.copyWith(color: Colors.white70),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DiceRow(
              label: widget.attackerName,
              rolls: widget.data.attackerRolls,
              color: widget.attackerColor,
              losses: widget.data.attackerLosses,
            ),
            DiceRow(
              label: widget.defenderName,
              rolls: widget.data.defenderRolls,
              color: widget.defenderColor,
              losses: widget.data.defenderLosses,
            ),
          ],
        ),
      ],
    );
  }
}

class DiceRow extends StatelessWidget {
  const DiceRow({
    super.key,
    required this.label,
    required this.rolls,
    required this.color,
    required this.losses,
  });
  final String label;
  final List<int> rolls;
  final Color color;
  final int losses;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ConquerFonts.fieldLabel.copyWith(color: color)),
        const SizedBox(height: 6),
        Row(
          children: rolls
              .map(
                (roll) => Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: AnimatedDie(
                    finalValue: roll,
                    duration: const Duration(milliseconds: 2000),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class AnimatedDie extends StatefulWidget {
  const AnimatedDie({
    super.key,
    required this.finalValue,
    required this.duration,
  });

  final int finalValue;
  final Duration duration;

  @override
  State<AnimatedDie> createState() => _AnimatedDieState();
}

class _AnimatedDieState extends State<AnimatedDie> {
  late Timer _timer;
  int _currentValue = 1;

  @override
  void initState() {
    super.initState();
    _currentValue = Random().nextInt(6) + 1;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        setState(() {
          _currentValue = Random().nextInt(6) + 1;
        });
      }
    });

    Future.delayed(widget.duration, () {
      _timer.cancel();
      if (mounted) {
        setState(() {
          _currentValue = widget.finalValue;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          'assets/images/dice/$_currentValue.png',
          width: 40,
          height: 40,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
