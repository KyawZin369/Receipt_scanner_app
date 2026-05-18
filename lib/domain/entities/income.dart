import 'package:equatable/equatable.dart';

class IncomeSummary extends Equatable {
  const IncomeSummary({
    required this.count,
    required this.totalAll,
    required this.monthlyRecurring,
    required this.weeklyRecurring,
    required this.yearlyRecurring,
    this.totalSpentLinked = 0,
    this.remainingAcrossIncomes = 0,
  });

  final int count;
  final double totalAll;
  final double monthlyRecurring;
  final double weeklyRecurring;
  final double yearlyRecurring;

  /// Sum of expense amounts linked to any of this user’s income rows.
  final double totalSpentLinked;

  /// Sum of max(0, income.amount − spent_linked) across entries.
  final double remainingAcrossIncomes;

  factory IncomeSummary.fromJson(Map<String, dynamic> json) {
    double n(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    return IncomeSummary(
      count: (json['count'] as num?)?.toInt() ?? 0,
      totalAll: n(json['total_all']),
      monthlyRecurring: n(json['monthly_recurring']),
      weeklyRecurring: n(json['weekly_recurring']),
      yearlyRecurring: n(json['yearly_recurring']),
      totalSpentLinked: n(json['total_spent_linked']),
      remainingAcrossIncomes: n(json['remaining_across_incomes']),
    );
  }

  @override
  List<Object?> get props => [
    count,
    totalAll,
    monthlyRecurring,
    weeklyRecurring,
    yearlyRecurring,
    totalSpentLinked,
    remainingAcrossIncomes,
  ];
}

class Income extends Equatable {
  const Income({
    required this.id,
    required this.name,
    required this.amount,
    required this.recurrence,
    required this.description,
    required this.createdAt,
    this.spentLinked = 0,
    this.remainingAfterExpenses = 0,
  });

  final String id;
  final String name;
  final String amount;
  final String recurrence;
  final String description;
  final String createdAt;

  /// Portion of expenses explicitly linked to this income (same currency as [amount]).
  final double spentLinked;

  /// max(0, parsed [amount] − [spentLinked]) from API.
  final double remainingAfterExpenses;

  factory Income.fromJson(Map<String, dynamic> json) {
    double n(Object? v) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0;
    return Income(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      amount: json['amount'] as String? ?? '',
      recurrence: json['recurrence'] as String? ?? 'one_time',
      description: json['description'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      spentLinked: n(json['spent_linked']),
      remainingAfterExpenses: n(json['remaining_after_expenses']),
    );
  }

  static String recurrenceLabel(String code) {
    switch (code) {
      case 'monthly':
        return 'Every month';
      case 'weekly':
        return 'Every week';
      case 'yearly':
        return 'Every year';
      case 'one_time':
      default:
        return 'One-time';
    }
  }

  @override
  List<Object?> get props => [
    id,
    name,
    amount,
    recurrence,
    description,
    createdAt,
    spentLinked,
    remainingAfterExpenses,
  ];
}
