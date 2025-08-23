class TicketModel {
  final int id;
  final String type;
  final DateTime createdDate;
  final String issue;
  final TicketStatus status;

  TicketModel({
    required this.id,
    required this.type,
    required this.createdDate,
    required this.issue,
    required this.status,
  });
}

enum TicketStatus { open, inProgress, close }
