class Bill {
  final int? id;
  final int userId;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String? note;
  final bool hasReminder;

  Bill({
    this.id,
    required this.userId,
    required this.name,
    required this.amount,
    required this.dueDate,
    this.note,
    this.hasReminder = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'note': note,
      'hasReminder': hasReminder ? 1 : 0,
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'],
      userId: map['userId'],
      name: map['name'],
      amount: map['amount'],
      dueDate: DateTime.parse(map['dueDate']),
      note: map['note'],
      hasReminder: map['hasReminder'] == 1,
    );
  }

  Bill copyWith({
    int? id,
    int? userId,
    String? name,
    double? amount,
    DateTime? dueDate,
    String? note,
    bool? hasReminder,
  }) {
    return Bill(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      hasReminder: hasReminder ?? this.hasReminder,
    );
  }
}