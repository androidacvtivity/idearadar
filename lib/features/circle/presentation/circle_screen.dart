import 'package:flutter/material.dart';
import 'package:idearadar/app/localization/circle_localization.dart';
import 'package:idearadar/features/circle/domain/circle.dart';
import 'package:idearadar/features/circle/domain/person.dart';
import 'package:idearadar/features/circle/presentation/circles_screen.dart';
import 'package:idearadar/features/circle/presentation/person_details_screen.dart';
import 'package:idearadar/features/circle/presentation/person_editor_screen.dart';
import 'package:idearadar/features/ideas/data/idea_repository.dart';

class CircleScreen extends StatefulWidget {
  const CircleScreen({required this.repository, this.active = true, super.key});

  final IdeaRepository repository;
  final bool active;

  @override
  State<CircleScreen> createState() => _CircleScreenState();
}

class _CircleScreenState extends State<CircleScreen> {
  List<Person> _people = [];
  List<Circle> _circles = [];
  Map<String, Set<String>> _membership = {};
  String? _circleId;
  final _searchController = TextEditingController();
  String _query = '';
  bool _loading = true;
  bool _failed = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    if (widget.active) _load();
  }

  @override
  void didUpdateWidget(covariant CircleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && (!oldWidget.active || oldWidget.repository != widget.repository)) {
      _load();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final generation = ++_loadGeneration;
    setState(() { _loading = true; _failed = false; });
    try {
      await widget.repository.initialize();
      final people = await widget.repository.getPeople();
      final circles = await widget.repository.getCircles();
      final links = await widget.repository.getPersonCircleLinks();
      final membership = <String, Set<String>>{};
      for (final link in links) {
        membership.putIfAbsent(link.personId, () => <String>{}).add(link.circleId);
      }
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _people = people;
        _circles = circles;
        _membership = membership;
        if (!circles.any((circle) => circle.id == _circleId)) _circleId = null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() { _loading = false; _failed = true; });
    }
  }

  Future<void> _add() async {
    await Navigator.of(context).push<Person>(MaterialPageRoute(
      builder: (_) => PersonEditorScreen(repository: widget.repository),
    ));
    if (mounted) await _load();
  }

  Future<void> _open(Person person) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => PersonDetailsScreen(person: person, repository: widget.repository),
    ));
    if (mounted) await _load();
  }

  Future<void> _manageCircles() async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => CirclesScreen(repository: widget.repository),
    ));
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filtered = _people.where((person) {
      if (_circleId != null && !(_membership[person.id]?.contains(_circleId) ?? false)) return false;
      return query.isEmpty || [person.name, person.occupation, person.domain, person.locality, person.interests, person.skills].any(
        (value) => value.toLowerCase().contains(query),
      );
    }).toList();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(ctx(context, 'title'), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: ctx(context, 'manage_circles'),
            onPressed: _loading || _failed ? null : _manageCircles,
            icon: const Icon(Icons.groups_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: !widget.active
            ? const SizedBox.shrink()
            : _loading
            ? const Center(child: CircularProgressIndicator())
            : _failed
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(ctx(context, 'load_error')),
                TextButton(onPressed: _load, child: Text(ctx(context, 'retry'))),
              ]))
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 104),
                  children: [
                    Text(ctx(context, 'subtitle'), style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: Card(child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${_people.length}', style: theme.textTheme.headlineSmall),
                          Text(ctx(context, 'people')),
                        ]),
                      ))),
                      Expanded(child: Card(child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${_circles.length}', style: theme.textTheme.headlineSmall),
                          Text(ctx(context, 'circles')),
                        ]),
                      ))),
                    ]),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('circle_search_field'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        labelText: ctx(context, 'search'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      ChoiceChip(
                        label: Text(ctx(context, 'all')),
                        selected: _circleId == null,
                        onSelected: (_) => setState(() => _circleId = null),
                      ),
                      for (final circle in _circles)
                        ChoiceChip(
                          key: Key('circle_filter_${circle.id}'),
                          label: Text(circle.name),
                          selected: _circleId == circle.id,
                          onSelected: (selected) => setState(() => _circleId = selected ? circle.id : null),
                        ),
                    ]),
                    const SizedBox(height: 16),
                    if (filtered.isEmpty)
                      Center(child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(ctx(context, _people.isEmpty ? 'empty' : 'no_results')),
                      ))
                    else
                      for (final person in filtered)
                        Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            key: Key('circle_person_${person.id}'),
                            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                            title: Text(person.name),
                            subtitle: [
                              if (person.occupation.isNotEmpty) person.occupation,
                              for (final circle in _circles)
                                if (_membership[person.id]?.contains(circle.id) ?? false) circle.name,
                            ].isEmpty ? null : Text([
                              if (person.occupation.isNotEmpty) person.occupation,
                              for (final circle in _circles)
                                if (_membership[person.id]?.contains(circle.id) ?? false) circle.name,
                            ].join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _open(person),
                          ),
                        ),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'circle_add_person',
        key: const Key('new_person_button'),
        onPressed: _loading || _failed ? null : _add,
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: Text(ctx(context, 'new_person')),
      ),
    );
  }
}
