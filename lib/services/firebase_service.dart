import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Add Transaction
  Future<void> addTransaction(TransactionModel transaction) async {
    if (currentUserId == null) {
      throw Exception('User not logged in');
    }
    
    try {
      await _db.collection('transactions').add(transaction.toMap());
      print('✅ Transaction added successfully');
    } catch (e) {
      print('❌ Error adding transaction: $e');
      rethrow;
    }
  }

  // Get Transactions Stream
  Stream<List<TransactionModel>> getTransactions() {
    if (currentUserId == null) return Stream.value([]);
    
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: currentUserId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Get Transactions for current month
  Stream<List<TransactionModel>> getMonthTransactions() {
    if (currentUserId == null) return Stream.value([]);
    
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return _db
        .collection('transactions')
        .where('userId', isEqualTo: currentUserId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Save Budget
  Future<void> saveBudget(Budget budget) async {
    await _db.collection('budgets').doc(currentUserId).set(budget.toMap());
  }

  // Get Budget Stream
  Stream<Budget?> getBudget() {
    if (currentUserId == null) return Stream.value(null);
    
    return _db
        .collection('budgets')
        .doc(currentUserId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          return Budget.fromMap(doc.id, doc.data()!);
        });
  }

  // Calculate totals
  Future<Map<String, double>> getMonthTotals() async {
    final transactions = await getMonthTransactions().first;
    
    double totalIncome = 0;
    double totalExpense = 0;

    for (var t in transactions) {
      if (t.isIncome) {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }
    }

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }

  // Get spending by category
  Future<Map<String, double>> getSpendingByCategory() async {
    final transactions = await getMonthTransactions().first;
    final Map<String, double> categoryTotals = {};

    for (var t in transactions) {
      if (!t.isIncome) {
        categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
      }
    }

    return categoryTotals;
  }
}