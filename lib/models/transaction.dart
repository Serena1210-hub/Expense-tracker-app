import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String userId;
  final double amount;
  final String description;
  final String category;
  final bool isIncome; // true for income, false for expense
  final DateTime date;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.description,
    required this.category,
    required this.isIncome,
    required this.date,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'description': description,
      'category': category,
      'isIncome': isIncome,
      'date': Timestamp.fromDate(date),
    };
  }

  // Create from Firebase document
  factory TransactionModel.fromMap(String id, Map<String, dynamic> map) {
    return TransactionModel(
      id: id,
      userId: map['userId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      isIncome: map['isIncome'] ?? false,
      date: (map['date'] as Timestamp).toDate(),
    );
  }
}

class Budget {
  final String id;
  final String userId;
  final double totalBudget;
  final double savingsPercentage;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> selectedCategories;

  Budget({
    required this.id,
    required this.userId,
    required this.totalBudget,
    required this.savingsPercentage,
    required this.startDate,
    required this.endDate,
    required this.selectedCategories,
  });

  double get spendingLimit => totalBudget * (1 - savingsPercentage / 100);
  double get savingsGoal => totalBudget * (savingsPercentage / 100);

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'totalBudget': totalBudget,
      'savingsPercentage': savingsPercentage,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'selectedCategories': selectedCategories,
    };
  }

  factory Budget.fromMap(String id, Map<String, dynamic> map) {
    return Budget(
      id: id,
      userId: map['userId'] ?? '',
      totalBudget: (map['totalBudget'] ?? 0).toDouble(),
      savingsPercentage: (map['savingsPercentage'] ?? 10).toDouble(),
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      selectedCategories: List<String>.from(map['selectedCategories'] ?? []),
    );
  }
}