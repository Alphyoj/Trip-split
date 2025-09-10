import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:expense_splitter/controllers/expense_controller.dart';
import 'package:expense_splitter/controllers/member_controller.dart';
import 'package:expense_splitter/models/expense.dart';
import 'package:expense_splitter/models/member.dart';

class SummaryScreen extends StatefulWidget {
  final int tripId;

  SummaryScreen({required this.tripId});

  @override
  _SummaryScreenState createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final ExpenseController _expenseController = ExpenseController();
  final MemberController _memberController = MemberController();
  List<Expense> _expenses = [];
  List<Member> _members = [];
  double _totalExpenses = 0.0;
  Map<String, double> _categoryExpenses = {};
  Map<int, double> _memberContributions = {};
  Map<int, double> _memberShares = {};
  Map<String, Map<String, double>> _balances = {};

  final List<Color> _chartColors = [
    Colors.blueAccent,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.redAccent,
    Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final expenses = await _expenseController.getExpensesByTrip(widget.tripId);
    final members = await _memberController.getMembersByTrip(widget.tripId);
    final total = await _expenseController.getTotalExpenses(widget.tripId);

    final categoryExpenses =
        _expenseController.calculateCategoryWiseExpenses(expenses);
    final memberIds = members.map((m) => m.id!).toList();
    final memberContributions =
        _expenseController.calculateMemberContributions(expenses, memberIds);
    final memberShares =
        _expenseController.calculateMemberShares(expenses, memberIds);
    final balances = _expenseController.calculateBalances(expenses, memberIds);

    setState(() {
      _expenses = expenses;
      _members = members;
      _totalExpenses = total;
      _categoryExpenses = categoryExpenses;
      _memberContributions = memberContributions;
      _memberShares = memberShares;
      _balances = balances;
    });
  }

  String _getMemberName(int memberId) {
    final member = _members.firstWhere(
        (m) => m.id == memberId,
        orElse: () =>
            Member(id: -1, tripId: widget.tripId, name: 'Unknown', contact: ''));
    return member.name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTotalCard(),
            SizedBox(height: 16),
            _buildCategoryChart(),
            SizedBox(height: 16),
            _buildMemberContributions(),
            SizedBox(height: 16),
            _buildBalanceSettlements(),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Trip Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            _buildInfoRow('Total Expenses', '₹${_totalExpenses.toStringAsFixed(2)}'),
            _buildInfoRow('Number of Expenses', '${_expenses.length}'),
            _buildInfoRow('Number of Members', '${_members.length}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          Spacer(),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCategoryChart() {
    final List<PieChartSectionData> pieSections = [];
    int colorIndex = 0;

    _categoryExpenses.forEach((category, amount) {
      final percentage = (_totalExpenses > 0) ? (amount / _totalExpenses * 100) : 0;

      pieSections.add(
        PieChartSectionData(
          color: _chartColors[colorIndex % _chartColors.length],
          value: amount,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 60,
          titleStyle: TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
      colorIndex++;
    });

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Expenses by Category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Container(
              height: 200,
              child: PieChart(PieChartData(
                sections: pieSections,
                centerSpaceRadius: 40,
              )),
            ),
            SizedBox(height: 12),
            _buildCategoryLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryLegend() {
    int colorIndex = 0;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: _categoryExpenses.entries.map((entry) {
        final color = _chartColors[colorIndex % _chartColors.length];
        colorIndex++;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 16, height: 16, color: color),
            SizedBox(width: 6),
            Text('${entry.key}: ₹${entry.value.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 13)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMemberContributions() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Member Contributions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Column(
              children: _members.map((member) {
                final paid = _memberContributions[member.id] ?? 0.0;
                final share = _memberShares[member.id] ?? 0.0;
                final balance = paid - share;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueAccent.withOpacity(0.2),
                    child: Text(member.name[0],
                        style: TextStyle(color: Colors.blueAccent)),
                  ),
                  title: Text(member.name,
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'Paid: ₹${paid.toStringAsFixed(2)} • Share: ₹${share.toStringAsFixed(2)}'),
                  trailing: Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      color: balance >= 0
                          ? Colors.green.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      balance >= 0
                          ? 'Owes ₹${balance.abs().toStringAsFixed(2)}'
                          : 'Owed ₹${balance.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                          color: balance >= 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSettlements() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Balance Settlements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            _balances.isEmpty
                ? Text('No balances to settle. Everything is even!',
                    style: TextStyle(color: Colors.grey[700]))
                : Column(
                    children: _balances.entries.map((fromEntry) {
                      final fromId = fromEntry.key;
                      final fromName = _getMemberName(int.parse(fromId));

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: fromEntry.value.entries.map((toEntry) {
                          final toId = toEntry.key;
                          final amount = toEntry.value;
                          final toName = _getMemberName(int.parse(toId));

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.arrow_forward,
                                color: Colors.blueAccent),
                            title: Text('$fromName owes $toName'),
                            trailing: Text('₹${amount.toStringAsFixed(2)}',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          );
                        }).toList(),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }
}
