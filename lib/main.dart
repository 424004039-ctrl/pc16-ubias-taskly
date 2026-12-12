import 'package:flutter/material.dart';

void main() {
  runApp(const TasklyApp());
}

// --------------------------------------------------
// THEME
// --------------------------------------------------

const Color pink = Color(0xFFF8DCEB);
const Color lavender = Color(0xFFDCCCF5);
const Color purple = Color(0xFFA77CCB);
const Color background = Color(0xFFFFF9FC);
const Color darkText = Color(0xFF493B50);
const Color softWhite = Colors.white;

// --------------------------------------------------
// DATA MODELS
// --------------------------------------------------

class Task {
  String title;
  String subject;
  String description;
  DateTime dueDate;
  String priority;
  bool isCompleted;

  Task({
    required this.title,
    required this.subject,
    required this.description,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
  });

  bool get isOverdue =>
      !isCompleted &&
      dueDate.isBefore(DateTime.now()) &&
      !(dueDate.year == DateTime.now().year &&
          dueDate.month == DateTime.now().month &&
          dueDate.day == DateTime.now().day);
}

class Note {
  String title;
  String content;
  DateTime date;

  Note({required this.title, required this.content, required this.date});
}

// --------------------------------------------------
// MAIN APP
// --------------------------------------------------

class TasklyApp extends StatelessWidget {
  const TasklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Taskly',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        appBarTheme: const AppBarTheme(
          backgroundColor: pink,
          foregroundColor: darkText,
          centerTitle: false,
        ),
      ),
      home: const TasklyHome(),
    );
  }
}

// --------------------------------------------------
// MAIN NAVIGATION AND APP DATA
// --------------------------------------------------

class TasklyHome extends StatefulWidget {
  const TasklyHome({super.key});

  @override
  State<TasklyHome> createState() => _TasklyHomeState();
}

class _TasklyHomeState extends State<TasklyHome> {
  int selectedTab = 0;

  final List<Task> tasks = [
    Task(
      title: 'Finish Programming Activity',
      subject: 'Programming',
      description: 'Complete the Flutter application activity.',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: 'High',
    ),
    Task(
      title: 'Review for Final Examination',
      subject: 'Computer Science',
      description: 'Study the final examination reviewer.',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      priority: 'Medium',
    ),
    Task(
      title: 'Submit Research Paper',
      subject: 'Research',
      description: 'Finalize and submit the research paper.',
      dueDate: DateTime.now().add(const Duration(days: 4)),
      priority: 'High',
    ),
  ];

  final List<Note> notes = [
    Note(
      title: 'Study Reminder',
      content: 'Review the important topics before the examination.',
      date: DateTime.now(),
    ),
    Note(
      title: 'Ideas',
      content: 'Organize my weekly school activities.',
      date: DateTime.now(),
    ),
  ];

  final Map<String, String> profile = {
    'name': 'Student',
    'school': '',
    'course': '',
    'year': '',
    'section': '',
    'email': '',
  };

  int get completedCount => tasks.where((task) => task.isCompleted).length;

  int get pendingCount => tasks.where((task) => !task.isCompleted).length;

  int get overdueCount => tasks.where((task) => task.isOverdue).length;

  Future<void> openTaskForm({Task? task}) async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );

    if (result != null) {
      setState(() {
        if (task == null) {
          tasks.add(result);
        } else {
          task.title = result.title;
          task.subject = result.subject;
          task.description = result.description;
          task.dueDate = result.dueDate;
          task.priority = result.priority;
        }
      });
    }
  }

  Future<void> openTaskDetails(Task task) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task)),
    );

    setState(() {
      if (deleted == true) {
        tasks.remove(task);
      }
    });
  }

  Future<void> openNoteForm({Note? note}) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
    );

    if (result != null) {
      setState(() {
        if (note == null) {
          notes.insert(0, result);
        } else {
          note.title = result.title;
          note.content = result.content;
          note.date = result.date;
        }
      });
    }
  }

  Future<void> editProfile() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => ProfileFormScreen(profile: profile)),
    );

    if (result != null) {
      setState(() {
        profile.addAll(result);
      });
    }
  }

  void showProgress() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProgressScreen(tasks: tasks)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardTab(
        tasks: tasks,
        profile: profile,
        completed: completedCount,
        onAdd: () => openTaskForm(),
        onOpen: openTaskDetails,
        onProgress: showProgress,
      ),
      TasksTab(
        tasks: tasks,
        onAdd: () => openTaskForm(),
        onOpen: openTaskDetails,
        onChanged: () => setState(() {}),
      ),
      CalendarTab(tasks: tasks),
      NotesTab(
        notes: notes,
        onAdd: () => openNoteForm(),
        onEdit: (note) => openNoteForm(note: note),
        onDelete: (note) {
          setState(() => notes.remove(note));
        },
      ),
      ProfileTab(
        profile: profile,
        taskCount: tasks.length,
        completedCount: completedCount,
        onEdit: editProfile,
        onProgress: showProgress,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: pages),
      floatingActionButton: selectedTab == 1 || selectedTab == 3
          ? FloatingActionButton(
              onPressed: selectedTab == 1
                  ? () => openTaskForm()
                  : () => openNoteForm(),
              backgroundColor: purple,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        backgroundColor: Colors.white,
        indicatorColor: lavender,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.note_alt_outlined),
            selectedIcon: Icon(Icons.note_alt),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// DASHBOARD
// --------------------------------------------------

class DashboardTab extends StatelessWidget {
  final List<Task> tasks;
  final Map<String, String> profile;
  final int completed;
  final VoidCallback onAdd;
  final Function(Task) onOpen;
  final VoidCallback onProgress;

  const DashboardTab({
    super.key,
    required this.tasks,
    required this.profile,
    required this.completed,
    required this.onAdd,
    required this.onOpen,
    required this.onProgress,
  });

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final progress = total == 0 ? 0.0 : completed / total;
    final today = DateTime.now();

    final todayTasks = tasks
        .where(
          (task) =>
              task.dueDate.year == today.year &&
              task.dueDate.month == today.month &&
              task.dueDate.day == today.day &&
              !task.isCompleted,
        )
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TASKLY 🌸',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: darkText,
                        ),
                      ),
                      const Text(
                        'Your Student Life, Organized.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: lavender,
                  child: const Icon(Icons.person, color: darkText),
                ),
              ],
            ),

            const SizedBox(height: 25),

            Text(
              'Hello, ${profile['name']!.isEmpty ? 'Student' : profile['name']}! 👋',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Today is ${today.month}/${today.day}/${today.year}',
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 22),

            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [pink, lavender]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Productivity',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('$completed of $total tasks completed'),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 11,
                      backgroundColor: Colors.white,
                      color: purple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(progress * 100).round()}% completed'),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onProgress,
                      child: const Text(
                        'View Progress →',
                        style: TextStyle(color: darkText),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Total',
                    count: total,
                    icon: Icons.assignment_outlined,
                    color: lavender,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryCard(
                    title: 'Completed',
                    count: completed,
                    icon: Icons.check_circle_outline,
                    color: const Color(0xFFDDF2E1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SummaryCard(
                    title: 'Pending',
                    count: total - completed,
                    icon: Icons.pending_actions,
                    color: pink,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Due Today',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                TextButton(onPressed: onAdd, child: const Text('+ Add Task')),
              ],
            ),

            if (todayTasks.isEmpty)
              const EmptyState(
                message: 'No pending tasks due today. Enjoy your day! 🌷',
              )
            else
              ...todayTasks.map(
                (task) => TaskCard(task: task, onTap: () => onOpen(task)),
              ),

            const SizedBox(height: 15),

            const Text(
              'Upcoming Tasks',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 10),

            if (tasks.isEmpty)
              const EmptyState(
                message: 'Your planner is empty. Add your first task!',
              )
            else
              ...tasks
                  .take(4)
                  .map(
                    (task) => TaskCard(task: task, onTap: () => onOpen(task)),
                  ),

            const SizedBox(height: 70),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// SUMMARY CARD
// --------------------------------------------------

class SummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const SummaryCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: darkText),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          Text(title, style: const TextStyle(fontSize: 11, color: darkText)),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// TASK LIST AND SEARCH
// --------------------------------------------------

class TasksTab extends StatefulWidget {
  final List<Task> tasks;
  final VoidCallback onAdd;
  final Function(Task) onOpen;
  final VoidCallback onChanged;

  const TasksTab({
    super.key,
    required this.tasks,
    required this.onAdd,
    required this.onOpen,
    required this.onChanged,
  });

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  String search = '';
  String filter = 'All';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.tasks.where((task) {
      final matchesSearch =
          task.title.toLowerCase().contains(search.toLowerCase()) ||
          task.subject.toLowerCase().contains(search.toLowerCase());

      final matchesFilter =
          filter == 'All' ||
          (filter == 'Pending' && !task.isCompleted) ||
          (filter == 'Completed' && task.isCompleted);

      return matchesSearch && matchesFilter;
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Tasks',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 5),
            Text('${widget.tasks.length} tasks in your planner'),
            const SizedBox(height: 18),

            TextField(
              decoration: inputDecoration(
                'Search tasks or subjects',
                icon: Icons.search,
              ),
              onChanged: (value) {
                setState(() => search = value);
              },
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 8,
              children: ['All', 'Pending', 'Completed'].map((item) {
                return ChoiceChip(
                  label: Text(item),
                  selected: filter == item,
                  selectedColor: lavender,
                  onSelected: (_) {
                    setState(() => filter = item);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(message: 'No matching tasks found.')
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final task = filtered[index];

                        return Dismissible(
                          key: ObjectKey(task),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (_) {
                            widget.tasks.remove(task);
                            widget.onChanged();
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Task deleted')),
                            );
                          },
                          child: GestureDetector(
                            onLongPress: () {
                              setState(() {
                                task.isCompleted = !task.isCompleted;
                              });
                              widget.onChanged();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    task.isCompleted
                                        ? 'Task completed!'
                                        : 'Task marked pending',
                                  ),
                                ),
                              );
                            },
                            child: TaskCard(
                              task: task,
                              onTap: () => widget.onOpen(task),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TASK CARD
// --------------------------------------------------

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const TaskCard({super.key, required this.task, required this.onTap});

  Color get priorityColor {
    switch (task.priority) {
      case 'High':
        return Colors.redAccent;
      case 'Low':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        leading: Icon(
          task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
          color: task.isCompleted ? Colors.green : purple,
          size: 27,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkText,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${task.subject} • ${task.dueDate.month}/${task.dueDate.day}/${task.dueDate.year}',
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: priorityColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            task.priority,
            style: TextStyle(
              color: priorityColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TASK DETAILS
// --------------------------------------------------

class TaskDetailsScreen extends StatefulWidget {
  final Task task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  Future<void> editTask() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: widget.task)),
    );

    if (result != null) {
      setState(() {
        widget.task.title = result.title;
        widget.task.subject = result.subject;
        widget.task.description = result.description;
        widget.task.dueDate = result.dueDate;
        widget.task.priority = result.priority;
      });
    }
  }

  void deleteTask() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context, true);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            onPressed: editTask,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: deleteTask,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [pink, lavender]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  size: 38,
                  color: darkText,
                ),
                const SizedBox(height: 15),
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(task.subject),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Task Information',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 15),
          DetailRow(label: 'Description', value: task.description),
          DetailRow(label: 'Subject', value: task.subject),
          DetailRow(
            label: 'Due Date',
            value:
                '${task.dueDate.month}/${task.dueDate.day}/${task.dueDate.year}',
          ),
          DetailRow(label: 'Priority', value: task.priority),
          DetailRow(
            label: 'Status',
            value: task.isCompleted ? 'Completed' : 'Pending',
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                task.isCompleted = !task.isCompleted;
              });
            },
            icon: const Icon(Icons.check),
            label: Text(
              task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// ADD / EDIT TASK FORM
// --------------------------------------------------

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController subjectController;
  late TextEditingController descriptionController;

  late DateTime selectedDate;
  String priority = 'Medium';

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    titleController = TextEditingController(text: task?.title ?? '');
    subjectController = TextEditingController(text: task?.subject ?? '');
    descriptionController = TextEditingController(
      text: task?.description ?? '',
    );

    selectedDate = task?.dueDate ?? DateTime.now().add(const Duration(days: 1));

    priority = task?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  void saveTask() {
    if (!formKey.currentState!.validate()) return;

    final result = Task(
      title: titleController.text.trim(),
      subject: subjectController.text.trim(),
      description: descriptionController.text.trim(),
      dueDate: selectedDate,
      priority: priority,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.task != null;

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Task' : 'Add New Task')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text(
              'Task Information',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 20),

            const Text('Task Title'),
            const SizedBox(height: 8),
            TextFormField(
              controller: titleController,
              decoration: inputDecoration('Enter task title'),
              validator: requiredValidator,
            ),

            const SizedBox(height: 18),
            const Text('Subject'),
            const SizedBox(height: 8),
            TextFormField(
              controller: subjectController,
              decoration: inputDecoration('Enter subject'),
              validator: requiredValidator,
            ),

            const SizedBox(height: 18),
            const Text('Description'),
            const SizedBox(height: 8),
            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              decoration: inputDecoration('Describe your task'),
              validator: requiredValidator,
            ),

            const SizedBox(height: 18),
            const Text('Due Date'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: chooseDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: darkText,
                padding: const EdgeInsets.all(16),
              ),
            ),

            const SizedBox(height: 18),
            const Text('Priority'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: priority,
              decoration: inputDecoration('Select priority'),
              items: ['Low', 'Medium', 'High']
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => priority = value);
                }
              },
            ),

            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: saveTask,
              icon: const Icon(Icons.save),
              label: Text(editing ? 'Save Changes' : 'Create Task'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(17),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// CALENDAR TAB
// --------------------------------------------------

class CalendarTab extends StatefulWidget {
  final List<Task> tasks;

  const CalendarTab({super.key, required this.tasks});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime selectedDate = DateTime.now();

  bool sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final selectedTasks = widget.tasks
        .where((task) => sameDay(task.dueDate, selectedDate))
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Calendar',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Keep track of your deadlines.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [pink, lavender]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.calendar_month, size: 45, color: darkText),
                const SizedBox(height: 10),
                Text(
                  '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                  child: const Text('Choose Date'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          const Text(
            'Tasks for Selected Date',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 12),

          if (selectedTasks.isEmpty)
            const EmptyState(message: 'No tasks scheduled for this date.')
          else
            ...selectedTasks.map(
              (task) => TaskCard(
                task: task,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TaskDetailsScreen(task: task),
                    ),
                  ).then((_) => setState(() {}));
                },
              ),
            ),

          const SizedBox(height: 15),
          Text(
            '${widget.tasks.length} total scheduled tasks',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// NOTES TAB
// --------------------------------------------------

class NotesTab extends StatelessWidget {
  final List<Note> notes;
  final VoidCallback onAdd;
  final Function(Note) onEdit;
  final Function(Note) onDelete;

  const NotesTab({
    super.key,
    required this.notes,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'My Notes',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Your thoughts, reminders, and ideas.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          if (notes.isEmpty)
            const EmptyState(message: 'No notes yet. Create your first note!'),

          ...notes.map(
            (note) => Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onEdit(note),
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.sticky_note_2_outlined,
                            color: purple,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              note.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                                color: darkText,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                onEdit(note);
                              } else {
                                onDelete(note);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        note.content,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: darkText),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Updated: ${note.date.month}/${note.date.day}/${note.date.year}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// NOTE FORM
// --------------------------------------------------

class NoteFormScreen extends StatefulWidget {
  final Note? note;

  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note?.title ?? '');
    contentController = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text(
              'Note Details',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: titleController,
              decoration: inputDecoration('Note title'),
              validator: requiredValidator,
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: contentController,
              maxLines: 9,
              decoration: inputDecoration('Write your notes here...'),
              validator: requiredValidator,
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                Navigator.pop(
                  context,
                  Note(
                    title: titleController.text.trim(),
                    content: contentController.text.trim(),
                    date: DateTime.now(),
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Save Note'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// STUDENT PROFILE TAB
// --------------------------------------------------

class ProfileTab extends StatelessWidget {
  final Map<String, String> profile;
  final int taskCount;
  final int completedCount;
  final VoidCallback onEdit;
  final VoidCallback onProgress;

  const ProfileTab({
    super.key,
    required this.profile,
    required this.taskCount,
    required this.completedCount,
    required this.onEdit,
    required this.onProgress,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'My Profile',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [pink, lavender]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 48, color: purple),
                ),
                const SizedBox(height: 12),
                Text(
                  profile['name']!.isEmpty ? 'Student Name' : profile['name']!,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                Text(
                  profile['course']!.isEmpty ? 'Student' : profile['course']!,
                  style: const TextStyle(color: darkText),
                ),
                const SizedBox(height: 15),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: darkText,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Personal Information',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 12),

          DetailRow(label: 'Full Name', value: profile['name']!),
          DetailRow(
            label: 'School',
            value: profile['school']!.isEmpty
                ? 'Not provided'
                : profile['school']!,
          ),
          DetailRow(
            label: 'Course / Grade',
            value: profile['course']!.isEmpty
                ? 'Not provided'
                : profile['course']!,
          ),
          DetailRow(
            label: 'Year Level',
            value: profile['year']!.isEmpty ? 'Not provided' : profile['year']!,
          ),
          DetailRow(
            label: 'Section',
            value: profile['section']!.isEmpty
                ? 'Not provided'
                : profile['section']!,
          ),
          DetailRow(
            label: 'Email',
            value: profile['email']!.isEmpty
                ? 'Not provided'
                : profile['email']!,
          ),

          const SizedBox(height: 15),

          const Text(
            'My Planner',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 12),

          SummaryCard(
            title: 'Total Tasks',
            count: taskCount,
            icon: Icons.assignment_outlined,
            color: lavender,
          ),
          const SizedBox(height: 10),
          SummaryCard(
            title: 'Completed Tasks',
            count: completedCount,
            icon: Icons.check_circle_outline,
            color: const Color(0xFFDDF2E1),
          ),

          const SizedBox(height: 15),

          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            leading: const Icon(Icons.analytics_outlined, color: purple),
            title: const Text('View Progress'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 15),
            onTap: onProgress,
          ),

          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Taskly • Your Student Life, Organized.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// EDIT STUDENT PROFILE
// --------------------------------------------------

class ProfileFormScreen extends StatefulWidget {
  final Map<String, String> profile;

  const ProfileFormScreen({super.key, required this.profile});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController schoolController;
  late TextEditingController courseController;
  late TextEditingController yearController;
  late TextEditingController sectionController;
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.profile['name']);
    schoolController = TextEditingController(text: widget.profile['school']);
    courseController = TextEditingController(text: widget.profile['course']);
    yearController = TextEditingController(text: widget.profile['year']);
    sectionController = TextEditingController(text: widget.profile['section']);
    emailController = TextEditingController(text: widget.profile['email']);
  }

  @override
  void dispose() {
    nameController.dispose();
    schoolController.dispose();
    courseController.dispose();
    yearController.dispose();
    sectionController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Student Profile')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: nameController,
              decoration: inputDecoration('Full Name'),
              validator: requiredValidator,
            ),
            const SizedBox(height: 15),

            TextFormField(
              controller: schoolController,
              decoration: inputDecoration('School Name'),
            ),
            const SizedBox(height: 15),

            TextFormField(
              controller: courseController,
              decoration: inputDecoration('Course / Grade Level'),
            ),
            const SizedBox(height: 15),

            TextFormField(
              controller: yearController,
              decoration: inputDecoration('Year Level'),
            ),
            const SizedBox(height: 15),

            TextFormField(
              controller: sectionController,
              decoration: inputDecoration('Section'),
            ),
            const SizedBox(height: 15),

            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: inputDecoration('Email Address'),
              validator: (value) {
                if (value != null &&
                    value.trim().isNotEmpty &&
                    !value.contains('@')) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),

            const SizedBox(height: 25),

            ElevatedButton.icon(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                Navigator.pop(context, {
                  'name': nameController.text.trim(),
                  'school': schoolController.text.trim(),
                  'course': courseController.text.trim(),
                  'year': yearController.text.trim(),
                  'section': sectionController.text.trim(),
                  'email': emailController.text.trim(),
                });
              },
              icon: const Icon(Icons.save),
              label: const Text('Save Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PROGRESS SCREEN
// --------------------------------------------------

class ProgressScreen extends StatelessWidget {
  final List<Task> tasks;

  const ProgressScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final completed = tasks.where((task) => task.isCompleted).length;
    final pending = tasks.where((task) => !task.isCompleted).length;
    final overdue = tasks.where((task) => task.isOverdue).length;
    final percent = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [pink, lavender]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Text(
                  'Overall Completion',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 130,
                  width: 130,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: percent,
                        strokeWidth: 12,
                        backgroundColor: Colors.white,
                        color: purple,
                      ),
                      Center(
                        child: Text(
                          '${(percent * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: darkText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Text('$completed out of $total tasks completed'),
              ],
            ),
          ),

          const SizedBox(height: 25),

          SummaryCard(
            title: 'Total Tasks',
            count: total,
            icon: Icons.assignment_outlined,
            color: lavender,
          ),
          const SizedBox(height: 12),
          SummaryCard(
            title: 'Completed',
            count: completed,
            icon: Icons.check_circle_outline,
            color: const Color(0xFFDDF2E1),
          ),
          const SizedBox(height: 12),
          SummaryCard(
            title: 'Pending',
            count: pending,
            icon: Icons.pending_actions,
            color: pink,
          ),
          const SizedBox(height: 12),
          SummaryCard(
            title: 'Overdue',
            count: overdue,
            icon: Icons.warning_amber_outlined,
            color: const Color(0xFFFFE1D8),
          ),

          const SizedBox(height: 25),
          const Text(
            'Keep going! Every completed task is progress. 🌸',
            textAlign: TextAlign.center,
            style: TextStyle(color: darkText, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// SHARED DETAIL ROW
// --------------------------------------------------

class DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const DetailRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? 'Not provided' : value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: darkText,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// EMPTY STATE
// --------------------------------------------------

class EmptyState extends StatelessWidget {
  final String message;

  const EmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(35),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined, size: 55, color: purple),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: darkText, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// FORM HELPERS
// --------------------------------------------------

String? requiredValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'This field is required.';
  }
  return null;
}

InputDecoration inputDecoration(String hint, {IconData? icon}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon, color: purple),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFE9DDEF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: purple, width: 1.5),
    ),
  );
}
