import 'package:flutter/material.dart';
import 'package:idearadar/app/localization/circle_localization.dart';
import 'package:idearadar/features/circle/data/circle_repository.dart';
import 'package:idearadar/features/circle/domain/person.dart';

class PersonEditorScreen extends StatefulWidget {
  const PersonEditorScreen({required this.repository, this.person, super.key});

  final CircleRepository repository;
  final Person? person;

  @override
  State<PersonEditorScreen> createState() => _PersonEditorScreenState();
}

class _PersonEditorScreenState extends State<PersonEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final person = widget.person;
    _controllers = {
      'name': TextEditingController(text: person?.name ?? ''),
      'occupation': TextEditingController(text: person?.occupation ?? ''),
      'domain': TextEditingController(text: person?.domain ?? ''),
      'locality': TextEditingController(text: person?.locality ?? ''),
      'howMet': TextEditingController(text: person?.howMet ?? ''),
      'interests': TextEditingController(text: person?.interests ?? ''),
      'skills': TextEditingController(text: person?.skills ?? ''),
      'phone': TextEditingController(text: person?.phone ?? ''),
      'email': TextEditingController(text: person?.email ?? ''),
      'notes': TextEditingController(text: person?.notes ?? ''),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _value(String key) => _controllers[key]!.text.trim();

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final original = widget.person;
    final now = DateTime.now();
    final person = Person(
      id: original?.id ?? 'person-${now.microsecondsSinceEpoch}',
      name: _value('name'),
      occupation: _value('occupation'),
      domain: _value('domain'),
      locality: _value('locality'),
      howMet: _value('howMet'),
      interests: _value('interests'),
      skills: _value('skills'),
      phone: _value('phone'),
      email: _value('email'),
      notes: _value('notes'),
      createdAt: original?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (original == null) {
        await widget.repository.addPerson(person);
      } else {
        await widget.repository.updatePerson(person);
      }
      if (!mounted) return;
      Navigator.of(context).pop(person);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ctx(context, 'save_error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ctx(context, widget.person == null ? 'new_person' : 'edit_person')),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(ctx(context, 'privacy'), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              for (final field in _controllers.keys) ...[
                TextFormField(
                  key: Key('person_${field}_field'),
                  controller: _controllers[field],
                  enabled: !_saving,
                  decoration: InputDecoration(labelText: ctx(context, field == 'howMet' ? 'how_met' : field)),
                  maxLines: field == 'notes' || field == 'howMet' ? 3 : 1,
                  keyboardType: field == 'phone'
                      ? TextInputType.phone
                      : field == 'email'
                      ? TextInputType.emailAddress
                      : TextInputType.text,
                  validator: field == 'name'
                      ? (value) => (value ?? '').trim().isEmpty
                          ? ctx(context, 'name_required')
                          : null
                      : null,
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          key: const Key('save_person_button'),
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_outlined),
          label: Text(ctx(context, 'save')),
        ),
      ),
    );
  }
}
