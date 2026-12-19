import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student_profile_controller.dart';
import '../../models/faculty_model.dart';
import '../../models/institution_model.dart';
import '../../models/program_model.dart';
import '../../services/academic_service.dart';

class EditStudentDetailsPage extends StatefulWidget {
  const EditStudentDetailsPage({super.key});

  @override
  State<EditStudentDetailsPage> createState() => _EditStudentDetailsPageState();
}

class _EditStudentDetailsPageState extends State<EditStudentDetailsPage> {
  final _profile = Get.find<StudentProfileController>();
  final _academic = AcademicService();
  List<InstitutionModel> _institutions = [];
  List<FacultyModel> _faculties = [];
  List<ProgramModel> _programs = [];
  InstitutionModel? _institution;
  FacultyModel? _faculty;
  ProgramModel? _program;
  int _year = 1;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadInstitutions();
  }

  Future<void> _loadInstitutions() async {
    try {
      final items = await _academic.getInstitutions();
      final currentId = _profile.studentProfile.value?.academicDetails?.institutionId ??
          _profile.studentProfile.value?.institutionId;
      setState(() {
        _institutions = items;
        _institution = items.where((e) => e.id == currentId).firstOrNull;
        _loading = false;
      });
      if (_institution != null) await _loadFaculties(_institution!);
    } catch (e) {
      setState(() => _loading = false);
      Get.snackbar('Could not load institutions', '$e');
    }
  }

  Future<void> _loadFaculties(InstitutionModel institution) async {
    final items = await _academic.getFacultiesByInstitution(institution.id);
    final currentProfile = _profile.studentProfile.value;
    final currentAcademic = currentProfile?.academicDetails;
    final currentInstitutionId =
        currentAcademic?.institutionId ?? currentProfile?.institutionId;
    setState(() {
      _faculties = items;
      final currentFacultyId = currentInstitutionId == institution.id
          ? currentAcademic?.facultyOrDisciplineId ?? currentProfile?.facultyId
          : null;
      _faculty = items.where((e) => e.id == currentFacultyId).firstOrNull;
      _programs = [];
      _program = null;
      _year = currentAcademic?.yearOfStudy ??
          _profile.studentProfile.value?.yearOfStudy ?? 1;
    });
    if (_faculty != null) await _loadPrograms(institution.id, _faculty!);
  }

  Future<void> _loadPrograms(int institutionId, FacultyModel faculty) async {
    final items = await _academic.getProgramsByInstitutionAndFaculty(institutionId, faculty.id);
    final currentProfile = _profile.studentProfile.value;
    final currentAcademic = currentProfile?.academicDetails;
    final currentId = currentAcademic?.institutionId == institutionId
        ? currentAcademic?.departmentOrProgramId ?? currentProfile?.departmentOrProgramId
        : null;
    setState(() {
      _programs = items;
      _program = items.where((e) => e.id == currentId).firstOrNull;
    });
  }

  Future<void> _save() async {
    if (_institution == null || _faculty == null || _program == null) {
      Get.snackbar('Missing details', 'Choose your institution, faculty, and program.');
      return;
    }
    setState(() => _saving = true);
    final success = await _profile.updateAcademicDetails(
      institutionId: _institution!.id,
      departmentOrProgramId: _program!.id,
      facultyOrDisciplineId: _faculty!.id,
      yearOfStudy: _year,
      institutionName: _institution!.name,
      facultyName: _faculty!.name,
      departmentOrProgramName: _program!.name,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (success) {
      Get.back();
      Get.snackbar('Saved', 'Student details updated.');
    } else {
      Get.snackbar('Update failed', _profile.error.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_loading && !_saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Student details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(20), children: [
              DropdownButtonFormField<InstitutionModel>(
                value: _institution,
                decoration: const InputDecoration(labelText: 'Institution'),
                items: _institutions.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                onChanged: !enabled ? null : (value) async {
                  if (value == null) return;
                  setState(() { _institution = value; _faculty = null; _program = null; _faculties = []; _programs = []; });
                  await _loadFaculties(value);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<FacultyModel>(
                value: _faculty,
                decoration: const InputDecoration(labelText: 'Faculty'),
                items: _faculties.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                onChanged: !enabled ? null : (value) async {
                  if (value == null || _institution == null) return;
                  setState(() { _faculty = value; _program = null; _programs = []; });
                  await _loadPrograms(_institution!.id, value);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ProgramModel>(
                value: _program,
                decoration: const InputDecoration(labelText: 'Program / Department'),
                items: _programs.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                onChanged: enabled ? (value) => setState(() => _program = value) : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _year,
                decoration: const InputDecoration(labelText: 'Year of study'),
                items: List.generate(10, (i) => i + 1).map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
                onChanged: enabled ? (value) => setState(() => _year = value ?? 1) : null,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: enabled ? _save : null, child: Text(_saving ? 'Saving…' : 'Save student details')),
            ]),
    );
  }
}
