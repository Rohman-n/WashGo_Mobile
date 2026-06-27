import 'package:flutter/material.dart';
import 'dart:io';
import '../../models/order.dart';
import '../../utils/app_constants.dart';
import 'widgets/photo_grid_widget.dart';

class WorkDocumentationUploadPage extends StatefulWidget {
  final Order order;
  final VoidCallback? onUploadSuccess;

  const WorkDocumentationUploadPage({
    super.key,
    required this.order,
    this.onUploadSuccess,
  });

  @override
  State<WorkDocumentationUploadPage> createState() =>
      _WorkDocumentationUploadPageState();
}

class _WorkDocumentationUploadPageState
    extends State<WorkDocumentationUploadPage> {
  // Photo state
  final List<File> _beforePhotos = [];
  final List<File> _afterPhotos = [];

  // Notes state
  final TextEditingController _notesController = TextEditingController();

  // Upload state
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  bool _uploadSuccess = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    // Validation
    if (_beforePhotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal 1 foto SEBELUM pengerjaan diperlukan'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    if (_afterPhotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal 1 foto SESUDAH pengerjaan diperlukan'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      // TODO: Backend integration
      // Step 1: Prepare multipart request
      // Step 2: Add photos to request
      // Step 3: Add notes if provided
      // Step 4: Send to backend (POST /api/worker/orders/{id}/documentation)
      // Step 5: Track upload progress
      
      // Simulate upload with progress
      for (double i = 0; i <= 1.0; i += 0.1) {
        await Future.delayed(const Duration(milliseconds: 200));
        setState(() => _uploadProgress = i);
      }

      if (mounted) {
        setState(() => _uploadSuccess = true);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Dokumentasi berhasil dikirim'),
            backgroundColor: AppConstants.successColor,
            duration: Duration(seconds: 2),
          ),
        );

        // Call success callback
        widget.onUploadSuccess?.call();

        // Navigate back after delay
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim dokumentasi: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  bool _isSubmitEnabled() {
    return _beforePhotos.isNotEmpty && _afterPhotos.isNotEmpty && !_isUploading;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Dokumentasi'),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== ORDER INFO HEADER =====
              _buildOrderHeader(context),
              const SizedBox(height: 24),

              // ===== BEFORE PHOTOS SECTION =====
              PhotoGridWidget(
                label: 'Foto Sebelum Pengerjaan',
                photos: _beforePhotos,
                onPhotoAdded: (file) {
                  setState(() => _beforePhotos.add(file));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Foto sebelum ditambahkan'),
                      backgroundColor: AppConstants.successColor,
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                onPhotoDeleted: (index) {
                  setState(() => _beforePhotos.removeAt(index));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Foto dihapus'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                isLoading: _isUploading,
              ),
              const SizedBox(height: 24),

              // ===== AFTER PHOTOS SECTION =====
              PhotoGridWidget(
                label: 'Foto Sesudah Pengerjaan',
                photos: _afterPhotos,
                onPhotoAdded: (file) {
                  setState(() => _afterPhotos.add(file));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Foto sesudah ditambahkan'),
                      backgroundColor: AppConstants.successColor,
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                onPhotoDeleted: (index) {
                  setState(() => _afterPhotos.removeAt(index));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Foto dihapus'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                isLoading: _isUploading,
              ),
              const SizedBox(height: 24),

              // ===== WORK NOTES SECTION =====
              _buildNotesSection(context),
              const SizedBox(height: 24),

              // ===== PHOTO COUNTER =====
              _buildPhotoCounter(context),
              const SizedBox(height: 24),

              // ===== UPLOAD PROGRESS =====
              if (_isUploading) _buildProgressIndicator(),
              const SizedBox(height: 20),

              // ===== SUBMIT BUTTON =====
              _buildSubmitButton(context),
              const SizedBox(height: 12),

              // ===== CANCEL BUTTON =====
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _isUploading ? null : () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        side: const BorderSide(
          color: AppConstants.borderColor,
          width: 1,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppConstants.primaryColor.withOpacity(0.1),
              AppConstants.accentColor.withOpacity(0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pesanan #${widget.order.id}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.order.customerName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppConstants.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            // Status indicator
            if (_uploadSuccess)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.successColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: AppConstants.successColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Terkirim',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppConstants.successColor,
                            fontWeight: FontWeight.bold,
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

  Widget _buildNotesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catatan Pengerjaan (Opsional)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            border: Border.all(
              color: AppConstants.borderColor,
              width: 1,
            ),
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 4,
            minLines: 3,
            enabled: !_isUploading,
            decoration: InputDecoration(
              hintText: 'Tambahkan catatan khusus tentang pengerjaan...',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(AppConstants.paddingMedium),
              hintStyle: TextStyle(
                color: AppConstants.textSecondary.withOpacity(0.5),
              ),
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoCounter(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildCounterCard(
            context,
            'Foto Sebelum',
            _beforePhotos.length,
            AppConstants.primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCounterCard(
            context,
            'Foto Sesudah',
            _afterPhotos.length,
            AppConstants.accentColor,
          ),
        ),
      ],
    );
  }

  Widget _buildCounterCard(
    BuildContext context,
    String label,
    int count,
    Color color,
  ) {
    final isValid = count > 0;

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        color: color.withOpacity(0.1),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isValid ? Icons.check_circle : Icons.camera_alt,
                size: 20,
                color: isValid ? AppConstants.successColor : color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppConstants.textSecondary,
                        fontSize: 12,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          child: LinearProgressIndicator(
            value: _uploadProgress,
            minHeight: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              AppConstants.successColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Mengunggah: ${(_uploadProgress * 100).toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppConstants.textSecondary,
              ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isSubmitEnabled() ? _handleUpload : null,
        icon: _isUploading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.check_circle),
        label: Text(_isUploading ? 'Mengirim...' : 'Selesaikan & Kirim'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.successColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[400],
          disabledForegroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.paddingMedium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppConstants.borderRadiusMedium,
            ),
          ),
        ),
      ),
    );
  }
}
