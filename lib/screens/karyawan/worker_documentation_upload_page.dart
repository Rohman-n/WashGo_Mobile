import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../config/app_colors.dart';
import '../../config/api_config.dart';
import '../../services/storage_service.dart';
import 'worker_dashboard_page_v2.dart';

class WorkerDocumentationUploadPage extends StatefulWidget {
  final String orderId;

  const WorkerDocumentationUploadPage({
    super.key,
    required this.orderId,
  });

  @override
  State<WorkerDocumentationUploadPage> createState() =>
      _WorkerDocumentationUploadPageState();
}

class _WorkerDocumentationUploadPageState
    extends State<WorkerDocumentationUploadPage> {
  final _picker = ImagePicker();
  final _notesController = TextEditingController();
  final _storageService = StorageService();
  
  final List<File> _beforePhotos = [];
  final List<File> _afterPhotos = [];
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isBefore) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          if (isBefore) {
            if (_beforePhotos.length < 3) {
              _beforePhotos.add(File(image.path));
            }
          } else {
            if (_afterPhotos.length < 3) {
              _afterPhotos.add(File(image.path));
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removePhoto(bool isBefore, int index) {
    setState(() {
      if (isBefore) {
        _beforePhotos.removeAt(index);
      } else {
        _afterPhotos.removeAt(index);
      }
    });
  }

  bool get _canSubmit =>
      _beforePhotos.isNotEmpty && _afterPhotos.isNotEmpty && !_isUploading;

  Future<void> _submitDocumentation() async {
    if (!_canSubmit) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    try {
      final token = await _storageService.getWorkerToken();
      final dio = Dio();

      final formData = FormData();

      // Add before photos
      for (var i = 0; i < _beforePhotos.length; i++) {
        formData.files.add(MapEntry(
          'before_photos[]',
          await MultipartFile.fromFile(
            _beforePhotos[i].path,
            filename: 'before_$i.jpg',
          ),
        ));
      }

      // Add after photos
      for (var i = 0; i < _afterPhotos.length; i++) {
        formData.files.add(MapEntry(
          'after_photos[]',
          await MultipartFile.fromFile(
            _afterPhotos[i].path,
            filename: 'after_$i.jpg',
          ),
        ));
      }

      // Add notes
      if (_notesController.text.isNotEmpty) {
        formData.fields.add(MapEntry('notes', _notesController.text));
      }

      final response = await dio.post(
        '${ApiConfig.baseUrl}/api/worker/orders/${widget.orderId}/documentation',
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
        onSendProgress: (sent, total) {
          setState(() {
            _uploadProgress = sent / total;
          });
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Update status to completed
        await dio.patch(
          '${ApiConfig.baseUrl}/api/worker/orders/${widget.orderId}/status',
          data: {'status': 'completed'},
          options: Options(
            headers: {'Authorization': 'Bearer $token'},
          ),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Dokumentasi berhasil dikirim!'),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate back to dashboard and clear stack
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const WorkerDashboardPageV2(),
            ),
            (route) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim dokumentasi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Dokumentasi Pengerjaan',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPhotoSection(
              title: 'Foto Sebelum Pengerjaan',
              photos: _beforePhotos,
              isBefore: true,
            ),
            const SizedBox(height: 24),
            _buildPhotoSection(
              title: 'Foto Setelah Pengerjaan',
              photos: _afterPhotos,
              isBefore: false,
            ),
            const SizedBox(height: 24),
            _buildNotesSection(),
            const SizedBox(height: 24),
            if (_isUploading) _buildUploadProgress(),
            const SizedBox(height: 16),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection({
    required String title,
    required List<File> photos,
    required bool isBefore,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemCount: photos.length < 3 ? photos.length + 1 : 3,
            itemBuilder: (context, index) {
              if (index < photos.length) {
                return _buildPhotoThumbnail(photos[index], isBefore, index);
              } else {
                return _buildAddPhotoButton(isBefore);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail(File photo, bool isBefore, int index) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: FileImage(photo),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.all(4),
            ),
            onPressed: () => _removePhoto(isBefore, index),
          ),
        ),
      ],
    );
  }

  Widget _buildAddPhotoButton(bool isBefore) {
    return InkWell(
      onTap: () => _pickImage(isBefore),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[400]!, width: 2, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 40, color: Colors.grey[600]),
            const SizedBox(height: 8),
            Text(
              'Tambah Foto',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan Pengerjaan (Opsional)',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 4,
            maxLength: 300,
            decoration: InputDecoration(
              hintText: 'Tambahkan catatan jika diperlukan...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadProgress() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: _uploadProgress,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          'Mengunggah... ${(_uploadProgress * 100).toStringAsFixed(0)}%',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _canSubmit ? _submitDocumentation : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        disabledBackgroundColor: Colors.grey[300],
      ),
      child: Text(
        _isUploading ? 'Mengunggah...' : 'Selesaikan & Kirim',
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
