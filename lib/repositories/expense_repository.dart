import 'package:expense_splitter/database_helper.dart';
import 'package:expense_splitter/models/expense.dart';

class ExpenseRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insertExpense(Expense expense) async {
    final int expenseId =
        await _databaseHelper.insert('expenses', expense.toMap());

    for (int memberId in expense.splitBetween) {
      final double shareAmount = expense.amount / expense.splitBetween.length;
      await _databaseHelper.insert('expense_splits', {
        'expense_id': expenseId,
        'member_id': memberId,
        'share_amount': shareAmount,
      });
    }
    return expenseId;
  }

  Future<List<Expense>> getExpensesByTrip(int tripId) async {
    try {
      final expenseMaps = await _databaseHelper.query(
        'expenses',
        where: 'trip_id = ?',
        whereArgs: [tripId],
        columns: [],
      );

      List<Expense> expenses = [];
      for (var expenseMap in expenseMaps) {
        final expense = Expense.fromMap(expenseMap);

        final splitMaps = await _databaseHelper.query(
          'expense_splits',
          where: 'expense_id = ?',
          whereArgs: [expense.id],
          columns: [],
        );

        expense.splitBetween =
            splitMaps.map((map) => map['member_id'] as int).toList();
        expenses.add(expense);
      }
      return expenses;
    } catch (e) {
      print('Error getting expenses by trip: $e');
      return [];
    }
  }

  Future<Expense?> getExpense(int id) async {
    try {
      final maps = await _databaseHelper.query(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
        columns: [],
      );

      if (maps.isNotEmpty) {
        final expense = Expense.fromMap(maps.first);

        final splitMaps = await _databaseHelper.query(
          'expense_splits',
          where: 'expense_id = ?',
          whereArgs: [id],
          columns: [],
        );

        expense.splitBetween =
            splitMaps.map((map) => map['member_id'] as int).toList();
        return expense;
      }
      return null;
    } catch (e) {
      print('Error getting expense: $e');
      return null;
    }
  }

  Future<int> updateExpense(Expense expense) async {
    try {
      final result = await _databaseHelper.update(
        'expenses',
        expense.toMap(),
        where: 'id = ?',
        whereArgs: [expense.id],
      );

      await _databaseHelper.delete(
        'expense_splits',
        where: 'expense_id = ?',
        whereArgs: [expense.id],
      );

      for (int memberId in expense.splitBetween) {
        final double shareAmount = expense.amount / expense.splitBetween.length;
        await _databaseHelper.insert('expense_splits', {
          'expense_id': expense.id,
          'member_id': memberId,
          'share_amount': shareAmount,
        });
      }
      return result;
    } catch (e) {
      print('Error updating expense: $e');
      rethrow;
    }
  }

  Future<int> deleteExpense(int id) async {
    try {
      await _databaseHelper.delete(
        'expense_splits',
        where: 'expense_id = ?',
        whereArgs: [id],
      );
      return await _databaseHelper.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting expense: $e');
      rethrow;
    }
  }

  Future<double> getTotalExpensesByTrip(int tripId) async {
    try {
      final maps = await _databaseHelper.query(
        'expenses',
        where: 'trip_id = ?',
        whereArgs: [tripId],
        columns: ['SUM(amount) as total'],
      );

      if (maps.isNotEmpty && maps.first['total'] != null) {
        final num totalNum = maps.first['total'] as num;
        return totalNum.toDouble();
      }
      return 0.0;
    } catch (e) {
      print('Error getting total expenses: $e');
      return 0.0;
    }
  }
}
