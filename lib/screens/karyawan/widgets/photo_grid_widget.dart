import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../utils/app_constants.dart';

class PhotoGridWidget extends StatelessWidget {
  final String label;
  final List<File> photos;
  final Function(File) onPhotoAdded;
  final Function(int) onPhotoDeleted;
  final bool isLoading;

  const PhotoGridWidget({
    super.key,
    required this.label,
    required this.photos,
    required this.onPhotoAdded,
    required this.onPhotoDeleted,
    this.isLoading = false,
  });

  Future<void> _pickImage(BuildContext context) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        onPhotoAdded(File(image.path));
      }
    } catch (e) {
      if (context.mounted) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
          ),
        ),

        // Photo Grid (2 columns)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppConstants.paddingMedium,
            crossAxisSpacing: AppConstants.paddingMedium,
            childAspectRatio: 1.0,
          ),
          itemCount: 4, // 2 columns × flexible rows
          itemBuilder: (context, index) {
            final hasPhoto = index < photos.length;

            return _buildPhotoCard(
              context,
              index,
              hasPhoto,
              hasPhoto ? photos[index] : null,
            );
          },
        ),
      ],
    );
  }

  Widget _buildPhotoCard(
    BuildContext context,
    int index,
    bool hasPhoto,
    File? photoFile,
  ) {
    return Stack(
      children: [
        // Photo Card Container
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            border: Border.all(
              color: AppConstants.primaryColor.withOpacity(0.3),
              width: 2,
            ),
            color: hasPhoto ? Colors.transparent : Colors.grey[100],
          ),
          child: InkWell(
            onTap: isLoading ? null : () => _pickImage(context),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            child: hasPhoto
                ? _buildPhotoPreview(photoFile!)
                : _buildEmptyPlaceholder(),
          ),
        ),

        // Delete Button (visible only if photo exists)
        if (hasPhoto)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: isLoading ? null : () => onPhotoDeleted(index),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppConstants.errorColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),

        // Loading Overlay
        if (isLoading)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
              color: Colors.black.withOpacity(0.4),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhotoPreview(File photoFile) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        image: DecorationImage(
          image: FileImage(photoFile),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppConstants.successColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.camera_alt,
          size: 48,
          color: AppConstants.primaryColor.withOpacity(0.5),
        ),
        const SizedBox(height: 12),
        Text(
          'Tap untuk\nambil foto',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: AppConstants.textSecondary.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

