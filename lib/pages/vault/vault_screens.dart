import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/vault_controller.dart';
import '../../models/vault_resource_model.dart';

class VaultColors {
  static const blue700 = Color(0xFF3E6BB5);
  static const blue500 = Color(0xFF5796FF);
  static const blue50 = Color(0xFFEEF5FF);
  static const screen = Color(0xFF121212);
  static const card = Color(0xFF1F272A);
  static const neutral800 = Color(0xFF606060);
  static const neutral700 = Color(0xFF777777);
  static const screenLight = Color(0xFFF9FAFB);
}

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
          color: Colors.black,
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
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        height: 24 / 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Access books and past questions in your school',
                      style: TextStyle(
                        color: Color(0xFFB9B9B9),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 22 / 14,
                      ),
                    ),
                    const SizedBox(height: 42),
                    _EntryChoice(
                      label: 'Books',
                      onTap: () {
                        Get.snackbar(
                          'Books',
                          'This Vault feature is not implemented yet.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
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
            const VaultBottomNavigation(),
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

class VaultLevelScreen extends StatelessWidget {
  const VaultLevelScreen({super.key});

  static const levels = <String>[
    '100 Level',
    '200 Level',
    '300 Level',
    '400 Level',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screen,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            const _SchoolHeader(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(17, 34, 17, 24),
                itemCount: levels.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () => Get.toNamed('/vault/courses'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: VaultColors.card,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Text(
                            levels[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 24 / 16,
                            ),
                          ),
                          const Spacer(),
                          const _SemesterSelector(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const VaultBottomNavigation(),
          ],
        ),
      ),
    );
  }
}

class _SchoolHeader extends StatelessWidget {
  const _SchoolHeader();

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
              const Text(
                'UNICROSS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 24 / 16,
                ),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white,
                  size: 20,
                ),
                onSelected: (value) {
                  Get.snackbar(
                    value,
                    'This Vault action is not implemented yet.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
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
          PopupMenuButton<String>(
            offset: const Offset(0, 32),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            onSelected: (_) {},
            itemBuilder:
                (context) => const [
                  PopupMenuItem(
                    value: 'Computer science',
                    child: Text(
                      'Computer science',
                      style: TextStyle(color: Color(0xFF333333), fontSize: 16),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Agricultural Engineering',
                    child: Text(
                      'Agricultural Engineering',
                      style: TextStyle(color: Color(0xFF333333), fontSize: 16),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Food Engineering',
                    child: Text(
                      'Food Engineering',
                      style: TextStyle(color: Color(0xFF333333), fontSize: 16),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Mathematics',
                    child: Text(
                      'Mathematics',
                      style: TextStyle(color: Color(0xFF333333), fontSize: 16),
                    ),
                  ),
                ],
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Computer science',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 24 / 16,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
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
  const _SemesterSelector();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '1st semester',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 24 / 14,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class VaultCourseScreen extends StatefulWidget {
  const VaultCourseScreen({super.key});

  @override
  State<VaultCourseScreen> createState() => _VaultCourseScreenState();
}

class _VaultCourseScreenState extends State<VaultCourseScreen> {
  late final VaultController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<VaultController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && controller.resources.isEmpty) controller.loadResources();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screen,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            const _DetailHeader(title: 'Computer science'),
            Expanded(
              child: Obx(() {
                final courses = <String, String>{};
                final courseCodes = <String, String?>{};
                for (final resource in controller.resources) {
                  if (resource.isQuestionPaper) {
                    final code = resource.courseCode?.trim();
                    final label =
                        code?.isNotEmpty == true ? code! : resource.title;
                    courseCodes[label] = code?.isNotEmpty == true ? code : null;
                    courses.putIfAbsent(
                      label,
                      () =>
                          resource.courseTitle ??
                          (code?.isNotEmpty == true
                              ? resource.title
                              : 'Past questions'),
                    );
                  }
                }
                if (controller.isLoading.value && courses.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.error.value.isNotEmpty && courses.isEmpty) {
                  return _VaultLoadError(
                    message: controller.error.value,
                    onRetry: () => controller.loadResources(),
                  );
                }
                if (courses.isEmpty && !controller.hasMore.value) {
                  return const Center(
                    child: Text(
                      'No courses available',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }
                final entries = courses.entries.toList();
                return NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.extentAfter < 160) {
                      controller.loadMore();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(17, 34, 17, 24),
                    itemCount:
                        entries.length +
                        ((controller.hasMore.value ||
                                controller.isLoadingMore.value ||
                                controller.error.value.isNotEmpty &&
                                    entries.isNotEmpty)
                            ? 1
                            : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index >= entries.length) {
                        return _VaultPageFooter(
                          isLoading: controller.isLoadingMore.value,
                          error: controller.error.value,
                          onLoadMore: controller.loadMore,
                        );
                      }
                      final course = entries[index];
                      return InkWell(
                        onTap:
                            () => Get.toNamed(
                              '/vault/past-questions',
                              arguments: {
                                'courseCode': courseCodes[course.key],
                                if (courseCodes[course.key] == null)
                                  'search': course.key,
                              },
                            ),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 70,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: VaultColors.card,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 24,
                                child: Text(
                                  course.key,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    height: 24 / 16,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 22,
                                child: Text(
                                  course.value,
                                  style: const TextStyle(
                                    color: Color(0xFFB9B9B9),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    height: 22 / 14,
                                  ),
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
            const VaultHomeIndicator(),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  final String title;

  const _DetailHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 129,
      width: double.infinity,
      color: VaultColors.blue700,
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 55),
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F0FB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 14,
                  color: Color(0xFF6102D5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 55),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 24 / 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      SizedBox(
                        width: 92,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Text(
                                '100 Level',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 24 / 14,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 32),
                      SizedBox(
                        width: 114,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Text(
                                '1st semester',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 24 / 14,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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
  late final String? courseCode;
  late final String? search;
  int? selectedYear;

  @override
  void initState() {
    super.initState();
    controller = Get.find<VaultController>();
    courseCode =
        Get.arguments is Map
            ? (Get.arguments as Map)['courseCode'] as String?
            : null;
    search =
        Get.arguments is Map
            ? (Get.arguments as Map)['search'] as String?
            : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.loadResources(courseCode: courseCode, search: search);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.card,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Obx(
              () => _PastQuestionsHeader(
                courseCode: courseCode,
                years: controller.availableExamYears.toList(),
                selectedYear: selectedYear,
                count:
                    courseCode == null
                        ? controller.resources
                            .where((resource) => resource.isQuestionPaper)
                            .length
                        : controller.totalCount.value,
                onYearSelected: (year) {
                  setState(() => selectedYear = year);
                  controller.loadResources(
                    courseCode: courseCode,
                    search: search,
                    examYear: year,
                  );
                },
              ),
            ),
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
                          courseCode: courseCode,
                          search: search,
                        ),
                  );
                }
                if (papers.isEmpty &&
                    !controller.hasMore.value &&
                    controller.error.value.isEmpty) {
                  return const Center(
                    child: Text(
                      'No past questions available',
                      style: TextStyle(color: Colors.white70),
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
            const VaultHomeIndicator(),
          ],
        ),
      ),
    );
  }
}

class _PastQuestionsHeader extends StatelessWidget {
  final String? courseCode;
  final int count;
  final List<int> years;
  final int? selectedYear;
  final ValueChanged<int?> onYearSelected;

  const _PastQuestionsHeader({
    this.courseCode,
    required this.count,
    required this.years,
    required this.selectedYear,
    required this.onYearSelected,
  });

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
                color: Color(0xFFF5F0FB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: Color(0xFF6102D5),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Computer science',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 24 / 16,
                  ),
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    SizedBox(
                      width: 79,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            Text(
                              courseCode ?? 'All courses',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 24 / 14,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 28),
                    SizedBox(
                      width: 78,
                      height: 24,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: PopupMenuButton<int>(
                            padding: EdgeInsets.zero,
                            onSelected:
                                (year) =>
                                    onYearSelected(year == 0 ? null : year),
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
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 24 / 14,
                    ),
                  ),
                ),
                SizedBox(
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
                    arguments: {'id': resource.id},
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

class VaultPdfPreviewScreen extends StatefulWidget {
  const VaultPdfPreviewScreen({super.key});

  @override
  State<VaultPdfPreviewScreen> createState() => _VaultPdfPreviewScreenState();
}

class _VaultPdfPreviewScreenState extends State<VaultPdfPreviewScreen> {
  late final int? resourceId;
  late Future<VaultFileAccessModel?> fileAccess;

  @override
  void initState() {
    super.initState();
    final id = Get.arguments is Map ? (Get.arguments as Map)['id'] : null;
    resourceId = id is int ? id : null;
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
        bottom: false,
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
                        color: Color(0xFFF5F0FB),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 14,
                        color: Color(0xFF6102D5),
                      ),
                    ),
                  ),
                  const Spacer(),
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
            const VaultHomeIndicator(),
          ],
        ),
      ),
    );
  }
}

class VaultBottomNavigation extends StatelessWidget {
  const VaultBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 70,
          color: VaultColors.card,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItem(
                asset: 'assets/icons/home.svg',
                label: 'Home',
                active: false,
                onTap: null,
              ),
              _NavItem(
                asset: 'assets/icons/inbox.svg',
                label: 'Inbox',
                active: false,
                onTap: null,
              ),
              _NavItem(
                asset: 'assets/icons/vault.svg',
                label: 'Vault',
                active: true,
                onTap: null,
              ),
              _NavItem(
                asset: 'assets/icons/notification.svg',
                label: 'Notification',
                active: false,
                onTap: null,
              ),
            ],
          ),
        ),
        const VaultHomeIndicator(),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final String asset;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _NavItem({
    required this.asset,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? VaultColors.blue500 : VaultColors.neutral700;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 74,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              asset,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VaultHomeIndicator extends StatelessWidget {
  const VaultHomeIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      width: double.infinity,
      color: Colors.black,
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: 134,
        height: 5,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(3),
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
            style: const TextStyle(color: Colors.white70),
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
