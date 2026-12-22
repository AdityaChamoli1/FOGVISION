import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_theme.dart';
import '../../camera/presentation/live_camera_screen.dart';
import '../../location/location_status.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _locationService = LocationService();
  String _locationText = 'Location has not been checked';
  bool _checkingLocation = false;

  Future<void> _checkLocation() async {
    setState(() {
      _checkingLocation = true;
      _locationText = 'Checking GPS…';
    });
    final status = await _locationService.getCurrentStatus();
    if (!mounted) return;
    setState(() {
      _checkingLocation = false;
      _locationText = _formatLocation(status);
    });
  }

  String _formatLocation(LocationStatus status) {
    final Position? position = status.position;
    if (position == null) return status.message;
    return '${position.latitude.toStringAsFixed(4)}, '
        '${position.longitude.toStringAsFixed(4)}';
  }

  void _openCamera() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LiveCameraScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
              sliver: SliverList.list(
                children: [
                  _header(),
                  const SizedBox(height: 32),
                  _hero(),
                  const SizedBox(height: 18),
                  _safetyNote(),
                  const SizedBox(height: 26),
                  _sectionTitle('DRIVE READINESS', 'Live device status'),
                  const SizedBox(height: 12),
                  _locationCard(),
                  const SizedBox(height: 12),
                  _serviceCard(
                    icon: Icons.cloud_outlined,
                    title: 'Weather & visibility',
                    detail: 'Weather provider not connected',
                    footnote: 'No visibility reading is available yet.',
                    iconColor: AppColors.blue,
                  ),
                  const SizedBox(height: 12),
                  _serviceCard(
                    icon: Icons.route_outlined,
                    title: 'Navigation',
                    detail: 'Maps integration not configured',
                    footnote: 'A route and turn instructions are not available.',
                    iconColor: AppColors.cyan,
                  ),
                  const SizedBox(height: 25),
                  _sectionTitle('VISION TOOLS', 'On-device camera foundation'),
                  const SizedBox(height: 12),
                  _visionCard(),
                  const SizedBox(height: 28),
                  const Center(
                    child: Text(
                      'Keep your attention on the road. Set up before driving.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [AppColors.cyan, AppColors.blue],
              ),
            ),
            child: const Icon(Icons.visibility_rounded, color: Color(0xFF07151B)),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FOGVISION',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  fontSize: 15,
                ),
              ),
              Text('See better. Navigate smarter.',
                  style: TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: AppColors.cyan, size: 14),
                SizedBox(width: 5),
                Text('LOCAL', style: TextStyle(fontSize: 10, letterSpacing: 1)),
              ],
            ),
          ),
        ],
      );

  Widget _hero() => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF142B37), Color(0xFF101821), Color(0xFF101720)],
          ),
          border: Border.all(color: const Color(0xFF294955)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow(icon: Icons.radar_rounded, label: 'DRIVING VISIBILITY'),
            const SizedBox(height: 19),
            Text('A clearer view\nstarts here.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 30,
                      height: 1.12,
                    )),
            const SizedBox(height: 10),
            const Text(
              'Open the camera to preview a local contrast assist. It cannot see through fog.',
              style: TextStyle(color: Color(0xFFB6C5CF), height: 1.45),
            ),
            const SizedBox(height: 21),
            FilledButton.icon(
              onPressed: _openCamera,
              icon: const Icon(Icons.videocam_outlined),
              label: const Text('Open live camera'),
            ),
          ],
        ),
      );

  Widget _safetyNote() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF261D11),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF59411D)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 19),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Use only while parked. Enhancement can change image appearance and may hide detail.',
                style: TextStyle(color: Color(0xFFE8C98E), fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ),
      );

  Widget _sectionTitle(String title, String subtitle) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title,
              style: const TextStyle(
                color: AppColors.cyan,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              )),
          const Spacer(),
          Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 10)),
        ],
      );

  Widget _locationCard() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            const _IconTile(icon: Icons.my_location_rounded, color: AppColors.cyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('GPS location',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(_locationText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: _checkingLocation ? null : _checkLocation,
              child: _checkingLocation
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Check'),
            ),
          ],
        ),
      );

  Widget _serviceCard({
    required IconData icon,
    required String title,
    required String detail,
    required String footnote,
    required Color iconColor,
  }) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            _IconTile(icon: icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(detail, style: const TextStyle(color: AppColors.warning, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text(footnote, style: const TextStyle(color: AppColors.muted, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _visionCard() => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: const Row(
          children: [
            _IconTile(icon: Icons.tune_rounded, color: AppColors.cyan),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contrast assist',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  SizedBox(height: 4),
                  Text('Local display treatment · no AI model',
                      style: TextStyle(color: AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      );
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: AppColors.cyan, size: 16),
          const SizedBox(width: 7),
          Text(label,
              style: const TextStyle(
                color: AppColors.cyan,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              )),
        ],
      );
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: color, size: 19),
      );
}
