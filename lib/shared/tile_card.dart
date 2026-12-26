import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Bordered box around a list tile.
///
/// A [Material] rather than a decorated [Container], so the tile can paint its
/// ink. Flutter asserts in debug when a coloured box sits in between.
class TileCard extends StatelessWidget {
  const TileCard({
    super.key,
    required this.child,
    this.selected = false,
    this.gap = 8,
  });

  final Widget child;
  final bool selected;

  /// Space below the card.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: selected ? c.primary : c.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      ),
    );
  }
}
