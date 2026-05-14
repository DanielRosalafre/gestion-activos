import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../models/employee.dart';
import '../widgets/empty_state.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  late Future<List<Employee>> _employeesFuture;

  @override
  void initState() {
    super.initState();
    _employeesFuture = _loadEmployees();
  }

  Future<List<Employee>> _loadEmployees() async {
    final data = await widget.apiClient.getList('/employees');
    return data
        .map((item) => Employee.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void _refresh() {
    setState(() {
      _employeesFuture = _loadEmployees();
    });
  }

  Future<void> _openCreateEmployee() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EmployeeForm(apiClient: widget.apiClient),
    );
    if (created == true) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Employee>>(
        future: _employeesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: 'No se pudieron cargar los empleados',
              message: snapshot.error.toString(),
              actionLabel: 'Reintentar',
              onAction: _refresh,
            );
          }

          final employees = snapshot.data!;
          if (employees.isEmpty) {
            return EmptyState(
              icon: Icons.badge_outlined,
              title: 'Sin empleados registrados',
              message: 'Agrega empleados para poder asignar activos.',
              actionLabel: 'Nuevo empleado',
              onAction: _openCreateEmployee,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: employees.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final employee = employees[index];
                return Card(
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(employee.fullName),
                    subtitle: Text('${employee.department} · ${employee.email}'),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateEmployee,
        icon: const Icon(Icons.add),
        label: const Text('Empleado'),
      ),
    );
  }
}

class _EmployeeForm extends StatefulWidget {
  const _EmployeeForm({required this.apiClient});

  final ApiClient apiClient;

  @override
  State<_EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends State<_EmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _departmentController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final employee = Employee(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        department: _departmentController.text.trim(),
      );
      await widget.apiClient.post('/employees', employee.toJson());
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
            Text('Nuevo empleado', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _requiredField(_nameController, 'Nombre completo'),
            _requiredField(_emailController, 'Email'),
            _requiredField(_departmentController, 'Departamento'),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  TextFormField _requiredField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Campo requerido';
        }
        return null;
      },
    );
  }
}
