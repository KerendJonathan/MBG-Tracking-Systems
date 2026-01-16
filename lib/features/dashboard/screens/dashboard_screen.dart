
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../services/permission_service.dart';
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
  final _shipmentIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermissions();
    context.read<TrackingBloc>().add(TrackingStatusSubscriptionRequested());
  }

  @override
  void dispose() {
    _shipmentIdController.dispose();
    super.dispose();
  }

  Future<void> _checkAndRequestPermissions() async {
    final permissionService = getIt<PermissionService>();
    final hasPermissions = await permissionService.hasLocationPermissions();

    if (!hasPermissions && mounted) {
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
          'MBG Tracking requires continuous location access to monitor routes and ensure accurate delivery tracking. Please grant location permissions to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final granted = await getIt<PermissionService>().requestLocationPermissions();
              if (!granted && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Location permission is required. Please enable it in settings.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }

  void _showStartTripDialog() {
    _shipmentIdController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start Trip'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _shipmentIdController,
              decoration: const InputDecoration(labelText: 'Shipment ID', border: OutlineInputBorder()),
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
              final shipmentId = _shipmentIdController.text.trim();

              if (shipmentId.isNotEmpty) {
                context.read<TrackingBloc>().add(TrackingStarted(shipmentId: shipmentId));
                Navigator.pop(dialogContext);
              } else {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Shipment ID cannot be empty.'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('MBG Tracking', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthBloc>().add(AuthSignOutRequested()),
          ),
        ],
      ),
      body: BlocConsumer<TrackingBloc, TrackingState>(
        listener: (context, state) {
          if (state.status == TrackingStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error ?? 'An unknown error occurred.'), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatusCard(state),
                const SizedBox(height: 16),
                _buildMetricsGrid(state),
                const SizedBox(height: 24),
                _buildControlButtons(context, state),
                const SizedBox(height: 16),
                _buildActionButtons(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(TrackingState state) {
    final statusColor = state.status == TrackingStatus.active ? Colors.green : Colors.grey;
    final statusText = state.status == TrackingStatus.active ? 'Tracking Active' : 'Not Tracking';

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
                  width: 16, height: 16,
                  decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Text(statusText, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600)),
              ],
            ),
            if (state.status == TrackingStatus.active) ...[
              const SizedBox(height: 16),
              _buildInfoRow('Shipment ID:', state.shipmentId ?? 'N/A'),
              const SizedBox(height: 8),
              _buildInfoRow('Vehicle ID:', state.vehicleId ?? 'Loading...'), // Show loading while fetching
              const SizedBox(height: 8),
              _buildConnectionStatus(state),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.poppins(color: Colors.grey.shade600)),
        Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildConnectionStatus(TrackingState state) {
     return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Connection:', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
        Row(
          children: [
            Icon(
              state.isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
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
    );
  }

  Widget _buildMetricsGrid(TrackingState state) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildMetricCard(
          'Speed',
          state.currentSpeed != null ? '${(state.currentSpeed! * 3.6).toStringAsFixed(1)} km/h' : '--',
          Icons.speed_rounded,
          Colors.blue,
        ),
        _buildMetricCard(
          'Battery',
          state.batteryLevel != null ? '${state.batteryLevel}%' : '--',
          Icons.battery_5_bar_rounded,
          Colors.green,
        ),
        _buildMetricCard(
          'Latitude',
          state.latitude?.toStringAsFixed(6) ?? '--',
          Icons.pin_drop_outlined,
          Colors.red,
        ),
        _buildMetricCard(
          'Longitude',
          state.longitude?.toStringAsFixed(6) ?? '--',
          Icons.pin_drop_rounded,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 36),
            Column(
              children: [
                Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade700)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value, 
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButtons(BuildContext context, TrackingState state) {
    final isTracking = state.status == TrackingStatus.active;
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isTracking ? null : _showStartTripDialog,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isTracking ? () => context.read<TrackingBloc>().add(TrackingStopped()) : null,
            icon: const Icon(Icons.stop_rounded),
            label: const Text('Stop Trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, TrackingState state) {
    final isTracking = state.status == TrackingStatus.active;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: isTracking ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QRScannerScreen())) : null,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan MBG Package'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: isTracking ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IncidentReportScreen())) : null,
          icon: const Icon(Icons.warning_amber_rounded),
          label: const Text('Report Incident'),
          style: OutlinedButton.styleFrom(
            foregroundColor: isTracking ? Colors.orange.shade800 : Colors.grey,
            side: BorderSide(color: isTracking ? Colors.orange.shade800 : Colors.grey),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
