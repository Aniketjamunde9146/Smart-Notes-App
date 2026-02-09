import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? editingNote;

  const AddNoteScreen({this.editingNote, super.key});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  late TextEditingController titleController;
  late TextEditingController contentController;
  late String selectedTag;
  late Color selectedColor;
  late bool isPinned;

  final List<String> tags = ['Work', 'Personal', 'Ideas', 'Study'];
  final List<Color> noteColors = [
    const Color(0xFFFEF3C7),
    const Color(0xFFFECDD3),
    const Color(0xFFD1FAE5),
    const Color(0xFFDDD6FE),
    const Color(0xFFFCE7F3),
    const Color(0xFFECFDF5),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.editingNote != null) {
      titleController = TextEditingController(text: widget.editingNote!.title);
      contentController = TextEditingController(text: widget.editingNote!.content);
      selectedTag = widget.editingNote!.tag;
      selectedColor = widget.editingNote!.color;
      isPinned = widget.editingNote!.isPinned;
    } else {
      titleController = TextEditingController();
      contentController = TextEditingController();
      selectedTag = 'Personal';
      selectedColor = const Color(0xFFFEF3C7);
      isPinned = false;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (titleController.text.isEmpty || contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in title and content'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final now = DateTime.now();
    final note = Note(
      id: widget.editingNote?.id ?? const Uuid().v4(),
      title: titleController.text,
      content: contentController.text,
      tag: selectedTag,
      createdDate: widget.editingNote?.createdDate ?? now,
      modifiedDate: now,
      color: selectedColor,
      isPinned: isPinned,
      isArchived: widget.editingNote?.isArchived ?? false,
    );

    await NoteService.saveNote(note);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.editingNote != null ? 'Note updated' : 'Note created',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
      Navigator.pop(context, note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editingNote != null ? 'Edit Note' : 'New Note'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            onPressed: () => setState(() => isPinned = !isPinned),
            tooltip: isPinned ? 'Unpin' : 'Pin note',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Save'),
                onPressed: _saveNote,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tag selector
          Text(
            'Category',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: tags.map((tag) {
              return ChoiceChip(
                label: Text(tag),
                selected: selectedTag == tag,
                onSelected: (_) => setState(() => selectedTag = tag),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Color selector
          Text(
            'Color',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: noteColors.map((color) {
              return GestureDetector(
                onTap: () => setState(() => selectedColor = color),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                    border: selectedColor == color
                        ? Border.all(
                      color: Colors.black,
                      width: 3,
                    )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: selectedColor == color
                      ? const Icon(Icons.check, color: Colors.black)
                      : null,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Title
          TextField(
            controller: titleController,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
            decoration: InputDecoration(
              hintText: 'Title',
              border: InputBorder.none,
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontWeight: FontWeight.bold,
              ),
            ),
            maxLines: null,
          ),

          const SizedBox(height: 16),

          // Content
          TextField(
            controller: contentController,
            maxLines: null,
            expands: false,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: 'Start writing your note...',
              border: InputBorder.none,
              hintStyle: TextStyle(
                color: Colors.grey[400],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Additional info
          if (widget.editingNote != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Created: ${DateFormat('MMM d, yyyy • h:mm a').format(widget.editingNote!.createdDate)}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Modified: ${DateFormat('MMM d, yyyy • h:mm a').format(widget.editingNote!.modifiedDate)}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}