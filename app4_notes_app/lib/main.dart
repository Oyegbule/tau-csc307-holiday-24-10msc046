
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes & Tasks',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
        ),
      ),
      home: const NotesHomePage(),
    );
  }
}

// NOTE MODEL
class Note {
  final String title;
  final String content;
  final DateTime date;

  const Note({
    required this.title,
    required this.content,
    required this.date,
  });
}

// TASK MODEL
class TaskItem {
  String title;
  bool isCompleted;

  TaskItem({
    required this.title,
    this.isCompleted = false,
  });
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  int selectedIndex = 0;

  final List<Note> notes = [];
  final List<TaskItem> tasks = [];

  final TextEditingController noteSearchController =
      TextEditingController();

  final TextEditingController taskSearchController =
      TextEditingController();

  String noteSearchQuery = '';
  String taskSearchQuery = '';

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    noteSearchController.dispose();
    taskSearchController.dispose();
    super.dispose();
  }

  // LOAD SAVED NOTES AND TASKS.
  Future<void> loadData() async {
    try {
      final preferences =
          await SharedPreferences.getInstance();

      final savedNotes =
          preferences.getString('saved_notes');

      final savedTasks =
          preferences.getString('saved_tasks');

      final List<Note> loadedNotes = [];
      final List<TaskItem> loadedTasks = [];

      if (savedNotes != null) {
        final decodedNotes = jsonDecode(savedNotes);

        if (decodedNotes is List) {
          for (final item in decodedNotes) {
            final data =
                Map<String, dynamic>.from(item as Map);

            loadedNotes.add(
              Note(
                title: data['title']?.toString() ?? '',
                content: data['content']?.toString() ?? '',
                date: DateTime.tryParse(
                      data['date']?.toString() ?? '',
                    ) ??
                    DateTime.now(),
              ),
            );
          }
        }
      }

      if (savedTasks != null) {
        final decodedTasks = jsonDecode(savedTasks);

        if (decodedTasks is List) {
          for (final item in decodedTasks) {
            final data =
                Map<String, dynamic>.from(item as Map);

            loadedTasks.add(
              TaskItem(
                title: data['title']?.toString() ?? '',
                isCompleted: data['isCompleted'] == true,
              ),
            );
          }
        }
      }

      if (!mounted) return;

      setState(() {
        notes.addAll(loadedNotes);
        tasks.addAll(loadedTasks);
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Could not load saved information.');
    }
  }

  // SAVE NOTES AND TASKS LOCALLY.
  Future<void> saveData() async {
    try {
      final preferences =
          await SharedPreferences.getInstance();

      final notesData = notes.map((note) {
        return {
          'title': note.title,
          'content': note.content,
          'date': note.date.toIso8601String(),
        };
      }).toList();

      final tasksData = tasks.map((task) {
        return {
          'title': task.title,
          'isCompleted': task.isCompleted,
        };
      }).toList();

      await preferences.setString(
        'saved_notes',
        jsonEncode(notesData),
      );

      await preferences.setString(
        'saved_tasks',
        jsonEncode(tasksData),
      );
    } catch (error) {
      if (mounted) {
        showMessage('Could not save your information.');
      }
    }
  }

  // FORMAT DATES.
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // DISPLAY MESSAGES.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // SEARCH NOTES BY TITLE ONLY.
  List<Note> get filteredNotes {
    final query = noteSearchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return notes;
    }

    return notes.where((note) {
      return note.title.toLowerCase().contains(query);
    }).toList();
  }

  // SEARCH TASKS BY TITLE.
  List<TaskItem> get filteredTasks {
    final query = taskSearchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return tasks;
    }

    return tasks.where((task) {
      return task.title.toLowerCase().contains(query);
    }).toList();
  }

  // CREATE AND EDIT NOTES.
  Future<void> openNoteEditor({Note? note}) async {
    final titleController = TextEditingController(
      text: note?.title ?? '',
    );

    final contentController = TextEditingController(
      text: note?.content ?? '',
    );

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            note == null ? 'Create Note' : 'Edit Note',
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Note Title',
                      hintText: 'Enter note title',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: contentController,
                    minLines: 5,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Write your note here...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final content = contentController.text.trim();

                if (title.isEmpty || content.isEmpty) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please complete both fields.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  {
                    'title': title,
                    'content': content,
                  },
                );
              },
              child: const Text('Save Note'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    contentController.dispose();

    if (result == null || !mounted) return;

    setState(() {
      final updatedNote = Note(
        title: result['title']!,
        content: result['content']!,
        date: DateTime.now(),
      );

      if (note == null) {
        notes.insert(0, updatedNote);
      } else {
        final index = notes.indexOf(note);

        if (index != -1) {
          notes[index] = updatedNote;
        }
      }
    });

    await saveData();

    if (!mounted) return;

    showMessage(
      note == null
          ? 'Note created successfully.'
          : 'Note updated successfully.',
    );
  }

  // DELETE NOTES.
  void deleteNote(Note note) {
    final index = notes.indexOf(note);

    if (index == -1) return;

    setState(() {
      notes.removeAt(index);
    });

    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Note deleted.'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              notes.insert(
                index > notes.length ? notes.length : index,
                note,
              );
            });

            saveData();
          },
        ),
      ),
    );
  }

  // ADD TASKS.
  Future<void> addTask() async {
    final taskController = TextEditingController();

    final taskTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add New Task'),
          content: TextField(
            controller: taskController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Task Title',
              hintText: 'e.g. Complete assignment',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                final title = taskController.text.trim();

                if (title.isEmpty) return;

                Navigator.pop(dialogContext, title);
              },
              child: const Text('Add Task'),
            ),
          ],
        );
      },
    );

    taskController.dispose();

    if (taskTitle == null || !mounted) return;

    if (taskTitle.isEmpty) return;

    setState(() {
      tasks.insert(
        0,
        TaskItem(title: taskTitle),
      );
    });

    await saveData();

    if (!mounted) return;

    showMessage('Task added successfully.');
  }

  // EDIT TASKS.
  Future<void> editTask(TaskItem task) async {
    final controller = TextEditingController(
      text: task.title,
    );

    final updatedTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Task Title',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                final title = controller.text.trim();

                if (title.isEmpty) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Task title cannot be empty.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, title);
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (updatedTitle == null || !mounted) return;

    setState(() {
      task.title = updatedTitle;
    });

    await saveData();

    if (!mounted) return;

    showMessage('Task updated successfully.');
  }

  // MARK OR UNMARK TASKS.
  void toggleTask(TaskItem task, bool value) {
    setState(() {
      task.isCompleted = value;
    });

    saveData();
  }

  // DELETE TASKS.
  void deleteTask(TaskItem task) {
    final index = tasks.indexOf(task);

    if (index == -1) return;

    setState(() {
      tasks.removeAt(index);
    });

    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${task.title} deleted.'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              tasks.insert(
                index > tasks.length ? tasks.length : index,
                task,
              );
            });

            saveData();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          selectedIndex == 0 ? 'My Notes' : 'My Tasks',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : selectedIndex == 0
              ? buildNotesPage()
              : buildTasksPage(),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.note_outlined),
            selectedIcon: Icon(Icons.note),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Tasks',
          ),
        ],
      ),

      floatingActionButton: isLoading
          ? null
          : FloatingActionButton.extended(
              onPressed: selectedIndex == 0
                  ? () => openNoteEditor()
                  : addTask,
              icon: const Icon(Icons.add),
              label: Text(
                selectedIndex == 0 ? 'New Note' : 'Add Task',
              ),
            ),
    );
  }

  // NOTES SCREEN WITH FULL-PAGE SCROLLING.
  Widget buildNotesPage() {
    final visibleNotes = filteredNotes;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Your Notes',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Create and organise your personal notes.',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: noteSearchController,
                onChanged: (value) {
                  setState(() {
                    noteSearchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search notes by title...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: noteSearchQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            noteSearchController.clear();

                            setState(() {
                              noteSearchQuery = '';
                            });
                          },
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              if (notes.isEmpty)
                SizedBox(
                  height: 300,
                  child: buildEmptyNotes(),
                )
              else if (visibleNotes.isEmpty)
                SizedBox(
                  height: 300,
                  child: buildNoResults(
                    'No matching note titles found.',
                  ),
                )
              else
                ...visibleNotes.map(
                  (note) => buildNoteCard(note),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // EMPTY NOTES MESSAGE.
  Widget buildEmptyNotes() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 65,
            color: Colors.grey[400],
          ),

          const SizedBox(height: 15),

          const Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Tap New Note to create your first note.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // NOTE CARD.
  Widget buildNoteCard(Note note) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(
                  tooltip: 'Edit note',
                  onPressed: () {
                    openNoteEditor(note: note);
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),

                IconButton(
                  tooltip: 'Delete note',
                  onPressed: () {
                    deleteNote(note);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              note.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),

            Text(
              formatDate(note.date),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TASKS SCREEN WITH FULL-PAGE SCROLLING.
  Widget buildTasksPage() {
    final visibleTasks = filteredTasks;

    final completedTasks = tasks
        .where((task) => task.isCompleted)
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Your Tasks',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '$completedTasks of ${tasks.length} tasks completed',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: taskSearchController,
                onChanged: (value) {
                  setState(() {
                    taskSearchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search tasks...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: taskSearchQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            taskSearchController.clear();

                            setState(() {
                              taskSearchQuery = '';
                            });
                          },
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              if (tasks.isEmpty)
                SizedBox(
                  height: 300,
                  child: buildEmptyTasks(),
                )
              else if (visibleTasks.isEmpty)
                SizedBox(
                  height: 300,
                  child: buildNoResults(
                    'No matching tasks found.',
                  ),
                )
              else
                ...visibleTasks.map(
                  (task) => buildTaskCard(task),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // EMPTY TASK MESSAGE.
  Widget buildEmptyTasks() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.checklist,
            size: 65,
            color: Colors.grey[400],
          ),

          const SizedBox(height: 15),

          const Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Tap Add Task to create your first task.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // NO SEARCH RESULTS MESSAGE.
  Widget buildNoResults(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off,
            size: 50,
            color: Colors.grey,
          ),

          const SizedBox(height: 12),

          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // INDIVIDUAL TASK CARD.
  Widget buildTaskCard(TaskItem task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: CheckboxListTile(
        value: task.isCompleted,
        onChanged: (value) {
          toggleTask(task, value ?? false);
        },
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isCompleted ? Colors.grey : null,
          ),
        ),
        secondary: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit task',
              onPressed: () {
                editTask(task);
              },
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete task',
              onPressed: () {
                deleteTask(task);
              },
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
            ),
          ],
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }
}
