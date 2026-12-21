part of '../main.dart';

const _schoolClasses = [
  'Nursery',
  'KG',
  'Kachi',
  'One',
  'Two',
  'Three',
  'Four',
  'Five',
  'Six',
  'Seven',
  'Eight',
  'Nine',
  'Ten',
  'First Year',
  'Second Year',
];

class AddStudentDialog extends StatefulWidget {
  const AddStudentDialog({
    super.key,
    required this.existingStudents,
    this.initialStudent,
    this.classOptions = const [],
  });

  final List<StudentRecord> existingStudents;
  final StudentRecord? initialStudent;
  final List<String> classOptions;

  @override
  State<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<AddStudentDialog> {
  final _nameController = TextEditingController();
  final _grNumberController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final _fatherCnicController = TextEditingController();
  final _fatherContactController = TextEditingController();
  final _sectionController = TextEditingController();
  final _semisCodeController = TextEditingController();
  final _admissionDateController = TextEditingController();
  final _bFormController = TextEditingController();
  final _religionController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  final _addressController = TextEditingController();
  final _previousSchoolController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _guardianContactController = TextEditingController();
  final _occupationController = TextEditingController();
  final _profileImageController = TextEditingController();
  final _admissionClassController = TextEditingController();
  final _districtController = TextEditingController();
  final _talukaController = TextEditingController();
  final _casteController = TextEditingController();
  final _placeOfBirthController = TextEditingController();
  final _studentGroupController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late String _selectedClass;
  late String _selectedGender;
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    final student = widget.initialStudent;
    _selectedClass = student?.grade ?? 'One';
    _selectedGender = student?.gender ?? 'Male';
    _selectedStatus = student?.studentStatus ?? 'Active';
    if (student == null) return;

    _nameController.text = student.name;
    _grNumberController.text = student.grNumber;
    _fatherNameController.text = student.fatherName;
    _dateOfBirthController.text = student.dateOfBirth;
    _fatherCnicController.text = student.fatherCnic;
    _fatherContactController.text = student.fatherContact;
    _sectionController.text = student.section;
    _semisCodeController.text = student.semisCode;
    _admissionDateController.text = student.admissionDate;
    _bFormController.text = student.bFormNo;
    _religionController.text = student.religion;
    _bloodGroupController.text = student.bloodGroup;
    _addressController.text = student.address;
    _previousSchoolController.text = student.previousSchool;
    _motherNameController.text = student.motherName;
    _guardianNameController.text = student.guardianName;
    _guardianContactController.text = student.guardianContact;
    _occupationController.text = student.fatherOccupation;
    _profileImageController.text = student.profileImage;
    _admissionClassController.text = student.admissionClass;
    _districtController.text = student.district;
    _talukaController.text = student.taluka;
    _casteController.text = student.caste;
    _placeOfBirthController.text = student.placeOfBirth;
    _studentGroupController.text = student.studentGroup;
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  String? _validateGrNumber(String? value) {
    final required = _validateRequired(value);
    if (required != null) return required;
    if (widget.existingStudents.any(
      (student) =>
          student.grNumber != widget.initialStudent?.grNumber &&
          student.grNumber.toLowerCase() == value!.trim().toLowerCase(),
    )) {
      return 'This GR number already exists';
    }
    return null;
  }

  String? _validateCnic(String? value) {
    if (widget.initialStudent != null &&
        (value == null || value.trim().isEmpty)) {
      return null;
    }
    final required = _validateRequired(value);
    if (required != null) return required;
    if (value!.replaceAll(RegExp(r'\D'), '').length != 13) {
      return 'Enter a 13-digit CNIC';
    }
    return null;
  }

  String? _validateDate(String? value) {
    if (widget.initialStudent != null &&
        (value == null || value.trim().isEmpty)) {
      return null;
    }
    final required = _validateRequired(value);
    if (required != null) return required;
    final date = DateTime.tryParse(value!.trim());
    if (date == null ||
        date.toIso8601String().substring(0, 10) != value.trim()) {
      return 'Use YYYY-MM-DD';
    }
    return null;
  }

  Future<void> _selectDate(
    TextEditingController controller, {
    DateTime? lastDate,
    required DateTime initialDate,
  }) async {
    final parsedDate = DateTime.tryParse(controller.text);
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: parsedDate ?? initialDate,
      firstDate: DateTime(1900),
      lastDate: lastDate ?? DateTime(2100),
    );
    if (selectedDate == null || !mounted) return;
    controller.text =
        '${selectedDate.year.toString().padLeft(4, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';
  }

  Widget _dateField(
    String label,
    TextEditingController controller, {
    Key? key,
    String? Function(String?)? validator,
    required DateTime initialDate,
    DateTime? lastDate,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      readOnly: true,
      onTap: () =>
          _selectDate(controller, initialDate: initialDate, lastDate: lastDate),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Select date',
        suffixIcon: const Icon(Icons.calendar_today_outlined),
      ),
    );
  }

  void _fillParentFromCnic(String value) {
    final cnic = value.replaceAll(RegExp(r'\D'), '');
    if (cnic.length != 13) return;
    final parent = widget.existingStudents.cast<StudentRecord?>().firstWhere(
      (student) => student?.fatherCnic == cnic,
      orElse: () => null,
    );
    if (parent == null) return;
    _fatherNameController.text = parent.fatherName;
    _fatherContactController.text = parent.fatherContact;
    _occupationController.text = parent.fatherOccupation;
  }

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _grNumberController,
      _fatherNameController,
      _dateOfBirthController,
      _fatherCnicController,
      _fatherContactController,
      _sectionController,
      _semisCodeController,
      _admissionDateController,
      _bFormController,
      _religionController,
      _bloodGroupController,
      _addressController,
      _previousSchoolController,
      _motherNameController,
      _guardianNameController,
      _guardianContactController,
      _occupationController,
      _profileImageController,
      _admissionClassController,
      _districtController,
      _talukaController,
      _casteController,
      _placeOfBirthController,
      _studentGroupController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _textField(
    String label,
    TextEditingController controller, {
    Key? key,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType? keyboardType,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final fiveYearsAgo = DateTime(today.year - 5, today.month, today.day);
    final classOptions = widget.classOptions.isNotEmpty
        ? [...widget.classOptions]
        : [..._schoolClasses];
    if (!classOptions.contains(_selectedClass)) {
      classOptions.insert(0, _selectedClass);
    }
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height - 32,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.initialStudent == null
                          ? 'Student admission'
                          : 'Edit student',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          key: const Key('new-student-name'),
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Student full name',
                          ),
                          validator: _validateRequired,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('new-student-gr-number'),
                          controller: _grNumberController,
                          readOnly: widget.initialStudent != null,
                          decoration: const InputDecoration(
                            labelText: 'GR number',
                          ),
                          validator: _validateGrNumber,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: const Key('new-student-class'),
                          initialValue: _selectedClass,
                          decoration: const InputDecoration(labelText: 'Class'),
                          items: classOptions
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) _selectedClass = value;
                          },
                        ),
                        const SizedBox(height: 12),
                        _textField('Section', _sectionController),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: const Key('new-student-gender'),
                          initialValue: _selectedGender,
                          decoration: const InputDecoration(
                            labelText: 'Gender',
                          ),
                          items: const ['Male', 'Female']
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) _selectedGender = value;
                          },
                        ),
                        const SizedBox(height: 12),
                        _dateField(
                          'Date of birth',
                          _dateOfBirthController,
                          key: const Key('new-student-dob'),
                          validator: _validateDate,
                          initialDate: fiveYearsAgo,
                          lastDate: today,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Father / guardian name',
                          _fatherNameController,
                          key: const Key('new-student-father-name'),
                          validator: _validateRequired,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Father CNIC (13 digits)',
                          _fatherCnicController,
                          key: const Key('new-student-father-cnic'),
                          validator: _validateCnic,
                          keyboardType: TextInputType.number,
                          onChanged: _fillParentFromCnic,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Father mobile number',
                          _fatherContactController,
                          key: const Key('new-student-father-contact'),
                          validator: widget.initialStudent == null
                              ? _validateRequired
                              : null,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _dateField(
                          'Admission date',
                          _admissionDateController,
                          key: const Key('new-student-admission-date'),
                          initialDate: today,
                        ),
                        const SizedBox(height: 12),
                        _textField('B-Form / CRC number', _bFormController),
                        const SizedBox(height: 12),
                        _textField('Religion', _religionController),
                        const SizedBox(height: 12),
                        _textField('Blood group', _bloodGroupController),
                        const SizedBox(height: 12),
                        _textField(
                          'Home address',
                          _addressController,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Previous school',
                          _previousSchoolController,
                        ),
                        const SizedBox(height: 12),
                        _textField('Mother name', _motherNameController),
                        const SizedBox(height: 12),
                        _textField(
                          'Guardian name (if different)',
                          _guardianNameController,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Guardian contact',
                          _guardianContactController,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _textField('Father occupation', _occupationController),
                        const SizedBox(height: 12),
                        _textField('School SEMIS code', _semisCodeController),
                        const SizedBox(height: 12),
                        _textField(
                          'Admission class',
                          _admissionClassController,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Student group (for College)',
                          _studentGroupController,
                        ),
                        const SizedBox(height: 12),
                        _textField('District', _districtController),
                        const SizedBox(height: 12),
                        _textField('Taluka', _talukaController),
                        const SizedBox(height: 12),
                        _textField('Caste', _casteController),
                        const SizedBox(height: 12),
                        _textField('Place of birth', _placeOfBirthController),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: const Key('new-student-status'),
                          initialValue:
                              const [
                                'Active',
                                'Inactive',
                                'Alumni',
                                'Left',
                              ].contains(_selectedStatus)
                              ? _selectedStatus
                              : 'Active',
                          decoration: const InputDecoration(
                            labelText: 'Student status',
                          ),
                          items: const ['Active', 'Inactive', 'Alumni', 'Left']
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) _selectedStatus = value;
                          },
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          'Student photo path (optional)',
                          _profileImageController,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    key: const Key('confirm-add-student'),
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      final section = _sectionController.text.trim();
                      Navigator.pop(
                        context,
                        StudentRecord(
                          apiId: widget.initialStudent?.apiId ?? '',
                          name: _nameController.text.trim(),
                          grade: _selectedClass,
                          admissionClass:
                              _admissionClassController.text.trim().isNotEmpty
                              ? _admissionClassController.text.trim()
                              : _selectedClass,
                          rollNumber: widget.initialStudent?.rollNumber ?? '',
                          guardian: _guardianNameController.text.trim().isEmpty
                              ? _fatherNameController.text.trim()
                              : _guardianNameController.text.trim(),
                          grNumber: _grNumberController.text.trim(),
                          studentStatus: _selectedStatus,
                          fatherName: _fatherNameController.text.trim(),
                          gender: _selectedGender,
                          dateOfBirth: _dateOfBirthController.text.trim(),
                          age: widget.initialStudent?.age ?? '',
                          section: section,
                          profileImage: _profileImageController.text.trim(),
                          semisCode: _semisCodeController.text.trim(),
                          admissionDate: _admissionDateController.text.trim(),
                          bFormNo: _bFormController.text.trim(),
                          religion: _religionController.text.trim(),
                          bloodGroup: _bloodGroupController.text.trim(),
                          address: _addressController.text.trim(),
                          district: _districtController.text.trim(),
                          taluka: _talukaController.text.trim(),
                          schoolName: widget.initialStudent?.schoolName ?? '',
                          previousSchool: _previousSchoolController.text.trim(),
                          fatherCnic: _fatherCnicController.text.replaceAll(
                            RegExp(r'\D'),
                            '',
                          ),
                          fatherContact: _fatherContactController.text.trim(),
                          motherName: _motherNameController.text.trim(),
                          guardianName: _guardianNameController.text.trim(),
                          guardianContact: _guardianContactController.text
                              .trim(),
                          fatherOccupation: _occupationController.text.trim(),
                          isActive: widget.initialStudent?.isActive ?? '1',
                          isRepeater: widget.initialStudent?.isRepeater ?? '0',
                          graduationYear:
                              widget.initialStudent?.graduationYear ?? '',
                          lastClass: widget.initialStudent?.lastClass ?? '',
                          caste: _casteController.text.trim(),
                          placeOfBirth: _placeOfBirthController.text.trim(),
                          studentGroup: _studentGroupController.text.trim(),
                          isPresent: widget.initialStudent?.isPresent ?? true,
                        ),
                      );
                    },
                    child: Text(
                      widget.initialStudent == null
                          ? 'Add student'
                          : 'Save changes',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
