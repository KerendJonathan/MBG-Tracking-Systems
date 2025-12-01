import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../services/permission_service.dart';
import '../../../services/offline_storage_service.dart';
import '../../../core/di/injection.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../bloc/tracking_bloc.dart';
import '../bloc/tracking_event.dart';
import '../bloc/tracking_state.dart';
import '../../scanner/screens/qr_scanner_screen.dart';
import '../../incident/screens/incident_report_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _checkAndRequestPermissions();
  }

  Future<void> _checkAndRequestPermissions() async {
    final permissionService = getIt<PermissionService>();
    final hasPermissions = await permissionService.hasLocationPermissions();

    if (!hasPermissions) {
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'MBG Tracking requires continuous location access to:\n\n'
          '• Monitor driver routes for safety\n'
          '• Ensure accurate delivery tracking\n'
          '• Comply with operational SLAs\n'
          '• Provide emergency support\n\n'
          'Please grant location permissions to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final permissionService = getIt<PermissionService>();
              final granted = await permissionService.requestLocationPermissions();

              if (dialogContext.mounted) {
                if (granted) {
                  Navigator.of(dialogContext).pop();
                } else {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Location permission is required. Please enable it in settings.',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }

  void _startTrip() {
    String shipmentId = 'SHIP-001';
    String vehicleId = 'VEH-001';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start Trip'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Shipment ID',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                shipmentId = value.isNotEmpty ? value : 'SHIP-001';
              },
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Vehicle ID',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                vehicleId = value.isNotEmpty ? value : 'VEH-001';
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TrackingBloc>().add(
                    TrackingStarted(
                      shipmentId: shipmentId,
                      vehicleId: vehicleId,
                    ),
                  );
              Navigator.pop(dialogContext);
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TrackingBloc(
        getIt<PermissionService>(),
        getIt<OfflineStorageService>(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'MBG Tracking',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                context.read<AuthBloc>().add(AuthSignOutRequested());
              },
            ),
          ],
        ),
        body: BlocBuilder<TrackingBloc, TrackingState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(state),
                  const SizedBox(height: 16),
                  _buildMetricsGrid(state),
                  const SizedBox(height: 16),
                  _buildControlButtons(context, state),
                  const SizedBox(height: 16),
                  _buildActionButtons(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusCard(TrackingState state) {
    final statusColor = state.status == TrackingStatus.active
        ? Colors.green
        : Colors.grey;
    final statusText = state.status == TrackingStatus.active
        ? 'Tracking Active'
        : 'Not Tracking';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  statusText,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (state.status == TrackingStatus.active) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Connection:',
                    style: GoogleFonts.poppins(color: Colors.grey.shade600),
                  ),
                  Row(
                    children: [
                      Icon(
                        state.isOnline ? Icons.cloud_done : Icons.cloud_off,
                        color: state.isOnline ? Colors.green : Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.isOnline ? 'Online' : 'Offline',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          color: state.isOnline ? Colors.green : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (!state.isOnline && state.offlineLogsCount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Pending sync: ${state.offlineLogsCount} logs',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.orange,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(TrackingState state) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          'Speed',
          state.currentSpeed != null
              ? '${state.currentSpeed!.toStringAsFixed(1)} m/s'
              : '--',
          Icons.speed,
          Colors.blue,
        ),
        _buildMetricCard(
          'Battery',
          state.batteryLevel != null ? '${state.batteryLevel}%' : '--',
          Icons.battery_std,
          Colors.green,
        ),
        _buildMetricCard(
          'Latitude',
          state.latitude != null
              ? state.latitude!.toStringAsFixed(6)
              : '--',
          Icons.location_on,
          Colors.red,
        ),
        _buildMetricCard(
          'Longitude',
          state.longitude != null
              ? state.longitude!.toStringAsFixed(6)
              : '--',
          Icons.location_on,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButtons(BuildContext context, TrackingState state) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: state.status == TrackingStatus.idle
                ? _startTrip
                : null,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: state.status == TrackingStatus.active
                ? () {
                    context.read<TrackingBloc>().add(TrackingStopped());
                  }
                : null,
            icon: const Icon(Icons.stop),
            label: const Text('Stop Trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QRScannerScreen()),
              );
            },
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan MBG Package'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IncidentReportScreen()),
              );
            },
            icon: const Icon(Icons.warning_amber),
            label: const Text('Report Incident'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
