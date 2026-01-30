import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mime/mime.dart';
import '../../../../common/widgets/document_card.dart';
import '../../domain/entities/document.dart';
import '../bloc/document_bloc.dart';
import 'package:open_filex/open_filex.dart';

class DocumentListView extends StatelessWidget {
  final List<Document> documents;

  const DocumentListView({super.key, required this.documents});

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) return "${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB";
    if (bytes >= 1024 * 1024) return "${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB";
    if (bytes >= 1024) return "${(bytes / 1024).toStringAsFixed(2)} KB";
    return "$bytes B";
  }

  // Used MIME detection with fallback to handle file type detection
  String _fileType(String path) {
    final mimeType = lookupMimeType(path);
    return mimeType?.split('/').last.toUpperCase() ?? path.split('.').last.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SortAndInfoSection(),

        Expanded(
          child: BlocBuilder<DocumentBloc, DocumentState>(
            builder: (context, state) {
              if (state is! DocumentLoaded) {
                return const Center(child: CircularProgressIndicator());
              }

              //Where files that no longer exist on disk are handled
              final docs = state.documents.where((d) => File(d.filePath).existsSync()).toList();

              if (docs.isEmpty) {
                return const Center(
                  child: Text("No documents found.", style: TextStyle(color: Colors.grey)),
                );
              }

              // Optimizations Used
              return ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  return DocumentCard(doc: state.documents[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/* ───────────────────────────────────────────────────────────── */

class _SortAndInfoSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      height: 50,
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Icon(Icons.info_outline, size: 20, color: Colors.blueGrey),
          ),
          const Expanded(
            child: Text(
              "Tap card to favorite. Swipe to delete.",
              softWrap: true,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.2 ),
            ),
          ),

          VerticalDivider(indent: 12, endIndent: 12, color: Colors.grey[300], width: 1),

          const _DraggableSortBar(),
        ],
      ),
    );
  }
}

class _DraggableSortBar extends StatefulWidget {
  const _DraggableSortBar();

  @override
  State<_DraggableSortBar> createState() => _DraggableSortBarState();
}

class _DraggableSortBarState extends State<_DraggableSortBar> {
  final List<DocumentSortType> _sortOptions = [
    DocumentSortType.time,
    DocumentSortType.name,
    DocumentSortType.type,
    DocumentSortType.size,
  ];

  late FixedExtentScrollController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: 30,
        perspective: 0.005,
        diameterRatio: 1.2,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          setState(() => _selectedIndex = index);
          context.read<DocumentBloc>().add(
            SortDocumentsEvent(_sortOptions[index], ascending: false),
          );
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: _sortOptions.length,
          builder: (context, index) {
            final isSelected = _selectedIndex == index;
            return Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                _sortOptions[index].name.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Color(0xFF1A73E8) : Colors.grey[400],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}