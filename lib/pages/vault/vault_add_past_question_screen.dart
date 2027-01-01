import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'vault_screens.dart';

typedef VaultPdfPicker = Future<PlatformFile?> Function();

class VaultAddPastQuestionScreen extends StatefulWidget {
  const VaultAddPastQuestionScreen({super.key, this.pdfPicker});

  final VaultPdfPicker? pdfPicker;

  @override
  State<VaultAddPastQuestionScreen> createState() =>
      _VaultAddPastQuestionScreenState();
}

class _VaultAddPastQuestionScreenState
    extends State<VaultAddPastQuestionScreen> {
  static const _semesters = ['1st semester', '2nd semester'];
  static const _levels = [
    '100 Level',
    '200 Level',
    '300 Level',
    '400 Level',
    '500 Level',
    '600 Level',
  ];
  static const _years = ['2010', '2011', '2012', '2013', '2014', '2015'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _schoolController;
  late final TextEditingController _departmentController;
  late final TextEditingController _courseTitleController;
  late final TextEditingController _courseCodeController;

  int _step = 1;
  String? _semester;
  String? _level;
  String? _year;
  PlatformFile? _selectedPdf;
  String? _pickerError;
  bool _submissionUnavailable = false;

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    final routeArguments =
        arguments is Map<String, dynamic> ? arguments : const {};
    _schoolController = TextEditingController(
      text: routeArguments['schoolName'] as String? ?? '',
    );
    _departmentController = TextEditingController(
      text: routeArguments['department'] as String? ?? '',
    );
    _courseTitleController = TextEditingController();
    _courseCodeController = TextEditingController();
  }

  @override
  void dispose() {
    _schoolController.dispose();
    _departmentController.dispose();
    _courseTitleController.dispose();
    _courseCodeController.dispose();
    super.dispose();
  }

  bool get _stepOneIsValid =>
      _schoolController.text.trim().isNotEmpty &&
      _departmentController.text.trim().isNotEmpty &&
      _courseTitleController.text.trim().isNotEmpty &&
      _courseCodeController.text.trim().isNotEmpty;

  bool get _stepTwoIsValid =>
      _semester != null &&
      _level != null &&
      _year != null &&
      _selectedPdf != null;

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _step = 2);
  }

  Future<PlatformFile?> _pickPdf() => FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['pdf'],
  );

  Future<void> _selectPdf() async {
    try {
      final file = await (widget.pdfPicker ?? _pickPdf)();
      if (!mounted || file == null) return;
      if (!file.name.toLowerCase().endsWith('.pdf')) {
        setState(() {
          _selectedPdf = null;
          _pickerError = 'Choose a PDF file.';
        });
        return;
      }
      setState(() {
        _selectedPdf = file;
        _pickerError = null;
        _submissionUnavailable = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _pickerError =
            'Could not open the file picker: ${error.message ?? error.code}';
      });
    }
  }

  void _showUploadUnavailable() {
    setState(() => _submissionUnavailable = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.screenLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
                child: _step == 1 ? _buildFirstStep() : _buildSecondStep(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
    child: SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'Back',
              padding: EdgeInsets.zero,
              onPressed: () {
                if (_step == 2) {
                  setState(() => _step = 1);
                } else {
                  Get.back();
                }
              },
              icon: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: VaultColors.blue50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 15,
                  color: VaultColors.blue500,
                ),
              ),
            ),
          ),
          const Text(
            'Add past questions',
            style: TextStyle(
              color: VaultColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildStepIndicator() => Padding(
    padding: const EdgeInsets.fromLTRB(58, 24, 58, 0),
    child: Row(
      children: [
        _stepCircle(1, complete: _step == 2),
        Expanded(
          child: Container(
            height: 1,
            color: _step == 2 ? VaultColors.blue500 : VaultColors.border,
          ),
        ),
        _stepCircle(2, active: _step == 2),
      ],
    ),
  );

  Widget _stepCircle(int step, {bool active = false, bool complete = false}) {
    final selected = active || complete || _step == step;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? VaultColors.blue500 : const Color(0xFFC8DCFF),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? VaultColors.blue500 : const Color(0xFFC8DCFF),
        ),
      ),
      child:
          complete
              ? const Icon(Icons.check, size: 17, color: Colors.white)
              : Text(
                '$step',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
    );
  }

  Widget _buildFirstStep() => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _textField(
          label: 'School name',
          hint: 'E.g UNICAL',
          fieldKey: const Key('vault-add-school'),
          controller: _schoolController,
        ),
        _textField(
          label: 'Department',
          hint: 'E.g Computer engineering',
          fieldKey: const Key('vault-add-department'),
          controller: _departmentController,
        ),
        _textField(
          label: 'Course title',
          hint: 'E.g Information architecture',
          fieldKey: const Key('vault-add-course-title'),
          controller: _courseTitleController,
        ),
        _textField(
          label: 'Course code',
          hint: 'E.g CSC1201',
          fieldKey: const Key('vault-add-course-code'),
          controller: _courseCodeController,
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: FilledButton(
            key: const Key('vault-add-continue'),
            onPressed: _stepOneIsValid ? _continue : null,
            style: FilledButton.styleFrom(
              backgroundColor: VaultColors.blue500,
              disabledBackgroundColor: const Color(0xFFD9D9D9),
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: const Text('Continue'),
          ),
        ),
      ],
    ),
  );

  Widget _textField({
    required String label,
    required String hint,
    required Key fieldKey,
    required TextEditingController controller,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 23),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: VaultColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          key: fieldKey,
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          validator:
              (value) =>
                  value == null || value.trim().isEmpty
                      ? '$label is required.'
                      : null,
          decoration: _fieldDecoration(hint),
        ),
      ],
    ),
  );

  Widget _buildSecondStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _selector(
        key: const Key('vault-add-semester'),
        label: 'Semester',
        hint: 'Select semester',
        value: _semester,
        options: _semesters,
        onChanged: (value) => setState(() => _semester = value),
      ),
      _selector(
        key: const Key('vault-add-level'),
        label: 'Level',
        hint: 'Select level',
        value: _level,
        options: _levels,
        onChanged: (value) => setState(() => _level = value),
      ),
      _selector(
        key: const Key('vault-add-year'),
        label: 'Year',
        hint: 'Select year',
        value: _year,
        options: _years,
        onChanged: (value) => setState(() => _year = value),
      ),
      const Text(
        'Upload past question',
        style: TextStyle(
          color: VaultColors.text,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 7),
      Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: VaultColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Material(
              color: const Color(0xFF4B4B4B),
              borderRadius: BorderRadius.circular(5),
              child: InkWell(
                key: const Key('vault-add-select-pdf'),
                onTap: _selectPdf,
                borderRadius: BorderRadius.circular(5),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Text(
                    'Choose File',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _selectedPdf?.name ?? 'No file chosen',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color:
                      _selectedPdf == null
                          ? VaultColors.neutral700
                          : VaultColors.text,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'PDF only',
              style: TextStyle(color: VaultColors.neutral700, fontSize: 12),
            ),
          ],
        ),
      ),
      if (_pickerError != null) ...[
        const SizedBox(height: 6),
        Text(
          _pickerError!,
          style: const TextStyle(color: Color(0xFFB3261E), fontSize: 12),
        ),
      ],
      const SizedBox(height: 20),
      SizedBox(
        height: 48,
        child: FilledButton(
          key: const Key('vault-add-upload'),
          onPressed: _stepTwoIsValid ? _showUploadUnavailable : null,
          style: FilledButton.styleFrom(
            backgroundColor: VaultColors.blue500,
            disabledBackgroundColor: const Color(0xFFD9D9D9),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          child: const Text('Upload'),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _submissionUnavailable
            ? 'Upload unavailable: the Vault API does not provide a PDF resource upload endpoint. Your file was not submitted.'
            : 'PDF upload is not available until the Vault API provides a supported upload endpoint.',
        key: const Key('vault-add-upload-status'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: VaultColors.neutral800,
          fontSize: 12,
          height: 1.4,
        ),
      ),
    ],
  );

  Widget _selector({
    required Key key,
    required String label,
    required String hint,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: VaultColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          key: key,
          initialValue: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          decoration: _fieldDecoration(hint),
          items:
              options
                  .map(
                    (option) =>
                        DropdownMenuItem(value: option, child: Text(option)),
                  )
                  .toList(),
          onChanged: onChanged,
        ),
      ],
    ),
  );

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    filled: true,
    fillColor: Colors.white,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: VaultColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: VaultColors.blue500),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFB3261E)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFB3261E)),
    ),
  );
}
