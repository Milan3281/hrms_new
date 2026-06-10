import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/task_provider.dart';
import '../../providers/employee_provider.dart';
import '../../models/task.dart' as model;

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _isKanban = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
      Provider.of<EmployeeProvider>(context, listen: false).fetchEmployees();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Company Tasks'),
        actions: [
          IconButton(icon: Icon(_isKanban ? Icons.list_rounded : Icons.view_kanban_outlined), onPressed: () => setState(() => _isKanban = !_isKanban)),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          isScrollable: true,
          tabs: const [Tab(text: 'All'), Tab(text: 'In Progress'), Tab(text: 'Pending'), Tab(text: 'Done')],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTaskDialog(ext: ext),
        backgroundColor: ext.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Task', style: TextStyle(color: Colors.white)),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          final tasks = provider.tasks;
          if (_isKanban) return _buildKanban(tasks, ext);
          return TabBarView(
            controller: _tabs,
            children: [
              _TaskList(tasks: tasks, ext: ext),
              _TaskList(tasks: tasks.where((t) => t.status.toLowerCase() == 'in_progress').toList(), ext: ext),
              _TaskList(tasks: tasks.where((t) => t.status.toLowerCase() == 'todo' || t.status.toLowerCase() == 'pending').toList(), ext: ext),
              _TaskList(tasks: tasks.where((t) => t.status.toLowerCase() == 'done' || t.status.toLowerCase() == 'completed').toList(), ext: ext),
            ],
          );
        },
      ),
    );
  }

  void _showTaskDialog({model.Task? task, required AppThemeExtension ext}) {
    final titleCtrl = TextEditingController(text: task?.title);
    final descCtrl = TextEditingController(text: task?.description);
    final categoryCtrl = TextEditingController(text: task?.category);
    String priority = task?.priority ?? 'medium';
    int? assignedTo;
    DateTime? dueDate = task?.dueDate ?? DateTime.now().add(const Duration(days: 7));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ext.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(task == null ? 'Create Task' : 'Edit Task', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: ext.textPrimary)),
              TextField(controller: titleCtrl, decoration: InputDecoration(labelText: 'Title', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
              TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Description', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
              TextField(controller: categoryCtrl, decoration: InputDecoration(labelText: 'Category', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: priority,
                      dropdownColor: ext.surface,
                      items: ['low', 'medium', 'high'].map((p) => DropdownMenuItem(value: p, child: Text(p.toUpperCase(), style: TextStyle(color: ext.textPrimary)))).toList(),
                      onChanged: (v) => setModalState(() => priority = v!),
                      decoration: InputDecoration(labelText: 'Priority', labelStyle: TextStyle(color: ext.textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(context: ctx, initialDate: dueDate!, firstDate: DateTime.now(), lastDate: DateTime(2100));
                        if (picked != null) setModalState(() => dueDate = picked);
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: 'Due Date', labelStyle: TextStyle(color: ext.textSecondary)),
                        child: Text(DateFormat('yyyy-MM-dd').format(dueDate!), style: TextStyle(color: ext.textPrimary)),
                      ),
                    ),
                  ),
                ],
              ),
              Consumer<EmployeeProvider>(
                builder: (ctx, emp, _) => DropdownButtonFormField<int>(
                  dropdownColor: ext.surface,
                  items: emp.employees.map((e) => DropdownMenuItem(value: e.id, child: Text(e.fullName, style: TextStyle(color: ext.textPrimary)))).toList(),
                  onChanged: (v) => setModalState(() => assignedTo = v),
                  decoration: InputDecoration(labelText: 'Assign To', labelStyle: TextStyle(color: ext.textSecondary)),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final data = {
                    'title': titleCtrl.text,
                    'description': descCtrl.text,
                    'priority': priority,
                    'category': categoryCtrl.text,
                    'due_date': DateFormat('yyyy-MM-dd').format(dueDate!),
                    if (assignedTo != null) 'assigned_to': assignedTo,
                    if (task != null) 'status': task.status
                  };
                  final success = task == null 
                      ? await Provider.of<TaskProvider>(context, listen: false).addTask(data)
                      : await Provider.of<TaskProvider>(context, listen: false).updateTask(task.id, data);
                  if (success && mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(backgroundColor: ext.primary, foregroundColor: Colors.white),
                child: const Text('Save Task'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKanban(List<model.Task> tasks, AppThemeExtension ext) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: ['todo', 'in_progress', 'done'].map((s) {
          final filtered = tasks.where((t) => t.status.toLowerCase() == s).toList();
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.toUpperCase(), style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: ext.textSecondary)),
                const SizedBox(height: 12),
                Expanded(child: ListView.builder(itemCount: filtered.length, itemBuilder: (ctx, i) => _TaskCard(task: filtered[i], ext: ext, onEdit: () => _showTaskDialog(task: filtered[i], ext: ext)))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  final List<model.Task> tasks;
  final AppThemeExtension ext;
  const _TaskList({required this.tasks, required this.ext});
  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return Center(child: Text('No tasks found', style: TextStyle(color: ext.textSecondary)));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, i) => _TaskCard(task: tasks[i], ext: ext, onEdit: () => (context.findAncestorStateOfType<_TasksScreenState>())?._showTaskDialog(task: tasks[i], ext: ext)),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final model.Task task;
  final AppThemeExtension ext;
  final VoidCallback? onEdit;
  const _TaskCard({required this.task, required this.ext, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: ext.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: ext.border)),
      elevation: 0,
      child: ListTile(
        title: Text(task.title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: ext.textPrimary)),
        subtitle: Text(task.status.toUpperCase(), style: TextStyle(fontSize: 10, color: ext.textSecondary)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopupMenuButton<String>(
              icon: Icon(Icons.swap_horiz_rounded, size: 18, color: ext.textSecondary),
              color: ext.surface,
              onSelected: (val) {
                Provider.of<TaskProvider>(context, listen: false).changeTaskStatus(task.id, val);
              },
              itemBuilder: (ctx) => ['todo', 'in_progress', 'completed', 'pending', 'done'].map((s) => PopupMenuItem(
                value: s,
                child: Text(s.toUpperCase(), style: TextStyle(color: ext.textPrimary)),
              )).toList(),
            ),
            IconButton(icon: Icon(Icons.edit_outlined, size: 18, color: ext.textSecondary), onPressed: onEdit),
            IconButton(icon: Icon(Icons.delete_outline, size: 18, color: ext.error), onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: ext.surface,
                  title: Text('Delete Task', style: TextStyle(color: ext.textPrimary)),
                  content: Text('Are you sure you want to delete this task?', style: TextStyle(color: ext.textSecondary)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: ext.error, foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(ctx, true), 
                      child: const Text('Delete')
                    ),
                  ],
                )
              );
              if (confirm == true && context.mounted) {
                Provider.of<TaskProvider>(context, listen: false).deleteTask(task.id);
              }
            }),
          ],
        ),
      ),
    );
  }
}
