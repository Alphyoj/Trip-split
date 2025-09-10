import 'package:flutter/material.dart';
import 'package:expense_splitter/controllers/trip_controller.dart';
import 'package:expense_splitter/controllers/expense_controller.dart';
import 'package:expense_splitter/models/trip.dart';
import 'package:expense_splitter/views/expenses_screen.dart';
import 'package:expense_splitter/views/members_screen.dart';
import 'package:expense_splitter/views/summary_screen.dart';
import 'package:expense_splitter/views/add_edit_expense_screen.dart';
import 'package:expense_splitter/views/add_edit_member_screen.dart';

class TripDetailScreen extends StatefulWidget {
  final int tripId;

  TripDetailScreen({required this.tripId});

  @override
  _TripDetailScreenState createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TripController _tripController = TripController();
  final ExpenseController _expenseController = ExpenseController();
  Trip? _trip;
  double _totalExpenses = 0.0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);
    _loadTripData();
  }

  void _handleTabSelection() {
    setState(() {}); 
  }

  Future<void> _loadTripData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final trip = await _tripController.getTrip(widget.tripId);
      final total = await _expenseController.getTotalExpenses(widget.tripId);

      setState(() {
        _trip = trip;
        _totalExpenses = total;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading trip data: $e';
      });
    }
  }

  Future<void> _navigateToAddExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditExpenseScreen(
          tripId: widget.tripId,
          members: [],
        ),
      ),
    );
    _loadTripData();
  }

  Future<void> _navigateToAddMember() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditMemberScreen(
          tripId: widget.tripId,
        ),
      ),
    );
    _loadTripData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : _trip == null
                  ? _buildEmptyState()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        ExpensesScreen(tripId: widget.tripId),
                        MembersScreen(tripId: widget.tripId),
                        SummaryScreen(tripId: widget.tripId),
                      ],
                    ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(_trip?.name ?? 'Trip Details'),
      backgroundColor: Colors.blueAccent,
      bottom: _trip != null
          ? TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(8), color: Colors.white70),
              labelColor: Colors.blueAccent,
              unselectedLabelColor: Colors.white,
              tabs: [
                Tab(icon: Icon(Icons.receipt), text: 'Expenses'),
                Tab(icon: Icon(Icons.people), text: 'Members'),
                Tab(icon: Icon(Icons.pie_chart), text: 'Summary'),
              ],
            )
          : null,
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[800]),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadTripData,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('Trip not found', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    switch (_tabController.index) {
      case 0:
        return FloatingActionButton(
          onPressed: _navigateToAddExpense,
          child: Icon(Icons.add),
          backgroundColor: Colors.blueAccent,
          tooltip: 'Add Expense',
        );
      case 1:
        return FloatingActionButton(
          onPressed: _navigateToAddMember,
          child: Icon(Icons.person_add),
          backgroundColor: Colors.blueAccent,
          tooltip: 'Add Member',
        );
      case 2:
        return null;
      default:
        return null;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }
}
