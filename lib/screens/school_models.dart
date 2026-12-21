part of '../main.dart';

enum SchoolSection {
  dashboard,
  students,
  teachers,
  attendance,
  fees,
  exams,
  certificates,
  parents,
  staff,
  bookBank,
  inventory,
  expenses,
  reports,
  settings,
  assistant,
}

class SchoolModuleRecord {
  SchoolModuleRecord({
    this.id = 0,
    required this.title,
    required this.description,
    this.status = 'Active',
  });

  final int id;
  final String title;
  final String description;
  String status;
}

const _moduleTitles = <SchoolSection, String>{
  SchoolSection.fees: 'Fees & billing',
  SchoolSection.exams: 'Exams & results',
  SchoolSection.certificates: 'Certificates',
  SchoolSection.parents: 'Parent portal',
  SchoolSection.staff: 'Staff & payroll',
  SchoolSection.bookBank: 'Book bank',
  SchoolSection.inventory: 'Inventory & assets',
  SchoolSection.expenses: 'Expenses',
  SchoolSection.reports: 'Reports',
  SchoolSection.settings: 'Settings & backup',
  SchoolSection.assistant: 'School assistant',
};

const _moduleDescriptions = <SchoolSection, String>{
  SchoolSection.fees: 'Track fee plans, payments, balances, and defaulters.',
  SchoolSection.exams:
      'Prepare exams, roll slips, marks, and result summaries.',
  SchoolSection.certificates:
      'Prepare official student certificates for printing.',
  SchoolSection.parents:
      'Share notices and review parent-facing student updates.',
  SchoolSection.staff: 'Manage staff attendance, payroll, and teacher records.',
  SchoolSection.bookBank:
      'Track textbooks, class allocations, and book returns.',
  SchoolSection.inventory:
      'Manage school assets, stock, and dead-stock records.',
  SchoolSection.expenses:
      'Record school spending and review expense categories.',
  SchoolSection.reports: 'Review operational summaries and reporting options.',
  SchoolSection.settings:
      'Manage school profile, preferences, and data recovery.',
  SchoolSection.assistant: 'Ask a question about the sample school records.',
};

class TeacherRecord {
  const TeacherRecord({
    required this.name,
    required this.subject,
    required this.email,
  });

  final String name;
  final String subject;
  final String email;
}

class _ModuleRecordDialog extends StatefulWidget {
  const _ModuleRecordDialog({required this.section, required this.title});

  final SchoolSection section;
  final String title;

  @override
  State<_ModuleRecordDialog> createState() => _ModuleRecordDialogState();
}

class _ModuleRecordDialogState extends State<_ModuleRecordDialog> {
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String get _recordLabel => switch (widget.section) {
    SchoolSection.fees => 'Student / fee head',
    SchoolSection.exams => 'Exam / assessment name',
    SchoolSection.certificates => 'Student / certificate type',
    SchoolSection.parents => 'Notice / recipient',
    SchoolSection.staff => 'Staff member',
    SchoolSection.bookBank => 'Book / class',
    SchoolSection.inventory => 'Asset name',
    SchoolSection.expenses => 'Expense name',
    _ => 'Record name',
  };

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('module-record-title'),
              controller: _titleController,
              decoration: InputDecoration(labelText: _recordLabel),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('module-record-details'),
              controller: _detailsController,
              decoration: const InputDecoration(
                labelText: 'Details / amount / date',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter record details'
                  : null,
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
          key: const Key('confirm-module-record'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, (
              _titleController.text.trim(),
              _detailsController.text.trim(),
            ));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AssistantQuestionDialog extends StatefulWidget {
  const _AssistantQuestionDialog();

  @override
  State<_AssistantQuestionDialog> createState() =>
      _AssistantQuestionDialogState();
}

class _AssistantQuestionDialogState extends State<_AssistantQuestionDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ask the school assistant'),
      content: TextField(
        key: const Key('assistant-question'),
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'e.g. How many students are present today?',
        ),
        onSubmitted: (_) => Navigator.pop(context, _controller.text.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('assistant-submit'),
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Ask'),
        ),
      ],
    );
  }
}
