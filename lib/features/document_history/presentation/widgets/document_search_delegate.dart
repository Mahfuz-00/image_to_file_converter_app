import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/widgets/document_card.dart';
import '../bloc/document_bloc.dart';

class DocumentSearchDelegate extends SearchDelegate<String?> {

  @override
  void showResults(BuildContext context) {
    if (query.trim().isNotEmpty) {
      context.read<DocumentBloc>().add(SearchDocumentEvent(query));
    }
    super.showResults(context);
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear, color: Colors.grey),
          onPressed: () {
            query = '';
            // Reset to full list when cleared
            context.read<DocumentBloc>().add(LoadDocuments());
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.blueGrey),
      onPressed: () {
        // Ensure main list is reloaded when exiting search
        context.read<DocumentBloc>().add(LoadDocuments());
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // This allows for real-time searching as the user types
    if (query.trim().length > 1) {
      context.read<DocumentBloc>().add(SearchDocumentEvent(query));
      return _buildSearchResults(context);
    }

    return const Center(
      child: Text(
        'Search by document name...',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  // Common UI builder for both Results and Suggestions to keep it consistent
  Widget _buildSearchResults(BuildContext context) {
    return BlocBuilder<DocumentBloc, DocumentState>(
      builder: (context, state) {
        if (state is DocumentLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is DocumentLoaded) {
          final results = state.documents;

          if (results.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No matching documents found',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: results.length,
            itemBuilder: (context, index) {
              return DocumentCard(doc: results[index]);
            },
          );
        }

        if (state is DocumentError) {
          return Center(child: Text(state.message));
        }

        return const SizedBox.shrink();
      },
    );
  }
}