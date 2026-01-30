import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';

import '../../features/document_history/domain/entities/document.dart';
import '../../features/document_history/presentation/bloc/document_bloc.dart';

class DocumentCard extends StatelessWidget {
  final Document doc;

  const DocumentCard({super.key, required this.doc});

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) return "${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB";
    if (bytes >= 1024 * 1024) return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
    if (bytes >= 1024) return "${(bytes / 1024).toStringAsFixed(2)} KB";
    return "$bytes B";
  }

  String _fileType(String path) {
    return path.split('.').last.toUpperCase();
  }

  String _formatDate(DateTime dt) => DateFormat('MMM dd, yyyy • hh:mm a').format(dt);

  Future<void> _openFilePreview(BuildContext context, String path) async {
    final file = File(path);
    if (await file.existsSync()) {
      try {
        final result = await OpenFilex.open(path);
        if (result.type != ResultType.done && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${result.message}")));
        }
      } catch (e) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not open preview")));
      }
    }
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.insert_drive_file_rounded, color: Color(0xFF1A73E8), size: 32),
                const SizedBox(width: 12),
                Expanded(child: Text(doc.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18), overflow: TextOverflow.ellipsis)),
              ],
            ),
            const Divider(height: 32),
            _detailRow(Icons.folder_open, "Path", doc.filePath),
            _detailRow(Icons.data_usage_rounded, "Size", _formatSize(doc.sizeBytes)),
            _detailRow(Icons.calendar_today_rounded, "Created", _formatDate(doc.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Expanded(child: Text(value, style: TextStyle(color: Colors.grey[800], fontSize: 13), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DocumentBloc>();
    return Dismissible(
      key: ValueKey("dismiss_${doc.id}"),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.redAccent,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 28),
      ),
      confirmDismiss: (_) async {
        bloc.add(DeleteDocumentEvent(doc.id));
        return false;
      },
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey[200]!)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => bloc.add(ToggleFavoriteEvent(doc.id)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFF1A73E8).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.article_rounded, color: Color(0xFF1A73E8), size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text("${_fileType(doc.filePath)} • ${_formatSize(doc.sizeBytes)}", style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _openFilePreview(context, doc.filePath),
                  icon: const Icon(Icons.visibility_rounded, color: Color(0xFF1A73E8), size: 22),
                ),
                Icon(doc.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded, color: doc.isFavorite ? Colors.amber : Colors.grey[300], size: 26),
                IconButton(
                  onPressed: () => _showDetails(context),
                  icon: const Icon(Icons.info_rounded, color: Colors.blueGrey, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}