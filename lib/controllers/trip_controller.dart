import 'package:expense_splitter/models/trip.dart';
import 'package:expense_splitter/repositories/trip_repository.dart';

class TripController {
  final TripRepository _tripRepository = TripRepository();

  Future<int> createTrip(Trip trip) async {
    return await _tripRepository.insertTrip(trip);
  }

  Future<List<Trip>> getAllTrips() async {
    return await _tripRepository.getAllTrips();
  }

  Future<Trip?> getTrip(int id) async {
    return await _tripRepository.getTrip(id);
  }

  Future<int> updateTrip(Trip trip) async {
    return await _tripRepository.updateTrip(trip);
  }

  Future<int> deleteTrip(int id) async {
    return await _tripRepository.deleteTrip(id);
  }

  Future<List<Trip>> searchTrips(String query) async {
    final allTrips = await getAllTrips();
    if (query.isEmpty) return allTrips;
    
    return allTrips.where((trip) =>
      trip.name.toLowerCase().contains(query.toLowerCase()) ||
      trip.destination.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<Map<String, int>> getTripStatistics() async {
    final allTrips = await getAllTrips();
    int activeTrips = 0;
    int completedTrips = 0;
    final now = DateTime.now();
    
    for (var trip in allTrips) {
      if (trip.endDate.isBefore(now)) {
        completedTrips++;
      } else {
        activeTrips++;
      }
    }
    
    return {
      'total': allTrips.length,
      'active': activeTrips,
      'completed': completedTrips,
    };
  }

  Future<bool> validateTripDates(DateTime startDate, DateTime endDate) {
    return Future.value(endDate.isAfter(startDate));
  }

  Future<bool> isTripNameUnique(String name, {int? excludeId}) async {
    try {
      final allTrips = await getAllTrips();
      return !allTrips.any((trip) => 
        trip.name.toLowerCase() == name.toLowerCase() && 
        trip.id != excludeId
      );
    } catch (e) {
      return true;
    }
  }
}