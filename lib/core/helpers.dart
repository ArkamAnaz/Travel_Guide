import 'package:material_ui/material_ui.dart';

/// 60000 -> "Rs. 60,000"
String formatRs(double amount) {
  final digits = amount.toStringAsFixed(0);
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return 'Rs. $buffer';
}

/// 0 -> "Free", otherwise "Rs. 2,000"
String priceText(double price) => price == 0 ? 'Free' : formatRs(price);

/// Shows a small message at the bottom of the screen.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
