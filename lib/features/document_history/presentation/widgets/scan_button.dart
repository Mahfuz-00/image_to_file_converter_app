import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:simplest_document_scanner/simplest_document_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../domain/entities/document.dart';
import '../bloc/document_bloc.dart';

class ScanButton extends StatelessWidget {
  const ScanButton({super.key});

  /// Helper to ask user for a filename
  Future<String?> _promptForFileName(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Document'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter document name',
            labelText: 'File Name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _openSettingsSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () => openAppSettings(),
        ),
      ),
    );
  }

  Future<bool> _checkPermissions(BuildContext context) async {
    final storageStatus = await Permission.manageExternalStorage.status;
    if (storageStatus.isPermanentlyDenied) {
      _openSettingsSnack(context, 'Storage permission required to save files.');
      return false;
    }
    if (!storageStatus.isGranted) {
      final res = await Permission.manageExternalStorage.request();
      if (!res.isGranted) return false;
    }

    final photosPermission = Platform.isAndroid ? Permission.photos : Permission.photos;
    final photoStatus = await photosPermission.status;
    if (photoStatus.isPermanentlyDenied) {
      _openSettingsSnack(context, 'Gallery permission required to pick images.');
      return false;
    }
    if (!photoStatus.isGranted) {
      final res = await photosPermission.request();
      if (!res.isGranted) return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: const Color(0xFF1A73E8),
      child: const Icon(Icons.document_scanner),
      onPressed: () async {
        final hasPermission = await _checkPermissions(context);
        if (!hasPermission) return;

        try {
          final scannedDoc = await SimplestDocumentScanner.scanDocuments(
            options: const DocumentScannerOptions(
              maxPages: 20,
              returnJpegs: true,
              returnPdf: true,
              allowGalleryImport: true,
              jpegQuality: 0.9,
            ),
          );

          if (scannedDoc == null) return;

          if (!context.mounted) return;

          // 1. Ask user for a name
          final customName = await _promptForFileName(context);

          final now = DateTime.now();
          final bloc = context.read<DocumentBloc>();
          final appDir = await getApplicationDocumentsDirectory();

          // 2. Determine base name
          final String baseName = (customName != null && customName.isNotEmpty)
              ? customName
              : 'Scanned_${now.millisecondsSinceEpoch}';

          if (scannedDoc.hasPdf && scannedDoc.pdfBytes != null) {
            final pdfPath = p.join(appDir.path, '$baseName.pdf');
            final pdfFile = File(pdfPath);

            // Ensure we don't overwrite if name is identical
            String finalPath = pdfPath;
            if (pdfFile.existsSync()) {
              finalPath = p.join(appDir.path, '${baseName}_${now.millisecondsSinceEpoch}.pdf');
            }

            await File(finalPath).writeAsBytes(scannedDoc.pdfBytes!);

            bloc.add(AddDocument(Document(
              id: '${now.millisecondsSinceEpoch}_pdf',
              filePath: finalPath,
              name: p.basename(finalPath),
              sizeBytes: scannedDoc.pdfBytes!.length,
              createdAt: now,
            )));
          }

          else if (scannedDoc.pages.isNotEmpty) {
            for (final page in scannedDoc.pages) {
              final imgName = '${baseName}_page${page.index}.jpg';
              final imgPath = p.join(appDir.path, imgName);

              await File(imgPath).writeAsBytes(page.bytes);

              bloc.add(AddDocument(Document(
                id: '${now.millisecondsSinceEpoch}_page${page.index}',
                filePath: imgPath,
                name: imgName,
                sizeBytes: page.bytes.length,
                createdAt: now,
              )));
            }
          }
        } catch (e) {
          if (!context.mounted) return;
          debugPrint('Scan Failed Error: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Scan failed: $e')),
          );
        }
      },
    );
  }
}