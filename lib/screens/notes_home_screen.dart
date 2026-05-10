import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../widgets/note_item.dart';

class NotesHomeScreen extends StatefulWidget {
  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  List<Note> notes = [];
  TextEditingController controller = TextEditingController();
  TextEditingController searchController = TextEditingController();

  String selectedTag = 'General';
  String searchText = '';

  void addNote(String text) {
    if (text.trim().isNotEmpty) {
      setState(() {
        notes.add(
          Note(
            text: text,
            tag: selectedTag,
          ),
        );
      });
      controller.clear();
      selectedTag = 'General';
      Navigator.pop(context);
    }
  }

  void deleteNote(int index) {
    setState(() {
      notes.removeAt(index);
    });
  }

  void togglePin(Note note) {
    setState(() {
      note.isPinned = !note.isPinned;
    });
  }

  // ✅ FIXED BOTTOM SHEET WITH STATEFULBUILDER
  void showAddNoteSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'New Note',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: controller,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Write your note here...',
                      filled: true,
                      fillColor: const Color(0xFFF4F5F7),
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      const Text(
                        'Category',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: selectedTag,
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(14),
                        items: ['General', 'Work', 'Study', 'Personal']
                            .map(
                              (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ),
                        )
                            .toList(),
                        onChanged: (value) {
                          modalSetState(() {
                            selectedTag = value ?? 'General';
                          });
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () => addNote(controller.text),
                      child: const Text(
                        'Save Note',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredNotes = notes
        .where((note) {
      if (searchText.isEmpty) return true;
      return note.text
          .toLowerCase()
          .contains(searchText.toLowerCase());
    })
        .toList()
      ..sort((a, b) {
        if (a.isPinned == b.isPinned) return 0;
        return a.isPinned ? -1 : 1;
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6A11CB),
                Color(0xFF2575FC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(78),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(18),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchText = value ?? '';
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search your notes',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddNoteSheet,
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),

      body: filteredNotes.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sticky_note_2_outlined,
              size: 90,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No notes yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Tap "New Note" to start writing',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black45,
              ),
            ),
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: ListView.builder(
          itemCount: filteredNotes.length,
          itemBuilder: (context, index) {
            return NoteItem(
              note: filteredNotes[index],
              onDelete: () => deleteNote(index),
              onPin: () => togglePin(filteredNotes[index]),
            );
          },
        ),
      ),
    );
  }
}
