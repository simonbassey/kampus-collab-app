import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student_profile_controller.dart';
import '../../models/faculty_model.dart';
import '../../models/institution_model.dart';
import '../../models/program_model.dart';
import '../../models/student_profile_model.dart';
import '../../services/academic_service.dart';

typedef StudentDetailsSaver =
    Future<bool> Function({
      required int institutionId,
      required int departmentOrProgramId,
      required int facultyOrDisciplineId,
      required int yearOfStudy,
      required String institutionName,
      required String facultyName,
      required String departmentOrProgramName,
    });

class EditStudentDetailsPage extends StatefulWidget {
  const EditStudentDetailsPage({
    super.key,
    this.academicDataSource,
    this.initialProfile,
    this.saveDetails,
  });

  final AcademicCatalogDataSource? academicDataSource;
  final StudentProfileModel? initialProfile;
  final StudentDetailsSaver? saveDetails;

  @override
  State<EditStudentDetailsPage> createState() => _EditStudentDetailsPageState();
}

class _EditStudentDetailsPageState extends State<EditStudentDetailsPage> {
  late final AcademicCatalogDataSource _academic;
  List<InstitutionModel> _institutions = [];
  List<FacultyModel> _faculties = [];
  List<ProgramModel> _programs = [];
  InstitutionModel? _institution;
  FacultyModel? _faculty;
  ProgramModel? _program;
  int _year = 1;
  bool _loading = true;
  bool _saving = false;
  bool _loadingFaculties = false;
  bool _loadingPrograms = false;
  String? _institutionError;
  String? _facultyError;
  String? _programError;
  int _facultyRequestId = 0;
  int _programRequestId = 0;

  @override
  void initState() {
    super.initState();
    _academic = widget.academicDataSource ?? AcademicService();
    _loadInstitutions();
  }

  StudentProfileModel? get _currentProfile =>
      widget.initialProfile ??
      Get.find<StudentProfileController>().studentProfile.value;

  Future<void> _loadInstitutions() async {
    setState(() {
      _loading = true;
      _institutionError = null;
    });
    try {
      final items = await _academic.getInstitutions();
      if (!mounted) return;
      final profile = _currentProfile;
      final currentId =
          profile?.academicDetails?.institutionId ?? profile?.institutionId;
      setState(() {
        _institutions = items;
        _institution = items.where((e) => e.id == currentId).firstOrNull;
        _loading = false;
      });
      if (_institution != null) await _loadFaculties(_institution!);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _institutionError = _readableError(e);
      });
    }
  }

  Future<void> _loadFaculties(InstitutionModel institution) async {
    final requestId = ++_facultyRequestId;
    ++_programRequestId;
    setState(() {
      _loadingFaculties = true;
      _loadingPrograms = false;
      _facultyError = null;
      _faculties = [];
      _programs = [];
      _faculty = null;
      _program = null;
    });
    try {
      final items = await _academic.getFacultiesByInstitution(institution.id);
      if (requestId != _facultyRequestId) return;
      final currentProfile = _currentProfile;
      final currentAcademic = currentProfile?.academicDetails;
      final currentInstitutionId =
          currentAcademic?.institutionId ?? currentProfile?.institutionId;
      final currentFacultyId =
          currentInstitutionId == institution.id
              ? currentAcademic?.facultyOrDisciplineId ??
                  currentProfile?.facultyId
              : null;
      if (!mounted || requestId != _facultyRequestId) return;
      setState(() {
        _faculties = items;
        _faculty = items.where((e) => e.id == currentFacultyId).firstOrNull;
        _loadingFaculties = false;
        if (items.isEmpty)
          _facultyError = 'No faculties are available for this institution.';
        _year =
            currentAcademic?.yearOfStudy ?? currentProfile?.yearOfStudy ?? 1;
      });
      if (_faculty != null) await _loadPrograms(institution.id, _faculty!);
    } catch (e) {
      if (!mounted || requestId != _facultyRequestId) return;
      setState(() {
        _loadingFaculties = false;
        _facultyError = _readableError(e);
      });
    }
  }

  Future<void> _loadPrograms(int institutionId, FacultyModel faculty) async {
    final requestId = ++_programRequestId;
    setState(() {
      _loadingPrograms = true;
      _programError = null;
      _programs = [];
      _program = null;
    });
    try {
      final items = await _academic.getProgramsByInstitutionAndFaculty(
        institutionId,
        faculty.id,
      );
      if (requestId != _programRequestId) return;
      final currentProfile = _currentProfile;
      final currentAcademic = currentProfile?.academicDetails;
      final currentId =
          currentAcademic?.institutionId == institutionId &&
                  currentAcademic?.facultyOrDisciplineId == faculty.id
              ? currentAcademic?.departmentOrProgramId ??
                  currentProfile?.departmentOrProgramId
              : null;
      if (!mounted || requestId != _programRequestId) return;
      setState(() {
        _programs = items;
        _program = items.where((e) => e.id == currentId).firstOrNull;
        _loadingPrograms = false;
        if (items.isEmpty)
          _programError = 'No programs are available for this faculty.';
      });
    } catch (e) {
      if (!mounted || requestId != _programRequestId) return;
      setState(() {
        _loadingPrograms = false;
        _programError = _readableError(e);
      });
    }
  }

  String _readableError(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  Future<void> _save() async {
    if (_institution == null || _faculty == null || _program == null) {
      Get.snackbar(
        'Missing details',
        'Choose your institution, faculty, and program.',
      );
      return;
    }
    setState(() => _saving = true);
    final save =
        widget.saveDetails ??
        Get.find<StudentProfileController>().updateAcademicDetails;
    final success = await save(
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
      final error =
          widget.saveDetails == null
              ? Get.find<StudentProfileController>().error.value
              : 'Could not save student details. Please try again.';
      Get.snackbar('Update failed', error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_loading && !_saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Student details')),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_institutionError != null)
                    _message(_institutionError!, retry: _loadInstitutions),
                  if (_institutions.isEmpty && _institutionError == null)
                    _message(
                      'No institutions found.',
                      retry: _loadInstitutions,
                    ),
                  DropdownButtonFormField<InstitutionModel>(
                    value: _institution,
                    decoration: const InputDecoration(labelText: 'Institution'),
                    items:
                        _institutions
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.displayName),
                              ),
                            )
                            .toList(),
                    onChanged:
                        !enabled || _institutions.isEmpty
                            ? null
                            : (value) async {
                              if (value == null) return;
                              setState(() {
                                _institution = value;
                                _faculty = null;
                                _program = null;
                                _faculties = [];
                                _programs = [];
                                _facultyError = null;
                                _programError = null;
                              });
                              await _loadFaculties(value);
                            },
                  ),
                  if (_institution == null)
                    _fieldHint('Select an institution first.'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<FacultyModel>(
                    value: _faculty,
                    decoration: const InputDecoration(labelText: 'Faculty'),
                    items:
                        _faculties
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.name),
                              ),
                            )
                            .toList(),
                    onChanged:
                        !enabled || _institution == null || _faculties.isEmpty
                            ? null
                            : (value) async {
                              if (value == null || _institution == null) return;
                              setState(() {
                                _faculty = value;
                                _program = null;
                                _programs = [];
                                _programError = null;
                              });
                              await _loadPrograms(_institution!.id, value);
                            },
                  ),
                  if (_loadingFaculties) const LinearProgressIndicator(),
                  if (_facultyError != null)
                    _message(
                      _facultyError!,
                      retry:
                          _institution == null
                              ? null
                              : () => _loadFaculties(_institution!),
                    ),
                  if (_institution != null &&
                      _faculty == null &&
                      !_loadingFaculties &&
                      _facultyError == null)
                    _fieldHint('Select a faculty first.'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ProgramModel>(
                    value: _program,
                    decoration: const InputDecoration(
                      labelText: 'Program / Department',
                    ),
                    items:
                        _programs
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.name),
                              ),
                            )
                            .toList(),
                    onChanged:
                        enabled && _faculty != null && _programs.isNotEmpty
                            ? (value) => setState(() => _program = value)
                            : null,
                  ),
                  if (_loadingPrograms) const LinearProgressIndicator(),
                  if (_programError != null)
                    _message(
                      _programError!,
                      retry:
                          _institution == null || _faculty == null
                              ? null
                              : () =>
                                  _loadPrograms(_institution!.id, _faculty!),
                    ),
                  if (_faculty != null &&
                      _programs.isEmpty &&
                      !_loadingPrograms &&
                      _programError == null)
                    _message('No departments are available for this faculty.'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _year,
                    decoration: const InputDecoration(
                      labelText: 'Year of study',
                    ),
                    items:
                        List.generate(10, (i) => i + 1)
                            .map(
                              (e) =>
                                  DropdownMenuItem(value: e, child: Text('$e')),
                            )
                            .toList(),
                    onChanged:
                        enabled
                            ? (value) => setState(() => _year = value ?? 1)
                            : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: enabled ? _save : null,
                    child: Text(_saving ? 'Saving…' : 'Save student details'),
                  ),
                ],
              ),
    );
  }

  Widget _message(String message, {VoidCallback? retry}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('Retry')),
      ],
    ),
  );

  Widget _fieldHint(String message) => Padding(
    padding: const EdgeInsets.only(left: 12, top: 4),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
    ),
  );
}
