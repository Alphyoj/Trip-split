import 'package:expense_splitter/models/member.dart';
import 'package:expense_splitter/repositories/member_repository.dart';

class MemberController {
  final MemberRepository _memberRepository = MemberRepository();

  Future<int> addMember(Member member) async {
    return await _memberRepository.insertMember(member);
  }

  Future<List<Member>> getMembersByTrip(int tripId) async {
    return await _memberRepository.getMembersByTrip(tripId);
  }

  Future<Member?> getMember(int id) async {
    return await _memberRepository.getMember(id);
  }

  Future<int> updateMember(Member member) async {
    return await _memberRepository.updateMember(member);
  }

  Future<int> deleteMember(int id) async {
    return await _memberRepository.deleteMember(id);
  }

  Future<Map<int, double>> getMemberExpenseSummary(int tripId) async {
    final members = await getMembersByTrip(tripId);
    final Map<int, double> summary = {};
    
    for (var member in members) {

      summary[member.id!] = 0.0;
    }
    
    return summary;
  }

  Future<bool> isMemberInTrip(int memberId, int tripId) async {
    final member = await getMember(memberId);
    return member != null && member.tripId == tripId;
  }

  Future<List<Member>> searchMembers(String query, int tripId) async {
    final allMembers = await getMembersByTrip(tripId);
    if (query.isEmpty) return allMembers;
    
    return allMembers.where((member) =>
      member.name.toLowerCase().contains(query.toLowerCase()) ||
      member.contact.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<Map<String, int>> getMemberStatistics(int tripId) async {
    final members = await getMembersByTrip(tripId);
    int withPhoto = 0;
    int withContact = 0;
    
    for (var member in members) {
      if (member.photoPath != null && member.photoPath!.isNotEmpty) {
        withPhoto++;
      }
      if (member.contact.isNotEmpty) {
        withContact++;
      }
    }
    
    return {
      'total': members.length,
      'withPhoto': withPhoto,
      'withContact': withContact,
    };
  }

  Future<void> batchAddMembers(List<Member> members) async {
    for (var member in members) {
      await addMember(member);
    }
  }

  Future<int> getMembersCount(int tripId) async {
    final members = await getMembersByTrip(tripId);
    return members.length;
  }

  Future<bool> validateMemberData(Member member) async {
    if (member.name.isEmpty) {
      return false;
    }
    
    final existingMembers = await getMembersByTrip(member.tripId);
    final duplicate = existingMembers.where((m) => 
      m.name.toLowerCase() == member.name.toLowerCase() && 
      m.id != member.id
    ).isNotEmpty;
    
    return !duplicate;
  }
}