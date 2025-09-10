import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expense_splitter/controllers/trip_controller.dart';
import 'package:expense_splitter/models/trip.dart';

class AddTripScreen extends StatefulWidget {
  final Trip? trip;

  AddTripScreen({this.trip});

  @override
  _AddTripScreenState createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final TripController _tripController = TripController();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(Duration(days: 7));
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.trip != null) {
      _nameController.text = widget.trip!.name;
      _destinationController.text = widget.trip!.destination;
      _startDate = widget.trip!.startDate;
      _endDate = widget.trip!.endDate;
    }

    _startDateController.text = DateFormat('yyyy-MM-dd').format(_startDate);
    _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.trip == null ? 'Add Trip' : 'Edit Trip'),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildSectionCard(
                title: 'Trip Details',
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _nameController,
                      label: 'Trip Name',
                    ),
                    SizedBox(height: 12),
                    _buildTextField(
                      controller: _destinationController,
                      label: 'Destination',
                    ),
                    SizedBox(height: 12),
                    _buildDateField(
                      controller: _startDateController,
                      label: 'Start Date',
                      onTap: () => _selectDate(true),
                    ),
                    SizedBox(height: 12),
                    _buildDateField(
                      controller: _endDateController,
                      label: 'End Date',
                      onTap: () => _selectDate(false),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              _isSaving
                  ? Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveTrip,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.blueAccent,
                        ),
                        child: Text(
                          'Save Trip',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800]),
            ),
            SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter $label';
        return null;
      },
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        suffixIcon: Icon(Icons.calendar_today, color: Colors.blueAccent),
      ),
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          _startDateController.text = DateFormat('yyyy-MM-dd').format(picked);
          if (_endDate.isBefore(picked)) {
            _endDate = picked.add(Duration(days: 1));
            _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate);
          }
        } else {
          _endDate = picked;
          _endDateController.text = DateFormat('yyyy-MM-dd').format(picked);
        }
      });
    }
  }

  Future<void> _saveTrip() async {
    if (_formKey.currentState!.validate()) {
      if (_endDate.isBefore(_startDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('End date cannot be before start date')),
        );
        return;
      }

      setState(() {
        _isSaving = true;
      });

      try {
        final isUnique = await _tripController.isTripNameUnique(
          _nameController.text,
          excludeId: widget.trip?.id,
        );

        if (!isUnique) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('A trip with this name already exists')),
          );
          setState(() {
            _isSaving = false;
          });
          return;
        }

        final trip = Trip(
          id: widget.trip?.id,
          name: _nameController.text,
          destination: _destinationController.text,
          startDate: _startDate,
          endDate: _endDate,
        );

        if (widget.trip == null) {
          await _tripController.createTrip(trip);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Trip created successfully!')),
          );
        } else {
          await _tripController.updateTrip(trip);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Trip updated successfully!')),
          );
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving trip: $e')),
        );
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
