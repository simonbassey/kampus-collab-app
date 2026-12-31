import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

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

class VaultCourseScreen extends StatelessWidget {
  const VaultCourseScreen({super.key});

  static const courses = <({String code, String title})>[
    (code: 'CSC1101', title: 'Introduction to computer science'),
    (code: 'CSC1101', title: 'Introduction to computer science'),
    (code: 'CSC1101', title: 'Introduction to computer science'),
    (code: 'CSC1101', title: 'Introduction to computer science'),
    (code: 'CSC1101', title: 'Introduction to computer science'),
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
            const _DetailHeader(title: 'Computer science'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(17, 34, 17, 24),
                itemCount: courses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final course = courses[index];
                  return InkWell(
                    onTap: () => Get.toNamed('/vault/past-questions'),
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
                              course.code,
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
                              course.title,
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

class VaultPastQuestionsScreen extends StatelessWidget {
  const VaultPastQuestionsScreen({super.key});

  static const years = <String>['2010', '2011', '2020'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.card,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            _PastQuestionsHeader(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 34, 16, 24),
                itemCount: years.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _PastQuestionCard(year: years[index]);
                },
              ),
            ),
            const VaultHomeIndicator(),
          ],
        ),
      ),
    );
  }
}

class _PastQuestionsHeader extends StatelessWidget {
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
          const Expanded(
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
                SizedBox(height: 8),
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
                              'CSC1101',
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
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            Text(
                              'All years',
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
          const SizedBox(
            width: 85,
            height: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  height: 24,
                  child: Text(
                    '10',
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
  final String year;

  const _PastQuestionCard({required this.year});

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
            'CSC1101 - $year',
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
                  () =>
                      Get.toNamed('/vault/preview', arguments: {'year': year}),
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

class VaultPdfPreviewScreen extends StatelessWidget {
  const VaultPdfPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final year = Get.arguments?['year'] as String? ?? '2010';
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
                    Positioned(
                      left: 24,
                      top: 18,
                      child: Text(
                        'CSC1101 - $year',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          height: 24 / 14,
                        ),
                      ),
                    ),
                    Center(
                      child: Transform.rotate(
                        angle: -0.954,
                        child: const Text(
                          'PAST QUESTIONS',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 24 / 14,
                          ),
                        ),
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
