import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  final String currencyCode;
  
  CurrencyInputFormatter({required this.currencyCode});

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final regEx = RegExp(r'[^\d\.]');
    String newText = newValue.text.replaceAll(regEx, '');

    if (newText.indexOf('.') != newText.lastIndexOf('.')) {
      newText = newText.substring(0, newText.lastIndexOf('.'));
    }

    if (newText.isEmpty) return newValue.copyWith(text: '');

    List<String> parts = newText.split('.');
    String integerPart = parts[0];
    String decimalPart = parts.length > 1 ? parts[1] : '';

    if (integerPart.isEmpty && decimalPart.isNotEmpty) {
      integerPart = '0';
    }

    int? parsedInt = int.tryParse(integerPart);
    if (parsedInt != null) {
      final formatter = NumberFormat.decimalPattern('en_US');
      integerPart = formatter.format(parsedInt);
    }

    String finalString = integerPart;
    if (parts.length > 1) {
      finalString += '.$decimalPart';
    }

    return TextEditingValue(
      text: finalString,
      selection: TextSelection.collapsed(offset: finalString.length),
    );
  }
}
