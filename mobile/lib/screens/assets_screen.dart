import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../models/asset.dart';
import '../widgets/empty_state.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  late Future<List<Asset>> _assetsFuture;

  @override
  void initState() {
    super.initState();
    _assetsFuture = _loadAssets();
  }

  Future<List<Asset>> _loadAssets() async {
    final data = await widget.apiClient.getList('/assets');
    return data
        .map((item) => Asset.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void _refresh() {
    setState(() {
      _assetsFuture = _loadAssets();
    });
  }

  Future<void> _openCreateAsset() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AssetForm(apiClient: widget.apiClient),
    );
    if (created == true) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Asset>>(
        future: _assetsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: 'No se pudieron cargar los activos',
              message: snapshot.error.toString(),
              actionLabel: 'Reintentar',
              onAction: _refresh,
            );
          }

          final assets = snapshot.data!;
          if (assets.isEmpty) {
            return EmptyState(
              icon: Icons.devices_other_outlined,
              title: 'Sin activos registrados',
              message: 'Crea el primer activo para empezar el inventario.',
              actionLabel: 'Nuevo activo',
              onAction: _openCreateAsset,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: assets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final asset = assets[index];
                return Card(
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(Icons.devices_other_outlined),
                    title: Text(asset.name),
                    subtitle: Text('${asset.code} · ${asset.category}'),
                    trailing: Chip(label: Text(asset.status.label)),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateAsset,
        icon: const Icon(Icons.add),
        label: const Text('Activo'),
      ),
    );
  }
}

class _AssetForm extends StatefulWidget {
  const _AssetForm({required this.apiClient});

  final ApiClient apiClient;

  @override
  State<_AssetForm> createState() => _AssetFormState();
}

class _AssetFormState extends State<_AssetForm> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _serialController = TextEditingController();
  final _locationController = TextEditingController();
  final _purchaseDateController = TextEditingController();
  final _purchaseValueController = TextEditingController();
  AssetStatus _status = AssetStatus.available;
  bool _isSaving = false;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _serialController.dispose();
    _locationController.dispose();
    _purchaseDateController.dispose();
    _purchaseValueController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final asset = Asset(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        serialNumber: _emptyToNull(_serialController.text),
        location: _emptyToNull(_locationController.text),
        purchaseDate: _emptyToNull(_purchaseDateController.text),
        purchaseValue: double.tryParse(_purchaseValueController.text.trim()),
        status: _status,
      );
      await widget.apiClient.post('/assets', asset.toJson());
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
            Text('Nuevo activo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _requiredField(_codeController, 'Codigo'),
            _requiredField(_nameController, 'Nombre'),
            _requiredField(_categoryController, 'Categoria'),
            TextFormField(
              controller: _serialController,
              decoration: const InputDecoration(labelText: 'Numero de serie'),
            ),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Ubicacion'),
            ),
            TextFormField(
              controller: _purchaseDateController,
              decoration: const InputDecoration(labelText: 'Fecha compra YYYY-MM-DD'),
            ),
            TextFormField(
              controller: _purchaseValueController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Valor compra'),
            ),
            DropdownButtonFormField<AssetStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: AssetStatus.values
                  .map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _status = value!),
            ),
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

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
