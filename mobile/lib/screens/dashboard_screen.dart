import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../models/summary.dart';
import '../widgets/empty_state.dart';
import '../widgets/metric_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<AssetSummary> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _loadSummary();
  }

  Future<AssetSummary> _loadSummary() async {
    final data = await widget.apiClient.getMap('/reports/summary');
    return AssetSummary.fromJson(data);
  }

  void _refresh() {
    setState(() {
      _summaryFuture = _loadSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: FutureBuilder<AssetSummary>(
        future: _summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: 'No se pudo cargar el resumen',
              message: snapshot.error.toString(),
              actionLabel: 'Reintentar',
              onAction: _refresh,
            );
          }

          final summary = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Resumen operativo',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width > 520 ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  MetricCard(
                    label: 'Activos',
                    value: summary.totalAssets,
                    icon: Icons.inventory_2_outlined,
                  ),
                  MetricCard(
                    label: 'Empleados',
                    value: summary.totalEmployees,
                    icon: Icons.badge_outlined,
                  ),
                  MetricCard(
                    label: 'Asignaciones',
                    value: summary.activeAssignments,
                    icon: Icons.person_pin_circle_outlined,
                  ),
                  MetricCard(
                    label: 'Valor total',
                    value: summary.totalAssetValue.round(),
                    icon: Icons.payments_outlined,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
