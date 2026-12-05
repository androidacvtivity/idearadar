import 'package:flutter/material.dart';
import 'package:idearadar/app/localization/circle_localization.dart';
import 'package:idearadar/features/circle/data/circle_repository.dart';
import 'package:idearadar/features/circle/domain/circle.dart';

class CirclesScreen extends StatefulWidget {
  const CirclesScreen({required this.repository, super.key});

  final CircleRepository repository;

  @override
  State<CirclesScreen> createState() => _CirclesScreenState();
}

class _CirclesScreenState extends State<CirclesScreen> {
  List<Circle> _circles = [];
  bool _loading = true;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() { _loading = true; _failed = false; });
    try {
      final circles = await widget.repository.getCircles();
      if (!mounted) return;
      setState(() { _circles = circles; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _failed = true; });
    }
  }

  Future<void> _edit([Circle? circle]) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _CircleNameDialog(initialName: circle?.name),
    );
    if (!mounted || name == null) return;
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      if (circle == null) {
        await widget.repository.addCircle(Circle(
          id: 'circle-${now.microsecondsSinceEpoch}',
          name: name, createdAt: now, updatedAt: now,
        ));
      } else {
        await widget.repository.updateCircle(circle.copyWith(name: name, updatedAt: now));
      }
      await _load();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ctx(context, 'save_error'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(Circle circle) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(ctx(dialogContext, 'delete_circle')),
        content: Text(ctx(dialogContext, 'delete_circle_desc')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(ctx(dialogContext, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(ctx(dialogContext, 'delete'))),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    setState(() => _busy = true);
    try {
      await widget.repository.deleteCircle(circle.id);
      await _load();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ctx(context, 'delete_error'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(ctx(context, 'manage_circles'))),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _failed
        ? Center(child: TextButton(onPressed: _load, child: Text(ctx(context, 'retry'))))
        : _circles.isEmpty
        ? Center(child: Text(ctx(context, 'no_circles')))
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: _circles.length,
            itemBuilder: (context, index) {
              final circle = _circles[index];
              return Card(child: ListTile(
                leading: const Icon(Icons.group_outlined),
                title: Text(circle.name),
                onTap: _busy ? null : () => _edit(circle),
                trailing: IconButton(
                  tooltip: ctx(context, 'delete'),
                  onPressed: _busy ? null : () => _delete(circle),
                  icon: const Icon(Icons.delete_outline),
                ),
              ));
            },
          ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'circle_add_group',
      onPressed: _busy || _loading || _failed ? null : () => _edit(),
      icon: const Icon(Icons.add),
      label: Text(ctx(context, 'new_circle')),
    ),
  );
}

class _CircleNameDialog extends StatefulWidget {
  const _CircleNameDialog({this.initialName});
  final String? initialName;

  @override
  State<_CircleNameDialog> createState() => _CircleNameDialogState();
}

class _CircleNameDialogState extends State<_CircleNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(ctx(context, widget.initialName == null ? 'new_circle' : 'edit_circle')),
    content: Form(
      key: _formKey,
      child: TextFormField(
        key: const Key('circle_name_field'),
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: ctx(context, 'name')),
        validator: (value) => (value ?? '').trim().isEmpty ? ctx(context, 'name_required') : null,
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(ctx(context, 'cancel'))),
      FilledButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) Navigator.pop(context, _controller.text.trim());
        },
        child: Text(ctx(context, 'save')),
      ),
    ],
  );
}
