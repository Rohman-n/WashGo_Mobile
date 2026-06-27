import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../utils/app_constants.dart';

class OrderPhotoDocumentationWidget extends StatefulWidget {
  final Function(File, String) onPhotoSelected; // (file, type: 'before' or 'after')
  final File? beforePhoto;
  final File? afterPhoto;
  final String? beforePhotoUrl;
  final String? afterPhotoUrl;
  final bool isLoading;

  const OrderPhotoDocumentationWidget({
    super.key,
    required this.onPhotoSelected,
    this.beforePhoto,
    this.afterPhoto,
    this.beforePhotoUrl,
    this.afterPhotoUrl,
    this.isLoading = false,
  });

  @override
  State<OrderPhotoDocumentationWidget> createState() =>
      _OrderPhotoDocumentationWidgetState();
}

class _OrderPhotoDocumentationWidgetState
    extends State<OrderPhotoDocumentationWidget> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickImage(String type) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        widget.onPhotoSelected(File(pickedFile.path), type);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        side: const BorderSide(
          color: AppConstants.borderColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.camera_alt,
                  size: 24,
                  color: AppConstants.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Dokumentasi Foto',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            Container(
              padding: const EdgeInsets.all(AppConstants.paddingSmall),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusSmall,
                ),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info,
                    size: 16,
                    color: Colors.blue[700],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ambil foto sebelum dan sesudah pengerjaan untuk dokumentasi',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Before and After Photos Grid
            Row(
              children: [
                // Before Photo
                Expanded(
                  child: _buildPhotoCard(
                    context,
                    'SEBELUM',
                    Icons.remove_red_eye,
                    Colors.orange,
                    widget.beforePhoto,
                    widget.beforePhotoUrl,
                    () => _pickImage('before'),
                  ),
                ),
                const SizedBox(width: 12),
                // After Photo
                Expanded(
                  child: _buildPhotoCard(
                    context,
                    'SESUDAH',
                    Icons.check_circle,
                    Colors.green,
                    widget.afterPhoto,
                    widget.afterPhotoUrl,
                    () => _pickImage('after'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Upload Status
            if (widget.beforePhoto != null || widget.afterPhoto != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: AppConstants.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusMedium,
                  ),
                  border: Border.all(
                    color: AppConstants.successColor.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 20,
                      color: AppConstants.successColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Foto telah dipilih dan siap untuk diupload',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppConstants.successColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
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

  Widget _buildPhotoCard(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    File? photoFile,
    String? photoUrl,
    VoidCallback onTap,
  ) {
    bool hasPhoto = photoFile != null || photoUrl != null;

    return GestureDetector(
      onTap: widget.isLoading ? null : onTap,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: hasPhoto ? Colors.transparent : color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(
            color: hasPhoto ? color : color.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Photo Display or Placeholder
            if (hasPhoto)
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusMedium - 2,
                ),
                child: photoFile != null
                    ? Image.file(
                        photoFile,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      )
                    : Image.network(
                        photoUrl!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: color.withOpacity(0.1),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error,
                                  size: 32,
                                  color: color,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Gagal memuat',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              )
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 40,
                    color: color,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: color,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap untuk ambil foto',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: color.withOpacity(0.7),
                        ),
                  ),
                ],
              ),

            // Loading indicator
            if (widget.isLoading)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusMedium - 2,
                  ),
                ),
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),

            // Edit button (if photo exists)
            if (hasPhoto && !widget.isLoading)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.5),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(6),
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

