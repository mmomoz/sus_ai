import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../constants/app_constants.dart';
import '../../exceptions/app_exception.dart';
import '../../utils/app_logger.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage;
  static const _uuid = Uuid();

  FirebaseStorageService(this._storage);

  Future<String> uploadProfilePhoto(String userId, File file) =>
      _upload(file, '${AppConstants.storageProfilePath}/$userId.jpg');

  Future<String> uploadVoiceAudio(String requestId, File file) =>
      _upload(file, '${AppConstants.storageAudioPath}/$requestId.m4a');

  Future<String> uploadQrCode(String appointmentId, List<int> bytes) =>
      _uploadBytes(bytes, '${AppConstants.storageQrPath}/$appointmentId.png', 'image/png');

  Future<String> uploadDocument(String userId, File file, String docType) {
    final ext = file.path.split('.').last;
    return _upload(
      file,
      '${AppConstants.storageDocumentsPath}/$userId/${docType}_${_uuid.v4()}.$ext',
    );
  }

  Future<void> deleteFile(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
    } catch (e) {
      AppLogger.w('Storage delete failed (may not exist)', e);
    }
  }

  Future<String> _upload(File file, String path) async {
    try {
      final ref = _storage.ref(path);
      final task = await ref.putFile(file);
      final url = await task.ref.getDownloadURL();
      AppLogger.firebase('Uploaded: $path');
      return url;
    } on FirebaseException catch (e) {
      throw StorageException(
        message: 'Error al subir archivo: ${e.message}',
        code: e.code,
        originalError: e,
      );
    }
  }

  Future<String> _uploadBytes(List<int> bytes, String path, String contentType) async {
    try {
      final ref = _storage.ref(path);
      final metadata = SettableMetadata(contentType: contentType);
      final task = await ref.putData(Uint8List.fromList(bytes), metadata);
      return await task.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException(
        message: 'Error al subir datos: ${e.message}',
        code: e.code,
        originalError: e,
      );
    }
  }
}
