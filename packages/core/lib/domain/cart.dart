import 'cart_id.dart';
import 'cart_line.dart';
import 'cart_line_id.dart';
import 'failures.dart';
import 'store_id.dart';

enum CartStatus { open, completed, held, discarded }

class Cart {
  Cart({
    required this.id,
    required this.storeId,
    required this.lines,
    this.status = CartStatus.open,
    this.shiftId,
    this.userId,
    this.holdLabel,
  });

  final CartId id;
  final StoreId storeId;
  final List<CartLine> lines;
  final CartStatus status;
  final String? shiftId;
  final String? userId;
  final String? holdLabel;

  bool get isEmpty => lines.isEmpty;

  Cart copyWith({
    List<CartLine>? lines,
    CartStatus? status,
    String? shiftId,
    String? userId,
    String? holdLabel,
    bool clearHoldLabel = false,
  }) {
    return Cart(
      id: id,
      storeId: storeId,
      lines: lines ?? this.lines,
      status: status ?? this.status,
      shiftId: shiftId ?? this.shiftId,
      userId: userId ?? this.userId,
      holdLabel: clearHoldLabel ? null : (holdLabel ?? this.holdLabel),
    );
  }

  Cart addLine(CartLine line) => copyWith(lines: [...lines, line]);

  Cart updateLine(CartLineId lineId, int quantity) {
    final updated = lines.map((line) {
      if (line.lineId == lineId) return line.withQuantity(quantity);
      return line;
    }).toList();
    return copyWith(lines: updated);
  }

  Cart removeLine(CartLineId lineId) {
    return copyWith(
      lines: lines.where((l) => l.lineId != lineId).toList(),
    );
  }

  Cart replaceLine(CartLine line) {
    final found = lines.any((l) => l.lineId == line.lineId);
    if (!found) {
      throw const ValidationFailure('Línea no encontrada en el carro');
    }
    return copyWith(
      lines: lines.map((l) => l.lineId == line.lineId ? line : l).toList(),
    );
  }

  Cart markCompleted() => copyWith(status: CartStatus.completed);

  Cart markHeld(String label) => copyWith(
        status: CartStatus.held,
        holdLabel: label,
      );

  Cart markOpenFromHold() => copyWith(
        status: CartStatus.open,
        clearHoldLabel: true,
      );

  Cart markDiscarded() => copyWith(status: CartStatus.discarded);
}
