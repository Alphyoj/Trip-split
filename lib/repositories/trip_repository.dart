import 'package:expense_splitter/database_helper.dart';
import 'package:expense_splitter/models/trip.dart';

class TripRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insertTrip(Trip trip) async {
    try {
      return await _databaseHelper.insert('trips', trip.toMap());
    } catch (e) {
      print('Error inserting trip: $e');
      rethrow;
    }
  }

  Future<List<Trip>> getAllTrips() async {
    try {
      final List<Map<String, dynamic>> maps = await _databaseHelper.query('trips', columns: []);
      return List.generate(maps.length, (i) {
        return Trip.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting trips: $e');
      return [];
    }
  }

  Future<Trip?> getTrip(int id) async {
    try {
      final List<Map<String, dynamic>> maps = await _databaseHelper.query(
        'trips',
        where: 'id = ?',
        whereArgs: [id], columns: [],
      );
      if (maps.isNotEmpty) {
        return Trip.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting trip: $e');
      return null;
    }
  }

  Future<int> updateTrip(Trip trip) async {
    try {
      return await _databaseHelper.update(
        'trips',
        trip.toMap(),
        where: 'id = ?',
        whereArgs: [trip.id],
      );
    } catch (e) {
      print('Error updating trip: $e');
      rethrow;
    }
  }

  Future<int> deleteTrip(int id) async {
    try {
      return await _databaseHelper.delete(
        'trips',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting trip: $e');
      rethrow;
    }
  }
}