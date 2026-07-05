enum TransactionType { payment, refund }

TransactionType transactionTypeFromString(String value) {
  return value == 'refund' ? TransactionType.refund : TransactionType.payment;
}

class TransactionItem {
  final int id;
  final int bookingId;
  final String title;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String status;

  TransactionItem({
    required this.id,
    required this.bookingId,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      bookingId: json['booking_id'] is int
          ? json['booking_id']
          : int.tryParse(json['booking_id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      type: transactionTypeFromString(json['type']?.toString() ?? 'payment'),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      status: json['status']?.toString() ?? '',
    );
  }
}

class TransactionSummary {
  final double totalSpent;
  final int activeBookings;

  TransactionSummary({required this.totalSpent, required this.activeBookings});

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    return TransactionSummary(
      totalSpent: (json['total_spent'] as num?)?.toDouble() ?? 0,
      activeBookings: json['active_bookings'] is int
          ? json['active_bookings']
          : int.tryParse(json['active_bookings']?.toString() ?? '0') ?? 0,
    );
  }
}

class TransactionsResponse {
  final TransactionSummary summary;
  final List<TransactionItem> items;

  TransactionsResponse({required this.summary, required this.items});

  factory TransactionsResponse.fromJson(Map<String, dynamic> json) {
    return TransactionsResponse(
      summary: TransactionSummary.fromJson(
        json['summary'] as Map<String, dynamic>? ?? {},
      ),
      items: (json['items'] as List? ?? [])
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
