import 'package:flutter/material.dart';
import '../theme/note_ledger_theme.dart';

/// Folded currency-paper panel used for the total.
class NotePanel extends StatelessWidget {
  final Widget child;
  final String? watermark;

  const NotePanel({
    super.key,
    required this.child,
    this.watermark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: NoteColors.hairStrong),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [NoteColors.paperHi, NoteColors.paperLo],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _GuillochePainter()),
            ),
            if (watermark != null && watermark!.isNotEmpty)
              Positioned(
                right: 6,
                bottom: -22,
                child: Text(
                  watermark!,
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 112,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: NoteColors.note.withValues(alpha: 0.07),
                  ),
                ),
              ),
            const Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(7),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.fromBorderSide(
                      BorderSide(color: Color(0x4D12160F)),
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(top: 0, right: 0, child: _NoteFold()),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteFold extends StatelessWidget {
  const _NoteFold();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(36, 36),
      painter: _FoldPainter(),
    );
  }
}

class _FoldPainter extends CustomPainter {
  const _FoldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final fold = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(fold, Paint()..color = NoteColors.paperLo);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, size.height),
      Paint()
        ..color = const Color(0x3812160F)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GuillochePainter extends CustomPainter {
  const _GuillochePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = NoteColors.note.withValues(alpha: 0.18);
    final center = Offset(size.width - 28, 36);
    for (var i = 0; i < 5; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: 170 - (i * 22),
          height: 108 - (i * 14),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LedgerHeading extends StatelessWidget {
  final String title;
  final String? tag;
  final Color? tagColor;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  const LedgerHeading({
    super.key,
    required this.title,
    this.tag,
    this.tagColor,
    this.onAction,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: NoteColors.ink, width: 1.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (tag != null)
            Text(
              tag!,
              style: NoteType.micro.copyWith(color: tagColor ?? NoteColors.ink2),
            ),
          if (onAction != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: onAction,
              icon: Icon(actionIcon ?? Icons.chevron_right, color: NoteColors.ink2),
            ),
        ],
      ),
    );
  }
}

class LedgerRow extends StatelessWidget {
  final Widget? mark;
  final String title;
  final String? subtitle;
  final String amount;
  final Color? amountColor;
  final VoidCallback? onTap;
  final bool strongRule;

  const LedgerRow({
    super.key,
    this.mark,
    required this.title,
    this.subtitle,
    required this.amount,
    this.amountColor,
    this.onTap,
    this.strongRule = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: strongRule ? NoteColors.ink : NoteColors.hair,
              width: strongRule ? 1.5 : 1,
            ),
          ),
        ),
        child: Row(
          children: [
            if (mark != null) ...[
              mark!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: NoteColors.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 12, color: NoteColors.ink2),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              amount,
              style: NoteType.money.copyWith(
                fontSize: 16,
                color: amountColor ?? NoteColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ruled progress. [greenFraction] and [overFraction] are portions of the track.
class RuledMeter extends StatelessWidget {
  final double greenFraction;
  final double overFraction;
  final bool ticks;
  final String? markerLabel;

  const RuledMeter({
    super.key,
    required this.greenFraction,
    this.overFraction = 0,
    this.ticks = false,
    this.markerLabel,
  });

  @override
  Widget build(BuildContext context) {
    final green = greenFraction.clamp(0.0, 1.0);
    final over = overFraction.clamp(0.0, (1.0 - green).clamp(0.0, 1.0));
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final trackHeight = ticks ? 15.0 : 13.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (markerLabel != null)
              Padding(
                padding: EdgeInsets.only(
                  left: (width * green - 36).clamp(0.0, (width - 72).clamp(0.0, width)),
                  bottom: 4,
                ),
                child: Text(markerLabel!, style: NoteType.micro),
              ),
            SizedBox(
              width: width,
              height: trackHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.fromBorderSide(
                          BorderSide(color: NoteColors.hairStrong),
                        ),
                        color: Color(0x1A12160F),
                      ),
                    ),
                  ),
                  if (ticks)
                    const Positioned.fill(child: CustomPaint(painter: _TickPainter())),
                  if (green > 0)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: width * green,
                      child: const ColoredBox(color: NoteColors.note),
                    ),
                  if (over > 0)
                    Positioned(
                      left: width * green,
                      top: 0,
                      bottom: 0,
                      width: width * over,
                      child: const ClipRect(
                        child: CustomPaint(painter: _HatchPainter()),
                      ),
                    ),
                  if (over > 0)
                    Positioned(
                      left: width * green - 1,
                      top: 0,
                      bottom: 0,
                      width: 2,
                      child: const ColoredBox(color: NoteColors.ink),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = NoteColors.overTint);
    final paint = Paint()
      ..color = NoteColors.over
      ..strokeWidth = 3;
    for (double x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TickPainter extends CustomPainter {
  const _TickPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x3812160F)
      ..strokeWidth = 1;
    for (var i = 1; i < 10; i++) {
      final x = size.width * (i / 10);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MeterLegend extends StatelessWidget {
  final String start;
  final String end;

  const MeterLegend({super.key, required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(start, style: NoteType.micro.copyWith(fontFamily: 'monospace')),
          Text(end, style: NoteType.micro.copyWith(fontFamily: 'monospace')),
        ],
      ),
    );
  }
}
