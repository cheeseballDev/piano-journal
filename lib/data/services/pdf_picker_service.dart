import 'package:file_picker/file_picker.dart';

class PdfPickerService {
  const PdfPickerService();

  static const List<String> _allowedExtensions = ['pdf'];

  Future<List<PlatformFile>> pickPdfs() {
    return FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions,
    );
  }

  Future<void> clearTemporaryFiles() {
    return FilePicker.clearTemporaryFiles();
  }
}
