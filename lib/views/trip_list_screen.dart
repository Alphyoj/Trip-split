import 'package:flutter/material.dart';
import 'package:expense_splitter/controllers/trip_controller.dart';
import 'package:expense_splitter/models/trip.dart';
import 'package:expense_splitter/views/trip_detail_screen.dart';
import 'package:expense_splitter/views/add_trip_screen.dart';
import 'package:intl/intl.dart';

class TripListScreen extends StatefulWidget {
  @override
  _TripListScreenState createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  final TripController _tripController = TripController();
  List<Trip> _trips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
    });
    final trips = await _tripController.getAllTrips();
    setState(() {
      _trips = trips;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('My Trips'),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _trips.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  itemCount: _trips.length,
                  itemBuilder: (context, index) {
                    final trip = _trips[index];
                    return _buildTripCard(trip);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTrip,
        child: Icon(Icons.add),
        backgroundColor: Colors.blueAccent,
        tooltip: 'Add Trip',
      ),
    );
  }

  Widget _buildTripCard(Trip trip) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          trip.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          '${trip.destination} • ${_formatDateRange(trip.startDate, trip.endDate)}',
          style: TextStyle(color: Colors.grey[700]),
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.grey[700]),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TripDetailScreen(tripId: trip.id!),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.travel_explore, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No trips yet!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Start by adding your first trip using the "+" button below.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    return '${formatter.format(start)} - ${formatter.format(end)}';
  }

  Future<void> _navigateToAddTrip() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTripScreen()),
    );
    _loadTrips();
  }
}
