import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/document_bloc.dart';
import '../widgets/document_list_view.dart';
import '../widgets/document_search_delegate.dart';
import '../widgets/empty_document_state_widget.dart';
import '../widgets/scan_button.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<DocumentBloc>().add(LoadDocuments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF1A73E8),
        title: const Text('Document History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => showSearch(
              context: context,
              delegate: DocumentSearchDelegate(),
            ),
          ),
        ],
      ),
      body: BlocBuilder<DocumentBloc, DocumentState>(
        builder: (context, state) {
          if (state is DocumentLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DocumentError) {
            return Center(child: Text(state.message));
          }
          if (state is DocumentLoaded) {
            if (state.documents.isEmpty) {
              return const EmptyState();
            }
            return DocumentListView(documents: state.documents);
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: const ScanButton(),
    );
  }
}