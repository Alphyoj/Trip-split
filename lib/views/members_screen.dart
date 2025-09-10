import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:expense_splitter/controllers/member_controller.dart';
import 'package:expense_splitter/models/member.dart';
import 'package:expense_splitter/views/add_edit_member_screen.dart';
import 'package:expense_splitter/widgets/swipeable_tile.dart';

class MembersScreen extends StatefulWidget {
  final int tripId;

  MembersScreen({required this.tripId});

  @override
  _MembersScreenState createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final MemberController _memberController = MemberController();
  List<Member> _members = [];

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final members = await _memberController.getMembersByTrip(widget.tripId);
    setState(() {
      _members = members;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: _members.isEmpty
          ? Center(
              child: Text(
                'No members yet. Add your first member!',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 12),
              itemCount: _members.length,
              itemBuilder: (context, index) {
                final member = _members[index];
                return _buildMemberCard(member);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditMemberScreen(
                tripId: widget.tripId,
              ),
            ),
          );
          _loadMembers();
        },
        child: Icon(Icons.person_add),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  Widget _buildMemberCard(Member member) {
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
                builder: (context) => AddEditMemberScreen(
                  tripId: widget.tripId,
                  member: member,
                ),
              ),
            );
            _loadMembers();
          },
        ),
        SwipeAction(
          icon: Icons.delete,
          color: Colors.red,
          label: 'Delete',
          onTap: () async {
            bool confirm = await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Delete Member'),
                content: Text('Are you sure you want to delete this member?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              await _memberController.deleteMember(member.id!);
              _loadMembers();
            }
          },
        ),
      ],
      child: Card(
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 3,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
            
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.blueAccent.withOpacity(0.2),
                backgroundImage: member.photoPath != null && member.photoPath!.isNotEmpty
                    ? FileImage(File(member.photoPath!))
                    : null,
                child: member.photoPath == null || member.photoPath!.isEmpty
                    ? Icon(Icons.person, size: 28, color: Colors.blueAccent)
                    : null,
              ),
              SizedBox(width: 16),
             
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      member.contact,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
             
              Icon(Icons.more_vert, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
