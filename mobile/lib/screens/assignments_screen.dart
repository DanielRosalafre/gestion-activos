import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../models/asset.dart';
import '../models/assignment.dart';
import '../models/employee.dart';
import '../widgets/empty_state.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  late Future<_AssignmentData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<_AssignmentData> _loadData() async {
    final responses = await Future.wait([
      widget.apiClient.getList('/assignments'),
      widget.apiClient.getList('/assets'),
      widget.apiClient.getList('/employees'),
    ]);

    return _AssignmentData(
      assignments: responses[0]
          .map((item) => Assignment.fromJson(item as Map<String, dynamic>))
          .toList(),
      assets: responses[1]
          .map((item) => Asset.fromJson(item as Map<String, dynamic>))
          .toList(),
      employees: responses[2]
          .map((item) => Employee.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  void _refresh() {
    setState(() {
      _dataFuture = _loadData();
    });
  }

  Future<void> _openAssign(_AssignmentData data) async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AssignmentForm(
        apiClient: widget.apiClient,
        assets: data.assets,
        employees: data.employees,
      ),
    );
    if (created == true) {
      _refresh();
    }
  }

  Future<void> _returnAsset(int id) async {
    try {
      await widget.apiClient.put('/assignments/$id/return', {});
      _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<_AssignmentData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: 'No se pudieron cargar las asignaciones',
              message: snapshot.error.toString(),
              actionLabel: 'Reintentar',
              onAction: _refresh,
            );
          }

          final data = snapshot.data!;
          if (data.assignments.isEmpty) {
            return EmptyState(
              icon: Icons.assignment_ind_outlined,
              title: 'Sin asignaciones registradas',
              message: 'Asigna un activo a un empleado para iniciar el control.',
              actionLabel: 'Asignar activo',
              onAction: () => _openAssign(data),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: data.assignments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final assignment = data.assignments[index];
                return Card(
                  elevation: 0,
                  child: ListTile(
                    leading: Icon(
                      assignment.isOpen
                          ? Icons.assignment_late_outlined
                          : Icons.assignment_turned_in_outlined,
                    ),
                    title: Text(assignment.asset.name),
                    subtitle: Text(
                      '${assignment.employee.fullName}\n'
                      'Asignado: ${assignment.assignedAt ?? '-'}',
                    ),
                    isThreeLine: true,
                    trailing: assignment.isOpen && assignment.id != null
                        ? IconButton(
                            tooltip: 'Marcar devolucion',
                            icon: const Icon(Icons.keyboard_return),
                            onPressed: () => _returnAsset(assignment.id!),
                          )
                        : Text(assignment.returnedAt ?? ''),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FutureBuilder<_AssignmentData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          return FloatingActionButton.extended(
            onPressed: snapshot.hasData ? () => _openAssign(snapshot.data!) : null,
            icon: const Icon(Icons.add),
            label: const Text('Asignar'),
          );
        },
      ),
    );
  }
}

class _AssignmentForm extends StatefulWidget {
  const _AssignmentForm({
    required this.apiClient,
    required this.assets,
    required this.employees,
  });

  final ApiClient apiClient;
  final List<Asset> assets;
  final List<Employee> employees;

  @override
  State<_AssignmentForm> createState() => _AssignmentFormState();
}

class _AssignmentFormState extends State<_AssignmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _assignedAtController = TextEditingController();
  final _notesController = TextEditingController();
  int? _assetId;
  int? _employeeId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _assignedAtController.text = DateTime.now().toIso8601String().split('T').first;
  }

  @override
  void dispose() {
    _assignedAtController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final request = AssignmentRequest(
        assetId: _assetId!,
        employeeId: _employeeId!,
        assignedAt: _assignedAtController.text.trim(),
        notes: _emptyToNull(_notesController.text),
      );
      await widget.apiClient.post('/assignments', request.toJson());
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableAssets = widget.assets
        .where((asset) => asset.id != null && asset.status == AssetStatus.available)
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text('Asignar activo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _assetId,
              decoration: const InputDecoration(labelText: 'Activo disponible'),
              items: availableAssets
                  .map(
                    (asset) => DropdownMenuItem(
                      value: asset.id,
                      child: Text('${asset.code} · ${asset.name}'),
                    ),
                  )
                  .toList(),
              validator: (value) => value == null ? 'Campo requerido' : null,
              onChanged: (value) => setState(() => _assetId = value),
            ),
            DropdownButtonFormField<int>(
              initialValue: _employeeId,
              decoration: const InputDecoration(labelText: 'Empleado'),
              items: widget.employees
                  .where((employee) => employee.id != null)
                  .map(
                    (employee) => DropdownMenuItem(
                      value: employee.id,
                      child: Text(employee.fullName),
                    ),
                  )
                  .toList(),
              validator: (value) => value == null ? 'Campo requerido' : null,
              onChanged: (value) => setState(() => _employeeId = value),
            ),
            TextFormField(
              controller: _assignedAtController,
              decoration: const InputDecoration(labelText: 'Fecha YYYY-MM-DD'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campo requerido';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notas'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.assignment_turned_in_outlined),
              label: const Text('Asignar'),
            ),
          ],
        ),
      ),
    );
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _AssignmentData {
  const _AssignmentData({
    required this.assignments,
    required this.assets,
    required this.employees,
  });

  final List<Assignment> assignments;
  final List<Asset> assets;
  final List<Employee> employees;
}
