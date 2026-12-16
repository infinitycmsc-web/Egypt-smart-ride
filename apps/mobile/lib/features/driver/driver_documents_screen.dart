import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/cloudinary_config.dart';
import '../../core/design_system.dart';
import '../../data/cloudinary_uploader.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/firestore_ride_service.dart';

/// مستندات السائق: بيانات + صورتين إلزاميتين (الرخصة والعربية).
/// الصور تترفع على Cloudinary، والاعتماد بيتقفل لحد ما الصورتين موجودين.
class DriverDocumentsScreen extends StatefulWidget {
  const DriverDocumentsScreen({super.key});

  @override
  State<DriverDocumentsScreen> createState() => _DriverDocumentsScreenState();
}

class _DriverDocumentsScreenState extends State<DriverDocumentsScreen> {
  final FirestoreRideService _service = FirestoreRideService();
  final CloudinaryUploader _uploader = const CloudinaryUploader();
  final ImagePicker _picker = ImagePicker();

  final _name = TextEditingController();
  final _vehicle = TextEditingController();
  final _plate = TextEditingController();
  final _license = TextEditingController();
  final _nationalId = TextEditingController();

  String? _licensePhotoUrl;
  String? _carPhotoUrl;
  bool _uploadingLicense = false;
  bool _uploadingCar = false;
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

  Future<void> _pickPhoto({required bool isLicense}) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() {
      if (isLicense) {
        _uploadingLicense = true;
      } else {
        _uploadingCar = true;
      }
      _error = null;
    });
    try {
      final url = await _uploader.uploadImage(
        file: File(picked.path),
        publicIdPrefix: isLicense ? 'license' : 'car',
      );
      if (!mounted) return;
      setState(() {
        if (isLicense) {
          _licensePhotoUrl = url;
        } else {
          _carPhotoUrl = url;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'مقدرناش نرفع الصورة. جرب تاني.');
      debugPrint('cloudinary upload failed: $error');
    } finally {
      if (mounted) {
        setState(() {
          if (isLicense) {
            _uploadingLicense = false;
          } else {
            _uploadingCar = false;
          }
        });
      }
    }
  }

  bool get _photosReady =>
      (_licensePhotoUrl?.isNotEmpty ?? false) && (_carPhotoUrl?.isNotEmpty ?? false);

  Future<void> _submit() async {
    if (!_photosReady) {
      setState(() => _error = 'لازم صورة الرخصة وصورة العربية قبل الإرسال.');
      return;
    }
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
        licensePhotoUrl: _licensePhotoUrl!,
        carPhotoUrl: _carPhotoUrl!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اترفعت. مستني اعتماد الإدارة.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'مقدرناش نحفظ المستندات. جرب تاني.');
      debugPrint('submit documents failed: $error');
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
          final savedLicense = profile?['licensePhotoUrl'] as String?;
          final savedCar = profile?['carPhotoUrl'] as String?;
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
                            : status == 'rejected'
                                ? 'مستنداتك اترفضت'
                                : 'ارفع مستنداتك',
                    style: AppType.section.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    status == 'approved'
                        ? 'تقدر تفعّل الاستقبال وتستقبل طلبات'
                        : status == 'rejected'
                            ? 'عدّل البيانات أو الصور وارفع تاني، وهترجع للمراجعة'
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
                const SizedBox(height: AppSpacing.md),
                _photoTile(
                  title: 'صورة رخصة القيادة',
                  url: _licensePhotoUrl ?? savedLicense,
                  uploading: _uploadingLicense,
                  onPick: () => _pickPhoto(isLicense: true),
                ),
                const SizedBox(height: AppSpacing.sm),
                _photoTile(
                  title: 'صورة العربية',
                  url: _carPhotoUrl ?? savedCar,
                  uploading: _uploadingCar,
                  onPick: () => _pickPhoto(isLicense: false),
                ),
                if (!_photosReady && (_licensePhotoUrl == null || _carPhotoUrl == null))
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      _missingMessage(savedLicense, savedCar),
                      style: AppType.caption.copyWith(color: AppColors.danger),
                    ),
                  ),
                if (!CloudinaryConfig.isConfigured)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      'رفع الصور محتاج إعداد Cloudinary.',
                      style: AppType.caption.copyWith(color: AppColors.inkMuted),
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _error!,
                    style: AppType.caption.copyWith(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _saving || !_photosReady ? null : _submit,
                  child: Text(_saving ? '...' : 'ارفع المستندات'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  String _missingMessage(String? savedLicense, String? savedCar) {
    final licenseMissing =
        (_licensePhotoUrl ?? savedLicense)?.isNotEmpty != true;
    final carMissing = (_carPhotoUrl ?? savedCar)?.isNotEmpty != true;
    if (licenseMissing && carMissing) {
      return 'ناقص: صورة الرخصة وصورة العربية.';
    }
    if (licenseMissing) return 'ناقص: صورة رخصة القيادة.';
    if (carMissing) return 'ناقص: صورة العربية.';
    return '';
  }

  Widget _photoTile({
    required String title,
    required String? url,
    required bool uploading,
    required VoidCallback onPick,
  }) {
    final hasPhoto = url?.isNotEmpty ?? false;
    return Card(
      child: ListTile(
        leading: hasPhoto
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(url!, width: 48, height: 48, fit: BoxFit.cover),
              )
            : const Icon(Icons.add_a_photo_outlined, color: AppColors.navy),
        title: Text(title, style: AppType.body.copyWith(color: AppColors.ink)),
        subtitle: Text(
          uploading
              ? 'بيرفع...'
              : hasPhoto
                  ? 'تم الرفع'
                  : 'ناقصة',
          style: AppType.caption.copyWith(
            color: hasPhoto ? AppColors.success : AppColors.danger,
          ),
        ),
        trailing: TextButton(
          onPressed: uploading ? null : onPick,
          child: Text(hasPhoto ? 'تغيير' : 'اختيار'),
        ),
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
