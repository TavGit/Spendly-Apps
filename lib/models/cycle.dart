class Cycle {
  final int? id;
  final String title;
  final String monthYear;
  final String createdAt;

  const Cycle({
    this.id,
    required this.title,
    required this.monthYear,
    required this.createdAt,
  });

  factory Cycle.fromMap(Map<String, dynamic> map) {
    return Cycle(
      id: map['id'] as int?,
      title: map['title'] as String,
      monthYear: map['month_year'] as String,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'month_year': monthYear,
      'created_at': createdAt,
    };
  }

  Cycle copyWith({
    int? id,
    String? title,
    String? monthYear,
    String? createdAt,
  }) {
    return Cycle(
      id: id ?? this.id,
      title: title ?? this.title,
      monthYear: monthYear ?? this.monthYear,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
