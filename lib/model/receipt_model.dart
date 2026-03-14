class ReceiptModel {
  final String? id;
  final String vendor;
  final DateTime date;
  final double totalAmount;
  final Map<String, double> categories;
  final String imageUrl;
  final String pdfUrl;

  ReceiptModel({
    this.id,
    required this.vendor,
    required this.date,
    required this.totalAmount,
    required this.categories,
    required this.imageUrl,
    required this.pdfUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vendor': vendor,
      'date': date.toIso8601String(),
      'totalAmount': totalAmount,
      'categories': categories,
      'imageUrl': imageUrl,
      'pdfUrl': pdfUrl,
    };
  }

  factory ReceiptModel.fromMap(Map<String, dynamic> map) {
    return ReceiptModel(
      id: map['id'],
      vendor: map['vendor'],
      date: DateTime.parse(map['date']),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      categories: Map<String, double>.from(map['categories'] ?? {}),
      imageUrl: map['imageUrl'],
      pdfUrl: map['pdfUrl'],
    );
  }
}
