import 'package:flutter/material.dart';
import 'package:expense_splitter/views/trip_list_screen.dart';

void main() {
  runApp(ExpenseSplitterApp());
}

class ExpenseSplitterApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Splitter',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: TripListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}