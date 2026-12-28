import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IDTextEditingController extends TextEditingController {
  IDTextEditingController({String? text}) : super(text: text);

  String get id => trimID(value.text);

  set id(String newID) => text = formatID(newID);
}

class IDTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    } else if (newValue.text.compareTo(oldValue.text) == 0) {
      return newValue;
    } else {
      final caret = newValue.selection.isValid
          ? newValue.selection.extentOffset
          : newValue.text.length;
      int selectionIndexFromTheRight = newValue.text.length - caret;
      String newID = formatID(newValue.text);
      final composing = newValue.composing;
      return TextEditingValue(
        text: newID,
        selection: TextSelection.collapsed(
          offset: (newID.length - selectionIndexFromTheRight)
              .clamp(0, newID.length)
              .toInt(),
        ),
        // https://github.com/flutter/flutter/issues/78066#issuecomment-797869906
        composing: composing.isValid && composing.end <= newID.length
            ? composing
            : TextRange.empty,
      );
    }
  }
}

final _idNoise = RegExp(r'[\s\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]');
final _localDigits = RegExp(r'[\u06f0-\u06f9\u0660-\u0669]');

/// Converts Persian/Arabic digits and drops whitespace and direction marks.
String normalizeID(String id) {
  return id.replaceAll(_idNoise, '').replaceAllMapped(_localDigits, (m) {
    final c = m[0]!.codeUnitAt(0);
    return String.fromCharCode(0x30 + (c >= 0x06f0 ? c - 0x06f0 : c - 0x0660));
  });
}

String formatID(String id) {
  String id2 = normalizeID(id);
  String suffix = '';
  if (id2.endsWith(r'\r') || id2.endsWith(r'/r')) {
    suffix = id2.substring(id2.length - 2, id2.length);
    id2 = id2.substring(0, id2.length - 2);
  }
  if (int.tryParse(id2) == null) return id;
  String newID = '';
  if (id2.length <= 3) {
    newID = id2;
  } else {
    var n = id2.length;
    var a = n % 3 != 0 ? n % 3 : 3;
    newID = id2.substring(0, a);
    for (var i = a; i < n; i += 3) {
      newID += " ${id2.substring(i, i + 3)}";
    }
  }
  return newID + suffix;
}

String trimID(String id) {
  return normalizeID(id);
}
