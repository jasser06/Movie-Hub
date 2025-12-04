// manage_collections.dart
// Screen for managing movie collections (admin only)
// List all collections with edit/delete options

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/collections_provider.dart';
import '../../utils/routes.dart';

/// ManageCollections
/// Admin screen to view, edit, and delete collections
class ManageCollections extends StatefulWidget {
  const ManageCollections({Key? key}) : super(key: key);

  @override
  State<ManageCollections> createState() => _ManageCollectionsState();
}

class _ManageCollectionsState extends State<ManageCollections> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCollections();
    });
  }

  Future<void> _loadCollections() async {
    final provider = Provider.of<CollectionsProvider>(context, listen: false);
    await provider.loadAllCollections();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Collections'),
      ),
      body: Consumer<CollectionsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.collections, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No collections yet'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      AppRoutes.navigateTo(context, AppRoutes.createCollection);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create First Collection'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadCollections,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.allCollections.length,
              itemBuilder: (context, index) {
                final collection = provider.allCollections[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(collection.movieIds.length.toString()),
                    ),
                    title: Text(
                      collection.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(collection.description),
                        const SizedBox(height: 4),
                        Text(
                          'Movies: ${collection.movieIds.length} • ${collection.isVisible ? "Visible" : "Hidden"}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete',
                                  style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) async {
                        if (value == 'edit') {
                          // Navigate to edit screen
                          await Navigator.pushNamed(
                            context,
                            AppRoutes.editCollection,
                            arguments: collection,
                          );
                          // Reload collections after editing
                          if (context.mounted) {
                            provider.loadAllCollections();
                          }
                        } else if (value == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Collection'),
                              content: Text(
                                'Are you sure you want to delete "${collection.name}"?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && context.mounted) {
                            final success = await provider.deleteCollection(
                              collection.id,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Collection deleted'
                                        : 'Failed to delete collection',
                                  ),
                                ),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          AppRoutes.navigateTo(context, AppRoutes.createCollection);
        },
        icon: const Icon(Icons.add),
        label: const Text('New Collection'),
      ),
    );
  }
}
