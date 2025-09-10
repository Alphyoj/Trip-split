import 'package:expense_splitter/models/expense.dart';
import 'package:expense_splitter/repositories/expense_repository.dart';

class ExpenseController {
  final ExpenseRepository _expenseRepository = ExpenseRepository();

  Future<int> addExpense(Expense expense) async {
    try {
      return await _expenseRepository.insertExpense(expense);
    } catch (e) {
      print('Error adding expense: $e');
      rethrow;
    }
  }

  Future<List<Expense>> getExpensesByTrip(int tripId) async {
    try {
      return await _expenseRepository.getExpensesByTrip(tripId);
    } catch (e) {
      print('Error getting expenses by trip: $e');
      return [];
    }
  }

  Future<Expense?> getExpense(int id) async {
    try {
      return await _expenseRepository.getExpense(id);
    } catch (e) {
      print('Error getting expense: $e');
      return null;
    }
  }

  Future<int> updateExpense(Expense expense) async {
    try {
      return await _expenseRepository.updateExpense(expense);
    } catch (e) {
      print('Error updating expense: $e');
      rethrow;
    }
  }

  Future<int> deleteExpense(int id) async {
    try {
      return await _expenseRepository.deleteExpense(id);
    } catch (e) {
      print('Error deleting expense: $e');
      rethrow;
    }
  }

  Future<double> getTotalExpenses(int tripId) async {
    try {
      return await _expenseRepository.getTotalExpensesByTrip(tripId);
    } catch (e) {
      print('Error getting total expenses: $e');
      return 0.0;
    }
  }

  
  Map<String, double> calculateCategoryWiseExpenses(List<Expense> expenses) {
    final categoryMap = <String, double>{};
    for (var expense in expenses) {
      categoryMap.update(expense.category, (v) => v + expense.amount,
          ifAbsent: () => expense.amount);
    }
    return categoryMap;
  }

  
  Map<int, double> calculateMemberContributions(
      List<Expense> expenses, List<int> memberIds) {
    final contributions = {for (var id in memberIds) id: 0.0};
    for (var expense in expenses) {
      contributions.update(expense.paidBy, (v) => v + expense.amount,
          ifAbsent: () => expense.amount);
    }
    return contributions;
  }

 
  Map<int, double> calculateMemberShares(
      List<Expense> expenses, List<int> memberIds) {
    final shares = {for (var id in memberIds) id: 0.0};
    for (var expense in expenses) {
      if (expense.splitBetween.isEmpty) continue;
      final share = expense.amount / expense.splitBetween.length;
      for (var memberId in expense.splitBetween) {
        shares.update(memberId, (v) => v + share, ifAbsent: () => share);
      }
    }
    return shares;
  }

 
  Map<String, Map<String, double>> calculateBalances(
      List<Expense> expenses, List<int> memberIds) {
    final paid = calculateMemberContributions(expenses, memberIds);
    final owed = calculateMemberShares(expenses, memberIds);

    final balances = {
      for (var id in memberIds) id: (paid[id] ?? 0) - (owed[id] ?? 0)
    };

    final debtors = <Map<String, dynamic>>[];
    final creditors = <Map<String, dynamic>>[];

    for (var entry in balances.entries) {
      if (entry.value < 0) {
        debtors.add({'id': entry.key, 'amount': -entry.value});
      } else if (entry.value > 0) {
        creditors.add({'id': entry.key, 'amount': entry.value});
      }
    }

    debtors.sort((a, b) => (a['amount'] as double).compareTo(b['amount'] as double));
    creditors.sort((a, b) => (a['amount'] as double).compareTo(b['amount'] as double));

    final transactions = <Map<String, dynamic>>[];
    int i = 0, j = 0;
    while (i < debtors.length && j < creditors.length) {
      final double minAmount = (debtors[i]['amount'] as double) <
              (creditors[j]['amount'] as double)
          ? debtors[i]['amount'] as double
          : creditors[j]['amount'] as double;

      transactions.add({
        'from': debtors[i]['id'],
        'to': creditors[j]['id'],
        'amount': minAmount,
      });

      debtors[i]['amount'] -= minAmount;
      creditors[j]['amount'] -= minAmount;

      if (debtors[i]['amount'] == 0.0) i++;
      if (creditors[j]['amount'] == 0.0) j++;
    }

    final result = <String, Map<String, double>>{};
    for (var t in transactions) {
      final fromId = t['from'].toString();
      final toId = t['to'].toString();
      final amount = t['amount'] as double;
      result.putIfAbsent(fromId, () => {});
      result[fromId]![toId] = amount;
    }
    return result;
  }
}
