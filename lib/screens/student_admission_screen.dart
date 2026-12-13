part of '../main.dart';

class AddStudentDialog extends StatefulWidget {
  const AddStudentDialog({super.key, required this.existingStudents});

  final List<StudentRecord> existingStudents;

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
  final _formKey = GlobalKey<FormState>();
  String _selectedClass = 'One';
  String _selectedGender = 'Male';

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  String? _validateGrNumber(String? value) {
    final required = _validateRequired(value);
    if (required != null) return required;
    if (widget.existingStudents.any(
      (student) =>
          student.grNumber.toLowerCase() == value!.trim().toLowerCase(),
    )) {
      return 'This GR number already exists';
    }
    return null;
  }

  String? _validateCnic(String? value) {
    final required = _validateRequired(value);
    if (required != null) return required;
    if (value!.replaceAll(RegExp(r'\D'), '').length != 13) {
      return 'Enter a 13-digit CNIC';
    }
    return null;
  }

  String? _validateDate(String? value) {
    final required = _validateRequired(value);
    if (required != null) return required;
    final date = DateTime.tryParse(value!.trim());
    if (date == null ||
        date.toIso8601String().substring(0, 10) != value.trim()) {
      return 'Use YYYY-MM-DD';
    }
    return null;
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
    return AlertDialog(
      scrollable: true,
      title: const Text('Student admission'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('new-student-name'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Student full name'),
              validator: _validateRequired,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('new-student-gr-number'),
              controller: _grNumberController,
              decoration: const InputDecoration(labelText: 'GR number'),
              validator: _validateGrNumber,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('new-student-class'),
              initialValue: _selectedClass,
              decoration: const InputDecoration(labelText: 'Class'),
              items: const ['Kachi', 'One', 'Two', 'Three', 'Four', 'Five']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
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
              decoration: const InputDecoration(labelText: 'Gender'),
              items: const ['Male', 'Female']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) _selectedGender = value;
              },
            ),
            const SizedBox(height: 12),
            _textField(
              'Date of birth (YYYY-MM-DD)',
              _dateOfBirthController,
              key: const Key('new-student-dob'),
              validator: _validateDate,
              keyboardType: TextInputType.datetime,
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
              validator: _validateRequired,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _textField('Admission date (YYYY-MM-DD)', _admissionDateController),
            const SizedBox(height: 12),
            _textField('B-Form / CRC number', _bFormController),
            const SizedBox(height: 12),
            _textField('Religion', _religionController),
            const SizedBox(height: 12),
            _textField('Blood group', _bloodGroupController),
            const SizedBox(height: 12),
            _textField('Home address', _addressController, maxLines: 2),
            const SizedBox(height: 12),
            _textField('Previous school', _previousSchoolController),
            const SizedBox(height: 12),
            _textField('Mother name', _motherNameController),
            const SizedBox(height: 12),
            _textField('Guardian name (if different)', _guardianNameController),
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
              'Student photo path (optional)',
              _profileImageController,
            ),
          ],
        ),
      ),
      actions: [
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
                name: _nameController.text.trim(),
                grade: _selectedClass,
                rollNumber: '',
                guardian: _guardianNameController.text.trim().isEmpty
                    ? _fatherNameController.text.trim()
                    : _guardianNameController.text.trim(),
                grNumber: _grNumberController.text.trim(),
                fatherName: _fatherNameController.text.trim(),
                gender: _selectedGender,
                dateOfBirth: _dateOfBirthController.text.trim(),
                section: section,
                profileImage: _profileImageController.text.trim(),
                semisCode: _semisCodeController.text.trim(),
                admissionDate: _admissionDateController.text.trim(),
                bFormNo: _bFormController.text.trim(),
                religion: _religionController.text.trim(),
                bloodGroup: _bloodGroupController.text.trim(),
                address: _addressController.text.trim(),
                previousSchool: _previousSchoolController.text.trim(),
                fatherCnic: _fatherCnicController.text.replaceAll(
                  RegExp(r'\D'),
                  '',
                ),
                fatherContact: _fatherContactController.text.trim(),
                motherName: _motherNameController.text.trim(),
                guardianName: _guardianNameController.text.trim(),
                guardianContact: _guardianContactController.text.trim(),
                fatherOccupation: _occupationController.text.trim(),
              ),
            );
          },
          child: const Text('Add student'),
        ),
      ],
    );
  }
}
