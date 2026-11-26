import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/target.dart';

class TargetFormDialog extends StatefulWidget {
  final Target? target;
  const TargetFormDialog({super.key, this.target});

  @override
  State<TargetFormDialog> createState() => _TargetFormDialogState();
}

class _TargetFormDialogState extends State<TargetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late DateTime _deadline;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.target?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.target?.description ?? '');
    _deadline = widget.target?.deadline ?? DateTime.now().add(const Duration(days: 7));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline.isBefore(DateTime.now()) ? DateTime.now() : _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.target;
    final result = Target(
      id: old?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      deadline: _deadline,
      isCompleted: old?.isCompleted ?? false,
    );
    Navigator.pop(context, result);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.target != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Target' : 'Tambah Target'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul target',
                    hintText: 'Contoh: Belajar Flutter',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Judul target wajib diisi'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    hintText: 'Tuliskan detail target belajar',
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tenggat waktu',
                      prefixIcon: Icon(Icons.calendar_month_outlined),
                    ),
                    child: Text(
                      '${_deadline.day.toString().padLeft(2, '0')}/${_deadline.month.toString().padLeft(2, '0')}/${_deadline.year}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
