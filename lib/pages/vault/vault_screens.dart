import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/student_profile_controller.dart';
import '../../controllers/vault_controller.dart';
import '../../models/faculty_model.dart';
import '../../models/institution_model.dart';
import '../../models/program_model.dart';
import '../../models/student_profile_model.dart';
import '../../models/vault_resource_model.dart';
import '../../services/academic_service.dart';
import '../../widgets/custom_bottom_navbar.dart';

class VaultColors {
  static const blue700 = Color(0xFF3E6BB5);
  static const blue500 = Color(0xFF5796FF);
  static const blue50 = Color(0xFFEEF5FF);
  static const screen = Color(0xFFF9FAFB);
  static const screenLight = Color(0xFFF9FAFB);
  static const card = Colors.white;
  static const text = Color(0xFF333333);
  static const border = Color(0xFFE8E8E8);
  static const neutral800 = Color(0xFF606060);
  static const neutral700 = Color(0xFF777777);
}

Widget vaultBottomNavigation() => CustomBottomNavBar(
  currentIndex: 3,
  onTap: (index) {
    switch (index) {
      case 0:
        Get.offNamed('/feed');
      case 1:
        Get.offNamed('/inbox');
      case 3:
        Get.offNamed('/vault');
      case 4:
        Get.offNamed('/chat_ai');
    }
  },
);

class VaultPdfIcon extends StatelessWidget {
  final double size;

  const VaultPdfIcon({super.key, this.size = 50});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _VaultPdfIconPainter()),
    );
  }
}

class _VaultPdfIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 50;
    canvas.scale(scale);

    final documentPaint =
        Paint()
          ..color = const Color(0xFF5796FF)
          ..style = PaintingStyle.fill;
    final document =
        Path()
          ..moveTo(10, 1)
          ..lineTo(31, 1)
          ..lineTo(40, 10)
          ..lineTo(40, 49)
          ..lineTo(10, 49)
          ..close();
    canvas.drawPath(document, documentPaint);

    final foldPaint =
        Paint()
          ..color = const Color(0xFFEEF5FF)
          ..style = PaintingStyle.fill;
    final fold =
        Path()
          ..moveTo(31, 1)
          ..lineTo(40, 10)
          ..lineTo(31, 10)
          ..close();
    canvas.drawPath(fold, foldPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'PDF',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset((50 - textPainter.width) / 2, 23));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VaultEntryScreen extends StatelessWidget {
  const VaultEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screen,
      bottomNavigationBar: vaultBottomNavigation(),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 75, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome to you vault',
                      style: TextStyle(
                        color: VaultColors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 24 / 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Access books and past questions in your school',
                      style: TextStyle(
                        color: VaultColors.neutral800,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 22 / 14,
                      ),
                    ),
                    const SizedBox(height: 42),
                    _EntryChoice(
                      label: 'Books',
                      onTap: () => Get.toNamed('/vault/books'),
                    ),
                    const SizedBox(height: 20),
                    _EntryChoice(
                      label: 'Past questions',
                      onTap: () => Get.toNamed('/vault/levels'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryChoice extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _EntryChoice({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          foregroundColor: VaultColors.blue500,
          side: const BorderSide(color: VaultColors.blue500, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: VaultColors.blue500,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 24 / 16,
          ),
        ),
      ),
    );
  }
}

class VaultLevelScreen extends StatefulWidget {
  const VaultLevelScreen({
    super.key,
    this.academicCatalog,
    this.initialProfile,
  });

  static const levels = <String>[
    '100 Level',
    '200 Level',
    '300 Level',
    '400 Level',
  ];
  static const semesters = <String>['1st semester', '2nd semester'];

  final AcademicCatalogDataSource? academicCatalog;
  final StudentProfileModel? initialProfile;

  @override
  State<VaultLevelScreen> createState() => _VaultLevelScreenState();
}

class _VaultLevelScreenState extends State<VaultLevelScreen> {
  late final AcademicCatalogDataSource _academicCatalog;
  StudentProfileController? _profileController;
  Worker? _profileWorker;
  List<ProgramModel> _programs = const [];
  InstitutionModel? _institution;
  ProgramModel? _selectedProgram;
  final Map<String, String> _semestersByLevel = {
    for (final level in VaultLevelScreen.levels)
      level: VaultLevelScreen.semesters.first,
  };
  bool _isLoading = true;
  String? _error;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _academicCatalog = widget.academicCatalog ?? AcademicService();
    if (widget.initialProfile == null &&
        Get.isRegistered<StudentProfileController>()) {
      _profileController = Get.find<StudentProfileController>();
      _profileWorker = ever<StudentProfileModel?>(
        _profileController!.studentProfile,
        (profile) {
          if (profile != null) _loadCatalog(profile);
        },
      );
    }
    _loadCatalog(
      widget.initialProfile ?? _profileController?.studentProfile.value,
    );
  }

  @override
  void dispose() {
    _profileWorker?.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog([StudentProfileModel? profile]) async {
    final generation = ++_requestGeneration;
    final institutionId =
        profile?.academicDetails?.institutionId ?? profile?.institutionId;
    if (institutionId == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error =
            'Add your institution and program details to your profile to browse past questions.';
        _institution = null;
        _programs = const [];
        _selectedProgram = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final institutions = await _academicCatalog.getInstitutions();
      final institution =
          institutions.where((item) => item.id == institutionId).firstOrNull;
      if (institution == null) {
        throw StateError('Your institution is not available in the catalog.');
      }
      final faculties = await _academicCatalog.getFacultiesByInstitution(
        institution.id,
      );
      final programGroups = await Future.wait(
        faculties.map(
          (FacultyModel faculty) => _academicCatalog
              .getProgramsByInstitutionAndFaculty(institution.id, faculty.id),
        ),
      );
      if (!mounted || generation != _requestGeneration) return;
      final programs =
          programGroups
              .expand((items) => items)
              .where((program) => program.isActive)
              .toList()
            ..sort(
              (left, right) =>
                  left.name.toLowerCase().compareTo(right.name.toLowerCase()),
            );
      final selectedProgramId =
          profile?.academicDetails?.departmentOrProgramId ??
          profile?.departmentOrProgramId;
      setState(() {
        _institution = institution;
        _programs = programs;
        _selectedProgram =
            programs.where((item) => item.id == selectedProgramId).firstOrNull;
        _error =
            programs.isEmpty
                ? 'No departments are available in this institution.'
                : null;
        _isLoading = false;
      });
    } catch (exception) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _isLoading = false;
        _error = exception.toString().replaceFirst('Bad state: ', '');
      });
    }
  }

  void _selectSemester(String level, String semester) {
    setState(() => _semestersByLevel[level] = semester);
  }

  String get _institutionLabel =>
      _institution?.acronym?.trim().isNotEmpty == true
          ? _institution!.acronym!.trim()
          : _institution?.name ?? 'Institution';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screen,
      bottomNavigationBar: vaultBottomNavigation(),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            _SchoolHeader(
              institutionName: _institutionLabel,
              institutionFullName: _institution?.name ?? _institutionLabel,
              programs: _programs,
              selectedProgram: _selectedProgram,
              isLoading: _isLoading,
              onProgramSelected: (program) {
                setState(() => _selectedProgram = program);
              },
            ),
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? _VaultLoadError(
                        message: _error!,
                        onRetry:
                            () => _loadCatalog(
                              widget.initialProfile ??
                                  _profileController?.studentProfile.value,
                            ),
                      )
                      : _selectedProgram == null
                      ? const SizedBox.expand()
                      : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(17, 34, 17, 24),
                        itemCount: VaultLevelScreen.levels.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final level = VaultLevelScreen.levels[index];
                          final semester = _semestersByLevel[level]!;
                          return InkWell(
                            onTap:
                                () => Get.toNamed(
                                  '/vault/courses',
                                  arguments: {
                                    'programmeId': _selectedProgram!.id,
                                    'programName': _selectedProgram!.name,
                                    'institutionName': _institutionLabel,
                                    'level': level,
                                    'semester': semester,
                                  },
                                ),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 60,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: VaultColors.card,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: VaultColors.border),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    level,
                                    style: const TextStyle(
                                      color: VaultColors.text,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      height: 24 / 16,
                                    ),
                                  ),
                                  const Spacer(),
                                  _SemesterSelector(
                                    value: semester,
                                    onSelected:
                                        (value) =>
                                            _selectSemester(level, value),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SchoolHeader extends StatelessWidget {
  const _SchoolHeader({
    required this.institutionName,
    required this.institutionFullName,
    required this.programs,
    required this.selectedProgram,
    required this.isLoading,
    required this.onProgramSelected,
  });

  final String institutionName;
  final String institutionFullName;
  final List<ProgramModel> programs;
  final ProgramModel? selectedProgram;
  final bool isLoading;
  final ValueChanged<ProgramModel> onProgramSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      width: double.infinity,
      color: VaultColors.blue700,
      padding: const EdgeInsets.fromLTRB(17, 12, 17, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 1),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/university_icon.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  institutionName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 24 / 16,
                  ),
                ),
              ),
              IconButton(
                key: const Key('vault-search-past-questions'),
                tooltip: 'Search past questions',
                onPressed: () => Get.toNamed('/vault/search-past-questions'),
                icon: const Icon(
                  Icons.search_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white,
                  size: 20,
                ),
                onSelected: (value) {
                  if (value == 'Downloads') {
                    Get.toNamed(
                      '/vault/downloads',
                      arguments: {
                        'department':
                            selectedProgram?.name ?? 'Select department',
                      },
                    );
                  } else if (value == 'Add past questions') {
                    Get.toNamed(
                      '/vault/add-past-question',
                      arguments: {
                        'schoolName': institutionFullName,
                        'department': selectedProgram?.name ?? '',
                      },
                    );
                  } else {
                    Get.snackbar(
                      value,
                      'This Vault action is not implemented yet.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                },
                itemBuilder:
                    (context) => const [
                      PopupMenuItem(
                        value: 'Downloads',
                        child: Text('Downloads'),
                      ),
                      PopupMenuItem(
                        value: 'Add past questions',
                        child: Text('Add past questions'),
                      ),
                    ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          PopupMenuButton<int>(
            offset: const Offset(0, 32),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            enabled: !isLoading && programs.isNotEmpty,
            onSelected: (programId) {
              final program = programs.firstWhere(
                (item) => item.id == programId,
              );
              onProgramSelected(program);
            },
            itemBuilder:
                (context) =>
                    programs
                        .map(
                          (program) => PopupMenuItem(
                            value: program.id,
                            child: Text(
                              program.name,
                              style: const TextStyle(
                                color: Color(0xFF333333),
                                fontSize: 16,
                              ),
                            ),
                          ),
                        )
                        .toList(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    selectedProgram?.name ?? 'Select department',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 24 / 16,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SemesterSelector extends StatelessWidget {
  const _SemesterSelector({required this.value, required this.onSelected});

  final String value;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        onSelected: onSelected,
        itemBuilder:
            (context) =>
                VaultLevelScreen.semesters
                    .map(
                      (semester) =>
                          PopupMenuItem(value: semester, child: Text(semester)),
                    )
                    .toList(),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: VaultColors.neutral800,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 24 / 14,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: VaultColors.neutral800,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VaultCourseOption {
  const _VaultCourseOption({required this.title, this.code});

  final String title;
  final String? code;

  String get label => code ?? title;

  Map<String, String?> toRouteArgument() => {'title': title, 'code': code};

  static List<_VaultCourseOption> fromRouteArgument(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map(
          (item) => _VaultCourseOption(
            title: item['title'] is String ? item['title'] as String : '',
            code: item['code'] is String ? item['code'] as String : null,
          ),
        )
        .where((item) => item.title.isNotEmpty || item.code != null)
        .toList(growable: false);
  }
}

class VaultCourseScreen extends StatefulWidget {
  const VaultCourseScreen({super.key});

  @override
  State<VaultCourseScreen> createState() => _VaultCourseScreenState();
}

class _VaultCourseScreenState extends State<VaultCourseScreen> {
  late final VaultController controller;
  late final int? programmeId;
  late final String programName;
  late final String institutionName;
  late String selectedLevel;
  late String selectedSemester;

  @override
  void initState() {
    super.initState();
    controller = Get.find<VaultController>();
    final arguments = Get.arguments;
    programmeId =
        arguments is Map && arguments['programmeId'] is int
            ? arguments['programmeId'] as int
            : null;
    programName =
        arguments is Map && arguments['programName'] is String
            ? arguments['programName'] as String
            : 'Past questions';
    institutionName =
        arguments is Map && arguments['institutionName'] is String
            ? arguments['institutionName'] as String
            : 'Institution';
    selectedLevel =
        arguments is Map && arguments['level'] is String
            ? arguments['level'] as String
            : VaultLevelScreen.levels.first;
    selectedSemester =
        arguments is Map && arguments['semester'] is String
            ? arguments['semester'] as String
            : VaultLevelScreen.semesters.first;
    if (programmeId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.loadResources(programmeId: programmeId);
      });
    }
  }

  void _selectLevel(String level) => setState(() => selectedLevel = level);

  void _selectSemester(String semester) =>
      setState(() => selectedSemester = semester);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screen,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            _CourseHeader(
              programName: programName,
              selectedLevel: selectedLevel,
              selectedSemester: selectedSemester,
              onLevelSelected: _selectLevel,
              onSemesterSelected: _selectSemester,
            ),
            Expanded(
              child:
                  programmeId == null
                      ? const Center(
                        child: Text(
                          'Select a department before browsing courses.',
                          textAlign: TextAlign.center,
                        ),
                      )
                      : Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Text(
                              'Courses are shown for this program. Vault does not currently filter by level or semester.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: VaultColors.neutral800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Obx(() {
                              final courses = <String, _VaultCourseOption>{};
                              for (final resource in controller.resources) {
                                if (!resource.isQuestionPaper) continue;
                                final code = resource.courseCode?.trim();
                                final courseCode =
                                    code?.isNotEmpty == true ? code : null;
                                final title =
                                    resource.courseTitle?.trim().isNotEmpty ==
                                            true
                                        ? resource.courseTitle!.trim()
                                        : resource.title;
                                final option = _VaultCourseOption(
                                  title: title,
                                  code: courseCode,
                                );
                                courses.putIfAbsent(option.label, () => option);
                              }
                              if (controller.isLoading.value &&
                                  courses.isEmpty) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              if (controller.error.value.isNotEmpty &&
                                  courses.isEmpty) {
                                return _VaultLoadError(
                                  message: controller.error.value,
                                  onRetry:
                                      () => controller.loadResources(
                                        programmeId: programmeId,
                                      ),
                                );
                              }
                              if (courses.isEmpty &&
                                  !controller.hasMore.value) {
                                return const Center(
                                  child: Text(
                                    'No courses available',
                                    style: TextStyle(
                                      color: VaultColors.neutral800,
                                    ),
                                  ),
                                );
                              }
                              final entries = courses.values.toList();
                              return NotificationListener<ScrollNotification>(
                                onNotification: (notification) {
                                  if (notification.metrics.extentAfter < 160) {
                                    controller.loadMore();
                                  }
                                  return false;
                                },
                                child: ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    17,
                                    20,
                                    17,
                                    24,
                                  ),
                                  itemCount:
                                      entries.length +
                                      ((controller.hasMore.value ||
                                              controller.isLoadingMore.value ||
                                              controller
                                                      .error
                                                      .value
                                                      .isNotEmpty &&
                                                  entries.isNotEmpty)
                                          ? 1
                                          : 0),
                                  separatorBuilder:
                                      (_, __) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    if (index >= entries.length) {
                                      return _VaultPageFooter(
                                        isLoading:
                                            controller.isLoadingMore.value,
                                        error: controller.error.value,
                                        onLoadMore: controller.loadMore,
                                      );
                                    }
                                    final course = entries[index];
                                    return InkWell(
                                      onTap:
                                          course.code == null
                                              ? null
                                              : () => Get.toNamed(
                                                '/vault/past-questions',
                                                arguments: {
                                                  'programmeId': programmeId,
                                                  'institutionName':
                                                      institutionName,
                                                  'programName': programName,
                                                  'level': selectedLevel,
                                                  'semester': selectedSemester,
                                                  'courseCode': course.code,
                                                  'courseOptions':
                                                      entries
                                                          .map(
                                                            (item) =>
                                                                item.toRouteArgument(),
                                                          )
                                                          .toList(),
                                                },
                                              ),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        height: 70,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: VaultColors.card,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: VaultColors.border,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.04,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              course.label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: VaultColors.text,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                height: 24 / 16,
                                              ),
                                            ),
                                            Text(
                                              course.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: VaultColors.neutral800,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                                height: 22 / 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({
    required this.programName,
    required this.selectedLevel,
    required this.selectedSemester,
    required this.onLevelSelected,
    required this.onSemesterSelected,
  });

  final String programName;
  final String selectedLevel;
  final String selectedSemester;
  final ValueChanged<String> onLevelSelected;
  final ValueChanged<String> onSemesterSelected;

  Widget _selector({
    required String value,
    required List<String> options,
    required ValueChanged<String> onSelected,
  }) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      onSelected: onSelected,
      itemBuilder:
          (context) =>
              options
                  .map(
                    (option) =>
                        PopupMenuItem(value: option, child: Text(option)),
                  )
                  .toList(),
      child: SizedBox(
        width: 140,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 24 / 14,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 129,
      width: double.infinity,
      color: VaultColors.blue700,
      padding: const EdgeInsets.fromLTRB(17, 55, 17, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: VaultColors.blue50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: VaultColors.blue500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  programName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 24 / 16,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _selector(
                      value: selectedLevel,
                      options: VaultLevelScreen.levels,
                      onSelected: onLevelSelected,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: _selector(
                        value: selectedSemester,
                        options: VaultLevelScreen.semesters,
                        onSelected: onSemesterSelected,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VaultPastQuestionsScreen extends StatefulWidget {
  const VaultPastQuestionsScreen({super.key});

  @override
  State<VaultPastQuestionsScreen> createState() =>
      _VaultPastQuestionsScreenState();
}

class _VaultPastQuestionsScreenState extends State<VaultPastQuestionsScreen> {
  late final VaultController controller;
  late final int? programmeId;
  late final String? programName;
  late final String? courseCode;
  late final String? level;
  late final String? semester;
  late final List<_VaultCourseOption> courseOptions;
  int? selectedYear;
  String? selectedCourseCode;

  @override
  void initState() {
    super.initState();
    controller = Get.find<VaultController>();
    final arguments = Get.arguments;
    programmeId =
        arguments is Map && arguments['programmeId'] is int
            ? arguments['programmeId'] as int
            : null;
    programName =
        arguments is Map && arguments['programName'] is String
            ? arguments['programName'] as String
            : null;
    courseCode =
        arguments is Map && arguments['courseCode'] is String
            ? arguments['courseCode'] as String
            : null;
    level =
        arguments is Map && arguments['level'] is String
            ? arguments['level'] as String
            : null;
    semester =
        arguments is Map && arguments['semester'] is String
            ? arguments['semester'] as String
            : null;
    selectedCourseCode = courseCode;
    courseOptions = _VaultCourseOption.fromRouteArgument(
      arguments is Map ? arguments['courseOptions'] : null,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && programmeId != null) {
        controller.loadResources(
          programmeId: programmeId,
          courseCode: selectedCourseCode,
        );
      }
    });
  }

  void _selectCourse(String code) {
    setState(() {
      selectedCourseCode = code;
      selectedYear = null;
    });
    controller.loadResources(programmeId: programmeId, courseCode: code);
  }

  void _selectYear(int? year) {
    setState(() => selectedYear = year);
    controller.loadResources(
      programmeId: programmeId,
      courseCode: selectedCourseCode,
      examYear: year,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screen,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Obx(
              () => _PastQuestionsHeader(
                programName: programName ?? 'Past questions',
                courseOptions: courseOptions,
                selectedCourseCode: selectedCourseCode,
                years: controller.availableExamYears.toList(),
                selectedYear: selectedYear,
                count:
                    controller.resources
                        .where((resource) => resource.isQuestionPaper)
                        .length,
                onCourseSelected: _selectCourse,
                onYearSelected: _selectYear,
              ),
            ),
            if (programmeId == null)
              const Expanded(
                child: Center(
                  child: Text(
                    'Select a department before browsing past questions.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Expanded(
                child: Obx(() {
                  final papers =
                      controller.resources
                          .where((resource) => resource.isQuestionPaper)
                          .toList();
                  if (controller.isLoading.value && papers.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.error.value.isNotEmpty && papers.isEmpty) {
                    return _VaultLoadError(
                      message: controller.error.value,
                      onRetry:
                          () => controller.loadResources(
                            programmeId: programmeId,
                            courseCode: selectedCourseCode,
                            examYear: selectedYear,
                          ),
                    );
                  }
                  if (papers.isEmpty &&
                      !controller.hasMore.value &&
                      controller.error.value.isEmpty) {
                    return const Center(
                      child: Text(
                        'No past questions available',
                        style: TextStyle(color: VaultColors.neutral800),
                      ),
                    );
                  }
                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.extentAfter < 160) {
                        controller.loadMore();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 34, 16, 24),
                      itemCount:
                          papers.length +
                          ((controller.hasMore.value ||
                                  controller.isLoadingMore.value ||
                                  controller.error.value.isNotEmpty &&
                                      papers.isNotEmpty)
                              ? 1
                              : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder:
                          (context, index) =>
                              index < papers.length
                                  ? _PastQuestionCard(resource: papers[index])
                                  : _VaultPageFooter(
                                    isLoading: controller.isLoadingMore.value,
                                    error: controller.error.value,
                                    onLoadMore: controller.loadMore,
                                  ),
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }
}

class _PastQuestionsHeader extends StatelessWidget {
  const _PastQuestionsHeader({
    required this.programName,
    required this.courseOptions,
    required this.selectedCourseCode,
    required this.years,
    required this.selectedYear,
    required this.count,
    required this.onCourseSelected,
    required this.onYearSelected,
  });

  final String programName;
  final List<_VaultCourseOption> courseOptions;
  final String? selectedCourseCode;
  final List<int> years;
  final int? selectedYear;
  final int count;
  final ValueChanged<String> onCourseSelected;
  final ValueChanged<int?> onYearSelected;

  @override
  Widget build(BuildContext context) {
    final selectedCourse =
        courseOptions
            .where((item) => item.code == selectedCourseCode)
            .firstOrNull;
    final selectedLabel = selectedCourse?.label ?? selectedCourseCode ?? '';
    final selectableCourses =
        courseOptions.where((item) => item.code != null).toList();
    return Container(
      height: 129,
      width: double.infinity,
      color: VaultColors.blue700,
      padding: const EdgeInsets.fromLTRB(17, 55, 17, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: VaultColors.blue50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: VaultColors.blue500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  programName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 24 / 16,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        enabled: selectableCourses.isNotEmpty,
                        onSelected: onCourseSelected,
                        itemBuilder:
                            (context) =>
                                selectableCourses
                                    .map(
                                      (course) => PopupMenuItem(
                                        value: course.code,
                                        child: Text(course.label),
                                      ),
                                    )
                                    .toList(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                selectedLabel,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 24 / 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 90,
                      height: 24,
                      child: PopupMenuButton<int>(
                        padding: EdgeInsets.zero,
                        onSelected:
                            (year) => onYearSelected(year == 0 ? null : year),
                        itemBuilder:
                            (context) => [
                              const PopupMenuItem<int>(
                                value: 0,
                                child: Text('All years'),
                              ),
                              ...years.map(
                                (year) => PopupMenuItem<int>(
                                  value: year,
                                  child: Text('$year'),
                                ),
                              ),
                            ],
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                selectedYear?.toString() ?? 'All years',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 24 / 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 85,
            height: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  height: 24,
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 24 / 14,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 24,
                  child: Text(
                    'Past questions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 24 / 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PastQuestionCard extends StatelessWidget {
  final VaultResourceModel resource;

  const _PastQuestionCard({required this.resource});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 207,
      decoration: BoxDecoration(
        color: VaultColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VaultColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          const VaultPdfIcon(size: 50),
          const SizedBox(height: 12),
          Text(
            resource.examYear == null
                ? resource.title
                : '${resource.courseCode ?? resource.title} - ${resource.examYear}',
            style: const TextStyle(
              color: VaultColors.neutral700,
              fontSize: 14,
              height: 24 / 14,
            ),
          ),
          const SizedBox(height: 19),
          SizedBox(
            height: 32,
            width: 71,
            child: ElevatedButton(
              onPressed:
                  () => Get.toNamed(
                    '/vault/preview',
                    arguments: {
                      'id': resource.id,
                      'courseCode': resource.courseCode ?? resource.title,
                      'examYear': resource.examYear,
                    },
                  ),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: Colors.white,
                foregroundColor: VaultColors.blue500,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Open',
                style: TextStyle(
                  color: VaultColors.blue500,
                  fontSize: 14,
                  height: 24 / 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VaultSearchPastQuestionsScreen extends StatefulWidget {
  const VaultSearchPastQuestionsScreen({super.key});

  @override
  State<VaultSearchPastQuestionsScreen> createState() =>
      _VaultSearchPastQuestionsScreenState();
}

class _VaultSearchPastQuestionsScreenState
    extends State<VaultSearchPastQuestionsScreen> {
  late final VaultController controller;
  final _searchController = TextEditingController();
  String? _submittedQuery;

  @override
  void initState() {
    super.initState();
    controller = Get.find<VaultController>();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) {
      setState(() => _submittedQuery = null);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _submittedQuery = query);
    controller.loadResources(search: query);
  }

  void _onQueryChanged(String value) {
    if (_submittedQuery != null) {
      setState(() => _submittedQuery = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screenLight,
      bottomNavigationBar: vaultBottomNavigation(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => Get.back(),
                  icon: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: VaultColors.blue50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: VaultColors.blue500,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                key: const Key('vault-past-question-search-field'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: _onQueryChanged,
                onSubmitted: _submitSearch,
                decoration: InputDecoration(
                  hintText: 'Search for past questions',
                  hintStyle: const TextStyle(
                    color: VaultColors.neutral700,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: VaultColors.neutral700,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: VaultColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: VaultColors.blue500),
                  ),
                ),
              ),
            ),
            Expanded(
              child:
                  _submittedQuery == null
                      ? const SizedBox.expand()
                      : Obx(() {
                        final papers =
                            controller.resources
                                .where((resource) => resource.isQuestionPaper)
                                .toList();
                        if (controller.isLoading.value && papers.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (controller.error.value.isNotEmpty &&
                            papers.isEmpty) {
                          final query = _submittedQuery!;
                          return _VaultLoadError(
                            message: controller.error.value,
                            onRetry:
                                () => controller.loadResources(search: query),
                          );
                        }
                        if (papers.isEmpty &&
                            !controller.hasMore.value &&
                            controller.error.value.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                'No past questions found.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: VaultColors.neutral800),
                              ),
                            ),
                          );
                        }
                        return NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification.metrics.extentAfter < 160) {
                              controller.loadMore();
                            }
                            return false;
                          },
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                            itemCount:
                                papers.length +
                                ((controller.hasMore.value ||
                                        controller.isLoadingMore.value ||
                                        controller.error.value.isNotEmpty &&
                                            papers.isNotEmpty)
                                    ? 1
                                    : 0),
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 16),
                            itemBuilder:
                                (context, index) =>
                                    index < papers.length
                                        ? _PastQuestionCard(
                                          resource: papers[index],
                                        )
                                        : _VaultPageFooter(
                                          isLoading:
                                              controller.isLoadingMore.value,
                                          error: controller.error.value,
                                          onLoadMore: controller.loadMore,
                                        ),
                          ),
                        );
                      }),
            ),
          ],
        ),
      ),
    );
  }
}

class VaultPdfPreviewScreen extends StatefulWidget {
  const VaultPdfPreviewScreen({super.key});

  @override
  State<VaultPdfPreviewScreen> createState() => _VaultPdfPreviewScreenState();
}

class _VaultPdfPreviewScreenState extends State<VaultPdfPreviewScreen> {
  late final int? resourceId;
  late final String? courseCode;
  late final int? examYear;
  late Future<VaultFileAccessModel?> fileAccess;

  @override
  void initState() {
    super.initState();
    final id = Get.arguments is Map ? (Get.arguments as Map)['id'] : null;
    resourceId = id is int ? id : null;
    final arguments = Get.arguments;
    courseCode =
        arguments is Map && arguments['courseCode'] is String
            ? arguments['courseCode'] as String
            : null;
    examYear =
        arguments is Map && arguments['examYear'] is int
            ? arguments['examYear'] as int
            : null;
    fileAccess = _requestFileAccess();
  }

  Future<VaultFileAccessModel?> _requestFileAccess() {
    if (resourceId == null) return Future.value(null);
    return Get.find<VaultController>().getFileAccess(resourceId!);
  }

  void _retryFileAccess() {
    setState(() => fileAccess = _requestFileAccess());
  }

  Future<void> _openFile(VaultFileAccessModel access) async {
    try {
      var currentAccess = access;
      if (!currentAccess.expiresAt.isAfter(
        DateTime.now().add(const Duration(seconds: 10)),
      )) {
        currentAccess =
            await _requestFileAccess() ??
            (throw StateError('Temporary PDF access could not be refreshed.'));
      }
      var launched = await launchUrl(
        currentAccess.url,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        final refreshed = await _requestFileAccess();
        if (refreshed != null) {
          currentAccess = refreshed;
          launched = await launchUrl(
            currentAccess.url,
            mode: LaunchMode.externalApplication,
          );
        }
      }
      if (!launched) throw StateError('Could not open this PDF.');
    } catch (exception) {
      if (mounted) {
        Get.snackbar(
          'Vault',
          exception.toString().replaceFirst('Bad state: ', ''),
        );
        _retryFileAccess();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screenLight,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            const SizedBox(height: 55),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: VaultColors.blue50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 14,
                        color: VaultColors.blue500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      courseCode ?? '',
                      style: const TextStyle(
                        color: VaultColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (examYear != null)
                    Text(
                      '$examYear',
                      style: const TextStyle(
                        color: VaultColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 71),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 544,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: FutureBuilder<VaultFileAccessModel?>(
                        future: fileAccess,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const CircularProgressIndicator();
                          }
                          if (snapshot.hasError || snapshot.data == null) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'PDF access is unavailable',
                                  style: TextStyle(color: Colors.black),
                                ),
                                TextButton(
                                  onPressed: _retryFileAccess,
                                  child: const Text('Try again'),
                                ),
                              ],
                            );
                          }
                          return ElevatedButton.icon(
                            onPressed: () => _openFile(snapshot.data!),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Open PDF'),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class VaultDownloadsScreen extends StatelessWidget {
  const VaultDownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments;
    final department =
        arguments is Map && arguments['department'] is String
            ? arguments['department'] as String
            : 'Select department';

    return Scaffold(
      backgroundColor: VaultColors.screenLight,
      bottomNavigationBar: vaultBottomNavigation(),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: VaultColors.blue700,
              padding: const EdgeInsets.fromLTRB(17, 55, 17, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Get.back(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: VaultColors.blue50,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 17,
                            color: VaultColors.blue500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          department,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.search_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 52, top: 8),
                    child: Text(
                      'Downloads',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VaultPdfIcon(size: 56),
                      SizedBox(height: 20),
                      Text(
                        "Downloaded items can't be shown yet",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: VaultColors.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Vault does not currently provide a downloaded-items list.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: VaultColors.neutral800,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VaultLoadError extends StatelessWidget {
  const _VaultLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: VaultColors.neutral800),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}

class _VaultPageFooter extends StatelessWidget {
  const _VaultPageFooter({
    required this.isLoading,
    required this.error,
    required this.onLoadMore,
  });

  final bool isLoading;
  final String error;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextButton(
        onPressed: onLoadMore,
        child: Text(
          error.isEmpty ? 'Load more' : 'Could not load more. Try again.',
        ),
      ),
    );
  }
}
