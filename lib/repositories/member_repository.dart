import 'package:expense_splitter/database_helper.dart';
import 'package:expense_splitter/models/member.dart';

class MemberRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  Future<int> insertMember(Member member) async {
    return await _databaseHelper.insert('members', member.toMap());
  }

  Future<List<Member>> getMembersByTrip(int tripId) async {
    final List<Map<String, dynamic>> maps = await _databaseHelper.query(
      'members',
      where: 'trip_id = ?',
      whereArgs: [tripId], columns: [],
    );
    return List.generate(maps.length, (i) {
      return Member.fromMap(maps[i]);
    });
  }

  Future<Member?> getMember(int id) async {
    final List<Map<String, dynamic>> maps = await _databaseHelper.query(
      'members',
      where: 'id = ?',
      whereArgs: [id], columns: [],
    );
    if (maps.isNotEmpty) {
      return Member.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateMember(Member member) async {
    return await _databaseHelper.update(
      'members',
      member.toMap(),
      where: 'id = ?',
      whereArgs: [member.id],
    );
  }

  Future<int> deleteMember(int id) async {
    return await _databaseHelper.delete(
      'members',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}