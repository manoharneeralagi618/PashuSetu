import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../state/farm.dart';
import '../widgets/common.dart';

/// Add a new animal or edit an existing one. Pops with the saved [Animal].
class AnimalFormScreen extends StatefulWidget {
  final Animal? animal;

  const AnimalFormScreen({super.key, this.animal});

  @override
  State<AnimalFormScreen> createState() => _AnimalFormScreenState();
}

class _AnimalFormScreenState extends State<AnimalFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _tag = TextEditingController(text: widget.animal?.tagNumber);
  late final _name = TextEditingController(text: widget.animal?.name);
  late final _breed = TextEditingController(text: widget.animal?.breed);
  late final _notes = TextEditingController(text: widget.animal?.notes);
  late String _species = widget.animal?.species ?? 'cattle';
  late String? _sex = widget.animal?.sex;
  late DateTime? _birth = widget.animal?.birthDate;
  String? _photoPath;
  bool _busy = false;

  bool get _editing => widget.animal != null;

  @override
  void dispose() {
    for (final c in [_tag, _name, _breed, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 3, now.month, now.day),
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (d != null) setState(() => _birth = d);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    String? clean(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final fields = {
      'tag_number': clean(_tag),
      'name': clean(_name),
      'species': _species,
      'breed': clean(_breed),
      'sex': _sex,
      'birth_date': _birth == null ? null : DateFormat('yyyy-MM-dd').format(_birth!),
      'notes': clean(_notes),
    };
    try {
      final saved = await context.read<FarmState>().saveAnimal(id: widget.animal?.id, fields: fields, photoPath: _photoPath);
      if (mounted) Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.status == 409 ? context.t.tagExists : e.message);
    } on OfflineException {
      if (mounted) showMessage(context, context.t.serverUnreachable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final t = context.t;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t.deleteAnimalConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await context.read<FarmState>().deleteAnimal(widget.animal!.id);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (_) {
      if (mounted) showMessage(context, t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final photo = _photoPath != null
        ? Image.file(File(_photoPath!), fit: BoxFit.cover)
        : (widget.animal?.photoUrl != null ? Image.network(widget.animal!.photoUrl!, fit: BoxFit.cover) : null);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? t.editAnimal : t.addAnimal),
        actions: [
          if (_editing) IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline), tooltip: t.deleteAnimal),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: GestureDetector(
                  onTap: () => _pickPhoto(ImageSource.camera),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 140,
                      height: 140,
                      color: AppColors.surfaceHigh,
                      child: photo ?? const Icon(Icons.pets, size: 56, color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(t.camera),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(t.gallery),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(t.species, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in const ['cattle', 'buffalo', 'goat', 'sheep', 'other'])
                    ChoiceChip(
                      label: Text(speciesLabel(t, s)),
                      selected: _species == s,
                      onSelected: (_) => setState(() => _species = s),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: t.animalName),
                validator: (_) =>
                    _name.text.trim().isEmpty && _tag.text.trim().isEmpty ? t.fieldRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tag,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: t.tagNumber, prefixIcon: const Icon(Icons.qr_code_2)),
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _breed, decoration: InputDecoration(labelText: t.breed)),
              const SizedBox(height: 16),
              Text(t.sex, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'female', label: Text(t.female)),
                  ButtonSegment(value: 'male', label: Text(t.male)),
                ],
                selected: {?_sex},
                emptySelectionAllowed: true,
                onSelectionChanged: (s) => setState(() => _sex = s.isEmpty ? null : s.first),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cake_outlined),
                title: Text(t.birthDate),
                subtitle: Text(_birth == null ? '—' : formatDate(context, _birth!)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              TextFormField(controller: _notes, maxLines: 3, decoration: InputDecoration(labelText: t.notes)),
              const SizedBox(height: 24),
              PrimaryButton(label: _busy ? t.saving : t.save, icon: Icons.check, busy: _busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
