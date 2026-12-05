import 'package:flutter/material.dart';
import 'package:idearadar/app/localization/circle_localization.dart';
import 'package:idearadar/features/circle/data/circle_repository.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/domain/person_circle_link.dart';
import 'package:idearadar/features/circle/presentation/circles_screen.dart';
import 'package:idearadar/features/circle/presentation/person_editor_screen.dart';

class PersonDetailsScreen extends StatefulWidget {
  const PersonDetailsScreen({required this.person, required this.repository, super.key});

  final Person person;
  final CircleRepository repository;

  @override
  State<PersonDetailsScreen> createState() => _PersonDetailsScreenState();
}

class _PersonDetailsScreenState extends State<PersonDetailsScreen> {
  late Person _person;
  List<Circle> _circles = [];
  Set<String> _memberships = {};
  bool _loading = true;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _person = widget.person;
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() { _loading = true; _failed = false; });
    try {
      final circles = await widget.repository.getCircles();
      final links = await widget.repository.getPersonCircleLinks(personId: _person.id);
      if (!mounted) return;
      setState(() {
        _circles = circles;
        _memberships = links.map((link) => link.circleId).toSet();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _failed = true; });
    }
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<Person>(
      MaterialPageRoute(builder: (_) => PersonEditorScreen(repository: widget.repository, person: _person)),
    );
    if (!mounted || updated == null) return;
    setState(() => _person = updated);
  }

  Future<void> _manageCircles() async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => CirclesScreen(repository: widget.repository),
    ));
    if (mounted) await _load();
  }

  Future<void> _toggle(Circle circle, bool selected) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (selected) {
        await widget.repository.addPersonCircleLink(
          PersonCircleLink(personId: _person.id, circleId: circle.id),
        );
      } else {
        await widget.repository.deletePersonCircleLink(_person.id, circle.id);
      }
      if (!mounted) return;
      setState(() {
        if (selected) {
          _memberships.add(circle.id);
        } else {
          _memberships.remove(circle.id);
        }
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ctx(context, 'save_error'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(ctx(dialogContext, 'delete_person')),
        content: Text(ctx(dialogContext, 'delete_person_desc')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(ctx(dialogContext, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(ctx(dialogContext, 'delete'))),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      await widget.repository.deletePerson(_person.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ctx(context, 'delete_error'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = {
      'occupation': _person.occupation,
      'domain': _person.domain,
      'locality': _person.locality,
      'how_met': _person.howMet,
      'interests': _person.interests,
      'skills': _person.skills,
      'phone': _person.phone,
      'email': _person.email,
      'notes': _person.notes,
    };
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(ctx(context, 'details')),
        actions: [
          IconButton(tooltip: ctx(context, 'edit_person'), onPressed: _busy ? null : _edit, icon: const Icon(Icons.edit_outlined)),
          IconButton(tooltip: ctx(context, 'delete'), onPressed: _busy ? null : _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(children: [
              const CircleAvatar(radius: 28, child: Icon(Icons.person_outline, size: 30)),
              const SizedBox(width: 16),
              Expanded(child: Text(_person.name, style: theme.textTheme.headlineSmall)),
            ]),
            const SizedBox(height: 20),
            for (final entry in fields.entries)
              if (entry.value.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(ctx(context, entry.key), style: theme.textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(entry.value),
                  ]),
                ),
            const Divider(),
            Row(children: [
              Expanded(child: Text(ctx(context, 'membership'), style: theme.textTheme.titleMedium)),
              IconButton(tooltip: ctx(context, 'manage_circles'), onPressed: _busy || _loading ? null : _manageCircles, icon: const Icon(Icons.settings_outlined)),
            ]),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_failed)
              Column(children: [
                Text(ctx(context, 'load_error')),
                TextButton(onPressed: _load, child: Text(ctx(context, 'retry'))),
              ])
            else if (_circles.isEmpty)
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(ctx(context, 'no_circles')),
                TextButton(onPressed: _busy ? null : _manageCircles, child: Text(ctx(context, 'manage_circles'))),
              ])
            else ...[
              if (_memberships.isEmpty) Text(ctx(context, 'no_memberships')),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final circle in _circles)
                    FilterChip(
                      key: Key('person_membership_${circle.id}'),
                      label: Text(circle.name),
                      selected: _memberships.contains(circle.id),
                      onSelected: _busy ? null : (selected) => _toggle(circle, selected),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
