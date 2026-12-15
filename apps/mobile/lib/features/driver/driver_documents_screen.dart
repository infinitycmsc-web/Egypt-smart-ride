import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/firestore_ride_service.dart';

/// مستندات السائق: تترفع لـFirestore، وتفضل الحالة pending لحد اعتماد الإدارة.
class DriverDocumentsScreen extends StatefulWidget {
  const DriverDocumentsScreen({super.key});

  @override
  State<DriverDocumentsScreen> createState() => _DriverDocumentsScreenState();
}

class _DriverDocumentsScreenState extends State<DriverDocumentsScreen> {
  final FirestoreRideService _service = FirestoreRideService();
  final _name = TextEditingController();
  final _vehicle = TextEditingController();
  final _plate = TextEditingController();
  final _license = TextEditingController();
  final _nationalId = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _vehicle.dispose();
    _plate.dispose();
    _license.dispose();
    _nationalId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.submitDriverDocuments(
        name: _name.text.trim(),
        vehicleModel: _vehicle.text.trim(),
        plate: _plate.text.trim(),
        licenseNumber: _license.text.trim(),
        nationalId: _nationalId.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اترفعت. مستني اعتماد الإدارة.')),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مستندات السائق')),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _service.watchDriverProfile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final status = profile?['status'] as String?;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                color: status == 'approved'
                    ? AppColors.success.withValues(alpha: 0.12)
                    : AppColors.yellow.withValues(alpha: 0.14),
                child: ListTile(
                  leading: Icon(
                    status == 'approved'
                        ? Icons.verified
                        : Icons.hourglass_empty,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    status == 'approved'
                        ? 'حسابك معتمد'
                        : status == 'pending'
                            ? 'مستنداتك تحت المراجعة'
                            : 'ارفع مستنداتك',
                    style: AppType.section.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    status == 'approved'
                        ? 'تقدر تفعّل الاستقبال وتستقبل طلبات'
                        : 'الاعتماد بيتم من لوحة الإدارة',
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (!FirebaseBootstrap.ready)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      'Firebase مش شغال، الرفع مش متاح دلوقتي.',
                      style: AppType.body.copyWith(color: AppColors.danger),
                    ),
                  ),
                )
              else ...[
                _field(_name, 'الاسم كما في البطاقة'),
                _field(_vehicle, 'نوع العربية وموديلها'),
                _field(_plate, 'رقم اللوحة'),
                _field(_license, 'رقم رخصة القيادة'),
                _field(_nationalId, 'الرقم القومي'),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _error!,
                    style: AppType.caption.copyWith(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(_saving ? '...' : 'ارفع المستندات'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hint),
        ),
      );
}
