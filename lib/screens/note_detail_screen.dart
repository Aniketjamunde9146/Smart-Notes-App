import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';
import 'add_note_screen.dart';

class NoteDetailScreen extends StatefulWidget {
  final Note note;

  const NoteDetailScreen({required this.note, super.key});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late Note currentNote;

  @override
  void initState() {
    super.initState();
    currentNote = widget.note;
  }

  Future<void> _deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm ?? false) {
      await NoteService.deleteNote(currentNote.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note deleted'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _togglePin() async {
    await NoteService.togglePin(currentNote.id);
    setState(() {
      currentNote = currentNote.copyWith(isPinned: !currentNote.isPinned);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(currentNote.isPinned ? 'Note pinned' : 'Note unpinned'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _toggleArchive() async {
    await NoteService.toggleArchive(currentNote.id);
    setState(() {
      currentNote = currentNote.copyWith(isArchived: !currentNote.isArchived);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(currentNote.isArchived ? 'Note archived' : 'Note restored'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(currentNote.isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            onPressed: _togglePin,
            tooltip: currentNote.isPinned ? 'Unpin' : 'Pin',
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddNoteScreen(editingNote: currentNote),
              ),
            ).then((_) {
              // Reload note
              Navigator.pop(context);
            }),
            tooltip: 'Edit',
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Row(
                  children: [
                    Icon(Icons.archive_outlined, size: 20),
                    SizedBox(width: 12),
                    Text('Archive'),
                  ],
                ),
                onTap: _toggleArchive,
              ),
              PopupMenuItem(
                child: const Row(
                  children: [
                    Icon(Icons.delete_outline, size: 20, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
                onTap: _deleteNote,
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              currentNote.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // Metadata
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    currentNote.tag,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  DateFormat('MMM d, yyyy • h:mm a').format(currentNote.modifiedDate),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                if (currentNote.isPinned) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.push_pin, size: 14, color: Colors.orange),
                  const Text(
                    'Pinned',
                    style: TextStyle(fontSize: 11, color: Colors.orange),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 24),

            // Content
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: currentNote.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                currentNote.content,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.8,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Additional Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Note Info',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Words: ${currentNote.content.split(' ').length}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        'Characters: ${currentNote.content.length}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Created: ${DateFormat('MMM d, yyyy • h:mm a').format(currentNote.createdDate)}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}