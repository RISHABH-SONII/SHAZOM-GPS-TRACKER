class Expense {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  bool isSelected;

  Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.isSelected = false,
  });
}
