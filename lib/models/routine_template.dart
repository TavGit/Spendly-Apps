import 'dart:convert';
import 'transaction_item.dart';

class RoutineTemplate {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;

  const RoutineTemplate({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
  });

  factory RoutineTemplate.fromMap(Map<String, dynamic> map) {
    return RoutineTemplate(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.fromString(map['type'] as String),
      category: map['category'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.value,
      'category': category,
    };
  }

  static String encodeList(List<RoutineTemplate> list) {
    return jsonEncode(list.map((e) => e.toMap()).toList());
  }

  static List<RoutineTemplate> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => RoutineTemplate.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
