import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expense_splitter/controllers/expense_controller.dart';
import 'package:expense_splitter/controllers/member_controller.dart';
import 'package:expense_splitter/models/expense.dart';
import 'package:expense_splitter/models/member.dart';
import 'package:expense_splitter/views/add_edit_expense_screen.dart';
import 'package:expense_splitter/widgets/swipeable_tile.dart';

class ExpensesScreen extends StatefulWidget {
  final int tripId;

  const ExpensesScreen({Key? key, required this.tripId}) : super(key: key);

  @override
  _ExpensesScreenState createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final ExpenseController _expenseController = ExpenseController();
  final MemberController _memberController = MemberController();
  List<Expense> _expenses = [];
  List<Member> _members = [];
  double _totalExpenses = 0.0;
  bool _isLoading = true;

  final Map<String, IconData> _categoryIcons = {
    'Food': Icons.restaurant,
    'Travel': Icons.directions_car,
    'Stay': Icons.hotel,
    'Misc': Icons.miscellaneous_services,
  };

  final Map<String, Color> _categoryColors = {
    'Food': Colors.orange,
    'Travel': Colors.green,
    'Stay': Colors.blue,
    'Misc': Colors.purple,
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      final expenses =
          await _expenseController.getExpensesByTrip(widget.tripId);
      final members = await _memberController.getMembersByTrip(widget.tripId);
      final total = await _expenseController.getTotalExpenses(widget.tripId);

      setState(() {
        _expenses = expenses;
        _members = members;
        _totalExpenses = total;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading data: $e');
    }
  }

  String _getMemberName(int memberId) {
    try {
      return _members.firstWhere((m) => m.id == memberId).name;
    } catch (_) {
      return 'Unknown';
    }
  }

  String _formatSplitBetween(List<int> memberIds) {
    if (memberIds.isEmpty) return 'No one';
    if (memberIds.length == _members.length) return 'Everyone';

    final names = memberIds.map((id) => _getMemberName(id)).toList();
    if (names.length <= 2) {
      return names.join(' and ');
    } else {
      return '${names.take(2).join(', ')} +${names.length - 2} more';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildTotalCard(),
                Expanded(
                  child: _expenses.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No expenses yet',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Add your first expense to get started',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: _expenses.length,
                            itemBuilder: (context, index) =>
                                _buildExpenseCard(_expenses[index]),
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (_members.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Please add members first before creating expenses'),
                duration: Duration(seconds: 2),
              ),
            );
            return;
          }

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditExpenseScreen(
                tripId: widget.tripId,
                members: _members,
              ),
            ),
          );
          _loadData();
        },
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.blueAccent, Colors.lightBlueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Expenses',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              Text(
                '${_expenses.length} expense${_expenses.length != 1 ? 's' : ''}',
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '₹${_totalExpenses.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_members.length} member${_members.length != 1 ? 's' : ''}',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    final paidByName = _getMemberName(expense.paidBy);
    final splitBetween = _formatSplitBetween(expense.splitBetween);
    final perPersonShare =
        expense.splitBetween.isNotEmpty ? expense.amount / expense.splitBetween.length : 0.0;
    final categoryIcon = _categoryIcons[expense.category] ?? Icons.money;
    final categoryColor = _categoryColors[expense.category] ?? Colors.grey;

    return SwipeableTile(
      actions: [
        SwipeAction(
          icon: Icons.edit,
          color: Colors.blue,
          label: 'Edit',
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddEditExpenseScreen(
                  tripId: widget.tripId,
                  members: _members,
                  expense: expense,
                ),
              ),
            );
            _loadData();
          },
        ),
        SwipeAction(
          icon: Icons.delete,
          color: Colors.red,
          label: 'Delete',
          onTap: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Expense'),
                content: const Text('Are you sure you want to delete this expense?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              await _expenseController.deleteExpense(expense.id!);
              _loadData();
            }
          },
        ),
      ],
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: categoryColor.withOpacity(0.2),
                        child: Icon(categoryIcon, color: categoryColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        expense.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Text(
                    '₹${expense.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Paid by $paidByName',
                          style: TextStyle(color: Colors.grey[700]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.group, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Split: $splitBetween',
                          style: TextStyle(color: Colors.grey[700]),
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '₹${perPersonShare.toStringAsFixed(2)}/person',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                      Text(
                        DateFormat('MMM dd, yyyy').format(expense.date),
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
