import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/student_profile_controller.dart';
import '../../../models/person_recommendation_model.dart';
import '../../../services/student_profile_service.dart';
import '../../../widgets/safe_svg.dart';
import '../../profile/view_profile_page.dart';
import 'school_people_skeleton.dart';

class SchoolPeopleSection extends StatefulWidget {
  const SchoolPeopleSection({super.key});
  @override
  State<SchoolPeopleSection> createState() => _SchoolPeopleSectionState();
}

class _SchoolPeopleSectionState extends State<SchoolPeopleSection> {
  final _service = StudentProfileService();
  final List<PersonRecommendationModel> _people = [];
  final Set<String> _following = {};
  final Set<String> _followErrors = {};
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _loadError;
  int _page = 0;

  @override
  void initState() { super.initState(); _loadPage(0); }

  Future<void> _loadPage(int page) async {
    if (page == 0) { setState(() { _loading = true; _loadError = null; }); }
    else { setState(() => _loadingMore = true); }
    try {
      final result = await _service.getPeopleRecommendations(page: page);
      if (!mounted) return;
      setState(() {
        final ids = _people.map((p) => p.userId).toSet();
        for (final person in result.people) { if (ids.add(person.userId)) _people.add(person); }
        _page = page;
        _hasMore = result.hasMore;
        _loadError = null;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _loadingMore = false; _loadError = e.toString().replaceFirst('Exception: ', ''); });
    }
  }

  Future<void> _follow(PersonRecommendationModel person) async {
    if (!_following.add(person.userId)) return;
    setState(() { _followErrors.remove(person.userId); });
    final succeeded = await Get.find<StudentProfileController>().followUser(person.userId);
    if (!mounted) return;
    setState(() {
      _following.remove(person.userId);
      if (succeeded) { _people.removeWhere((p) => p.userId == person.userId); }
      else { _followErrors.add(person.userId); }
    });
    if (!succeeded) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not follow this person. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _people.isEmpty) return const SchoolPeopleSkeletonLoader();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Divider(color: Color(0xFFF0F0F0), height: 1),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), child: Row(children: [
          SafeSvg.asset('assets/icons/combo shape.svg', width: 20, height: 20,
            errorBuilder: (context) => const Icon(Icons.people, size: 20, color: Colors.black87)),
          const SizedBox(width: 8),
          const Expanded(child: Text('People You May Know', style: TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.w600, fontSize: 16, color: Colors.black87))),
          if (_hasMore && _people.isNotEmpty) TextButton(onPressed: _loadingMore ? null : () => _loadPage(_page + 1),
            child: _loadingMore ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('See more')),
        ])),
        if (_loadError != null && _people.isEmpty)
          _message(_loadError!, action: TextButton(onPressed: () => _loadPage(0), child: const Text('Retry')))
        else if (_people.isEmpty)
          _message('No recommendations available right now.')
        else ...[
          SizedBox(height: 380, child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 8), scrollDirection: Axis.horizontal,
            itemCount: _people.length, itemBuilder: (context, index) => _buildCard(_people[index]))),
          if (_loadError != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Text('Could not load more people. Try See more again.', style: TextStyle(color: Colors.red.shade700))),
        ],
        const SizedBox(height: 18), const Divider(color: Color(0xFFF0F0F0), height: 1),
      ]),
    );
  }

  Widget _message(String message, {Widget? action}) => Padding(
    padding: const EdgeInsets.all(24), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(message), if (action != null) action])),
  );

  Widget _buildCard(PersonRecommendationModel person) {
    final photo = person.profilePhotoUrl ?? '';
    return Container(width: 280, margin: const EdgeInsets.symmetric(horizontal: 8), decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: Colors.black), clipBehavior: Clip.antiAlias,
      child: Stack(fit: StackFit.expand, children: [
        if (photo.isNotEmpty) Image.network(photo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _photoPlaceholder()) else _photoPlaceholder(),
        Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: .2), Colors.black.withValues(alpha: .65)]))),
        Positioned(left: 16, right: 16, bottom: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViewProfilePage(userId: person.userId, userName: person.displayName, userAvatar: photo, isCurrentUser: false))),
            child: Text(person.displayName, style: const TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.w500, fontSize: 18, color: Colors.white))),
          if (person.username.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text('@${person.username}', style: const TextStyle(color: Colors.white70))),
          if ((person.institutionName ?? person.institutionAcronym ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(person.institutionName ?? person.institutionAcronym!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.w500, fontSize: 15, color: Colors.white))),
          if (_followErrors.contains(person.userId)) const Padding(padding: EdgeInsets.only(top: 6), child: Text('Follow failed. Please try again.', style: TextStyle(color: Colors.white, fontSize: 12))),
          const SizedBox(height: 16), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _following.contains(person.userId) ? null : () => _follow(person),
            style: ElevatedButton.styleFrom(elevation: 0, foregroundColor: Colors.white, backgroundColor: const Color(0xFF5796FF), padding: const EdgeInsets.symmetric(vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50))),
            child: _following.contains(person.userId) ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Follow', style: TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.w600, fontSize: 16)))),
        ])),
      ]));
  }

  Widget _photoPlaceholder() => Container(color: const Color(0xFFEEF5FF), child: const Center(child: Icon(Icons.person, size: 80, color: Color(0xFF5796FF))));
}
