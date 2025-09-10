import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expense_splitter/controllers/expense_controller.dart';
import 'package:expense_splitter/controllers/member_controller.dart';
import 'package:expense_splitter/models/expense.dart';
import 'package:expense_splitter/models/member.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final int tripId;
  final List<Member> members;
  final Expense? expense;

  AddEditExpenseScreen({
    required this.tripId,
    required this.members,
    this.expense,
  });

  @override
  _AddEditExpenseScreenState createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final ExpenseController _expenseController = ExpenseController();
  final MemberController _memberController = MemberController();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String _category = 'Food';
  int? _paidBy;
  List<int> _splitBetween = [];
  DateTime _selectedDate = DateTime.now();
  List<Member> _members = [];

  @override
  void initState() {
    super.initState();
    _loadMembers();

    if (widget.expense != null) {
      _titleController.text = widget.expense!.title;
      _amountController.text = widget.expense!.amount.toString();
      _category = widget.expense!.category;
      _paidBy = widget.expense!.paidBy;
      _splitBetween = List.from(widget.expense!.splitBetween);
      _selectedDate = widget.expense!.date;
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
    } else {
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
    }
  }

  Future<void> _loadMembers() async {
    List<Member> members;
    if (widget.members.isEmpty) {
      members = await _memberController.getMembersByTrip(widget.tripId);
    } else {
      members = widget.members;
    }

    setState(() {
      _members = members;
      if (widget.expense == null && _members.isNotEmpty) {
        _splitBetween = _members.map((m) => m.id!).toList();
        _paidBy = _members.first.id;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add Expense' : 'Edit Expense'),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: _members.isEmpty
          ? _buildNoMembers()
          : Padding(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildSectionCard(
                      title: 'Expense Info',
                      child: Column(
                        children: [
                          _buildTextField(
                              controller: _titleController, label: 'Title'),
                          SizedBox(height: 12),
                          _buildTextField(
                            controller: _amountController,
                            label: 'Amount',
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            prefixText: '₹ ',
                          ),
                          SizedBox(height: 12),
                          _buildDropdown<String>(
                            value: _category,
                            label: 'Category',
                            items: ['Food', 'Travel', 'Stay', 'Misc'],
                            onChanged: (val) => setState(() {
                              _category = val!;
                            }),
                          ),
                          SizedBox(height: 12),
                          _buildDateField(),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Paid By',
                      child: _buildDropdown<int>(
                        value: _paidBy,
                        label: 'Select Member',
                        items: _members.map((m) => m.id!).toList(),
                        display: (id) =>
                            _members.firstWhere((m) => m.id == id).name,
                        onChanged: (val) => setState(() {
                          _paidBy = val;
                        }),
                      ),
                    ),
                    SizedBox(height: 16),
                    _buildSectionCard(
                      title: 'Split Between',
                      child: Column(
                        children: _members
                            .map(
                              (member) => CheckboxListTile(
                                value: _splitBetween.contains(member.id),
                                title: Text(member.name),
                                onChanged: (val) {
                                  setState(() {
                                    if (val == true) {
                                      _splitBetween.add(member.id!);
                                    } else {
                                      _splitBetween.remove(member.id);
                                    }
                                  });
                                },
                                activeColor: Colors.blueAccent,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveExpense,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        backgroundColor: Colors.blueAccent,
                      ),
                      child: Text(
                        'Save Expense',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNoMembers() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('No members found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text(
            'Please add members first before creating expenses',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Go Back'),
          ),
        ],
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
            Text(title,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800])),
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
    TextInputType? keyboardType,
    String? prefixText,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefixText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      keyboardType: keyboardType,
      validator: (val) {
        if (val == null || val.isEmpty) return 'Please enter $label';
        if (label == 'Amount' && double.tryParse(val) == null)
          return 'Enter a valid number';
        return null;
      },
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String label,
    required List<T> items,
    String Function(T)? display,
    required Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(display != null ? display(item) : item.toString()),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (val) {
        if (val == null) return 'Please select $label';
        return null;
      },
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _dateController,
      readOnly: true,
      decoration: InputDecoration(
        labelText: 'Date',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        suffixIcon: IconButton(
          icon: Icon(Icons.calendar_today),
          onPressed: _selectDate,
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      if (_splitBetween.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please select at least one person to split with')),
        );
        return;
      }

      try {
        final expense = Expense(
          id: widget.expense?.id,
          tripId: widget.tripId,
          title: _titleController.text,
          amount: double.parse(_amountController.text),
          category: _category,
          paidBy: _paidBy!,
          date: _selectedDate,
          splitBetween: _splitBetween,
        );

        if (widget.expense == null) {
          await _expenseController.addExpense(expense);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Expense added successfully!')));
        } else {
          await _expenseController.updateExpense(expense);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Expense updated successfully!')));
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error saving expense: $e')));
      }
    }
  }
}
