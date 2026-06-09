import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/organization_provider.dart';
import '../../models/organization.dart';
import '../../utils/app_constants.dart';

class OrganizationStructureScreen extends StatefulWidget {
  const OrganizationStructureScreen({super.key});

  @override
  State<OrganizationStructureScreen> createState() => _OrganizationStructureScreenState();
}

class _OrganizationStructureScreenState extends State<OrganizationStructureScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrganizationProvider>(context, listen: false).fetchAll();
    });
  }

  void _showFeedback(String msg, {bool isError = false}) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: TextStyle(color: ext.surface)),
        backgroundColor: isError ? ext.error : ext.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    return Stack(
      children: [
        Scaffold(
          backgroundColor: ext.background,
          appBar: AppBar(
            title: const Text('Enterprise Structure'),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: ext.primary,
              unselectedLabelColor: ext.textSecondary,
              indicatorColor: ext.primary,
              tabs: const [
                Tab(text: 'Branches'),
                Tab(text: 'Departments'),
                Tab(text: 'Designations'),
                Tab(text: 'Roles'),
              ],
            ),
          ),
          body: Consumer<OrganizationProvider>(
            builder: (context, org, _) {
              if (org.isLoading) return const Center(child: CircularProgressIndicator());

              return TabBarView(
                controller: _tabController,
                children: [
                  _BranchList(items: org.branches, ext: ext),
                  _DeptList(items: org.departments, ext: ext),
                  _DesignationList(items: org.designations, ext: ext),
                  _RoleList(items: org.roles, ext: ext),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddDialog(ext),
            backgroundColor: ext.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Component', style: TextStyle(color: Colors.white)),
          ),
        ),
        if (_isProcessing)
          Container(
            color: Colors.black26,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  void _showAddDialog(AppThemeExtension ext) {
    final index = _tabController.index;
    if (index == 0) _showBranchDialog(ext: ext);
    else if (index == 1) _showDeptDialog(ext: ext);
    else if (index == 2) _showDesignationDialog(ext: ext);
    else if (index == 3) _showRoleDialog(ext: ext);
  }

  // --- Dialogs ---

  Future<void> _handleAction(Future<bool> Function() action, String successMsg) async {
    setState(() => _isProcessing = true);
    try {
      final success = await action();
      if (success) {
        _showFeedback(successMsg);
      } else {
        _showFeedback('Action failed. Please try again.', isError: true);
      }
    } catch (e) {
      _showFeedback('An error occurred: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showBranchDialog({Branch? branch, required AppThemeExtension ext}) {
    final nameCtrl = TextEditingController(text: branch?.name);
    final cityCtrl = TextEditingController(text: branch?.city);
    final phoneCtrl = TextEditingController(text: branch?.phone);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ext.surface,
        title: Text(branch == null ? 'Add Branch' : 'Edit Branch', style: TextStyle(color: ext.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Branch Name', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
            TextField(controller: cityCtrl, decoration: InputDecoration(labelText: 'City', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
            TextField(controller: phoneCtrl, decoration: InputDecoration(labelText: 'Phone', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: ext.textSecondary))),
          ElevatedButton(
            onPressed: _isProcessing ? null : () {
              _handleAction(() async {
                Navigator.pop(ctx);
                final data = {'name': nameCtrl.text, 'city': cityCtrl.text, 'phone': phoneCtrl.text, 'isActive': true};
                return branch == null 
                    ? Provider.of<OrganizationProvider>(context, listen: false).addBranch(data)
                    : Provider.of<OrganizationProvider>(context, listen: false).updateBranch(branch.id, data);
              }, branch == null ? 'Branch added' : 'Branch updated');
            },
            style: ElevatedButton.styleFrom(backgroundColor: ext.primary, foregroundColor: Colors.white),
            child: _isProcessing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeptDialog({Department? dept, required AppThemeExtension ext}) {
    final nameCtrl = TextEditingController(text: dept?.name);
    final descCtrl = TextEditingController(text: dept?.description);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ext.surface,
        title: Text(dept == null ? 'Add Department' : 'Edit Department', style: TextStyle(color: ext.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Department Name', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
            TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Description', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: ext.textSecondary))),
          ElevatedButton(
            onPressed: _isProcessing ? null : () {
              _handleAction(() async {
                Navigator.pop(ctx);
                final data = {'name': nameCtrl.text, 'description': descCtrl.text, 'isActive': true};
                return dept == null 
                    ? Provider.of<OrganizationProvider>(context, listen: false).addDepartment(data)
                    : Provider.of<OrganizationProvider>(context, listen: false).updateDepartment(dept.id, data);
              }, dept == null ? 'Department added' : 'Department updated');
            },
            style: ElevatedButton.styleFrom(backgroundColor: ext.primary, foregroundColor: Colors.white),
            child: _isProcessing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDesignationDialog({Designation? desig, required AppThemeExtension ext}) {
    final nameCtrl = TextEditingController(text: desig?.name);
    final levelCtrl = TextEditingController(text: desig?.level);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ext.surface,
        title: Text(desig == null ? 'Add Designation' : 'Edit Designation', style: TextStyle(color: ext.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Designation Name', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
            TextField(controller: levelCtrl, decoration: InputDecoration(labelText: 'Level (e.g. L4)', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: ext.textSecondary))),
          ElevatedButton(
            onPressed: _isProcessing ? null : () {
              Navigator.pop(ctx);
              _handleAction(() async {
                final data = {'name': nameCtrl.text, 'level': levelCtrl.text, 'isActive': true};
                return desig == null 
                    ? Provider.of<OrganizationProvider>(context, listen: false).addDesignation(data)
                    : Provider.of<OrganizationProvider>(context, listen: false).updateDesignation(desig.id, data);
              }, desig == null ? 'Designation added' : 'Designation updated');
            },
            style: ElevatedButton.styleFrom(backgroundColor: ext.primary, foregroundColor: Colors.white),
            child: _isProcessing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showRoleDialog({AppRole? role, required AppThemeExtension ext}) {
    final nameCtrl = TextEditingController(text: role?.name);
    final slugCtrl = TextEditingController(text: role?.slug);
    List<String> selectedPermissions = List.from(role?.permissions ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ext.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role == null ? 'Create New Role' : 'Edit Role', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, color: ext.textPrimary)),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Role Name (e.g. ROLE_HR_MANAGER)', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
              const SizedBox(height: 12),
              TextField(controller: slugCtrl, decoration: InputDecoration(labelText: 'Slug (e.g. hr-manager)', labelStyle: TextStyle(color: ext.textSecondary)), style: TextStyle(color: ext.textPrimary)),
              const SizedBox(height: 16),
              Text('Permissions', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: ext.textPrimary)),
              const SizedBox(height: 8),
              Container(
                height: 300,
                decoration: BoxDecoration(border: Border.all(color: ext.border), borderRadius: BorderRadius.circular(12)),
                child: ListView.builder(
                  itemCount: AppPermissions.allPermissions.length,
                  itemBuilder: (ctx, i) {
                    final perm = AppPermissions.allPermissions[i];
                    final isSelected = selectedPermissions.contains(perm);
                    return CheckboxListTile(
                      title: Text(perm, style: TextStyle(fontSize: 13, color: ext.textPrimary)),
                      value: isSelected,
                      dense: true,
                      activeColor: ext.primary,
                      checkColor: Colors.white,
                      onChanged: (v) {
                        setModalState(() {
                          if (v == true) selectedPermissions.add(perm);
                          else selectedPermissions.remove(perm);
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Save Role',
                width: double.infinity,
                isLoading: _isProcessing,
                onPressed: () {
                  final slug = slugCtrl.text.isEmpty 
                      ? nameCtrl.text.toLowerCase().replaceAll(' ', '_') 
                      : slugCtrl.text.toLowerCase().replaceAll(' ', '_');
                  
                  _handleAction(() async {
                    Navigator.pop(ctx);
                    final data = {
                      'name': nameCtrl.text,
                      'slug': slug,
                      'permissions': selectedPermissions
                    };
                    return role == null 
                        ? Provider.of<OrganizationProvider>(context, listen: false).addRole(data)
                        : Provider.of<OrganizationProvider>(context, listen: false).updateRole(role.id, data);
                  }, role == null ? 'Role created' : 'Role updated');
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchList extends StatelessWidget {
  final List<Branch> items;
  final AppThemeExtension ext;
  const _BranchList({required this.items, required this.ext});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(context, items[i].name, items[i].city ?? 'Location', items[i].isActive, Icons.location_on_outlined, ext,
          onEdit: () => (context.findAncestorStateOfType<_OrganizationStructureScreenState>())?._showBranchDialog(branch: items[i], ext: ext),
          onDelete: () => Provider.of<OrganizationProvider>(context, listen: false).deleteBranch(items[i].id)),
    );
  }
}

class _DeptList extends StatelessWidget {
  final List<Department> items;
  final AppThemeExtension ext;
  const _DeptList({required this.items, required this.ext});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(context, items[i].name, items[i].description ?? 'No description', items[i].isActive, Icons.business_outlined, ext,
          onEdit: () => (context.findAncestorStateOfType<_OrganizationStructureScreenState>())?._showDeptDialog(dept: items[i], ext: ext),
          onDelete: () => Provider.of<OrganizationProvider>(context, listen: false).deleteDepartment(items[i].id)),
    );
  }
}

class _DesignationList extends StatelessWidget {
  final List<Designation> items;
  final AppThemeExtension ext;
  const _DesignationList({required this.items, required this.ext});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(context, items[i].name, 'Level: ${items[i].level ?? 'N/A'}', items[i].isActive, Icons.work_outline, ext,
          onEdit: () => (context.findAncestorStateOfType<_OrganizationStructureScreenState>())?._showDesignationDialog(desig: items[i], ext: ext),
          onDelete: () => Provider.of<OrganizationProvider>(context, listen: false).deleteDesignation(items[i].id)),
    );
  }
}

class _RoleList extends StatelessWidget {
  final List<AppRole> items;
  final AppThemeExtension ext;
  const _RoleList({required this.items, required this.ext});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(context, items[i].name, '${items[i].permissions.length} Permissions', true, Icons.admin_panel_settings_outlined, ext,
          onEdit: () => (context.findAncestorStateOfType<_OrganizationStructureScreenState>())?._showRoleDialog(role: items[i], ext: ext),
          onDelete: () => Provider.of<OrganizationProvider>(context, listen: false).deleteRole(items[i].id)),
    );
  }
}

Widget _card(BuildContext context, String title, String sub, bool active, IconData icon, AppThemeExtension ext, {VoidCallback? onEdit, VoidCallback? onDelete}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: ext.border)),
    child: ListTile(
      leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: ext.primary.withOpacity(0.08), shape: BoxShape.circle),
          child: Icon(icon, color: ext.primary, size: 20)),
      title: Text(title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: ext.textPrimary)),
      subtitle: Text(sub, style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: Icon(Icons.edit_outlined, size: 20, color: ext.primary), onPressed: onEdit),
          IconButton(icon: Icon(Icons.delete_outline_rounded, size: 20, color: ext.error), onPressed: () => _confirmDelete(context, onDelete, ext)),
        ],
      ),
    ),
  );
}

void _confirmDelete(BuildContext context, VoidCallback? onDelete, AppThemeExtension ext) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: ext.surface,
      title: Text('Confirm Delete', style: TextStyle(color: ext.textPrimary)),
      content: Text('Are you sure you want to remove this component?', style: TextStyle(color: ext.textSecondary)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: ext.textSecondary))),
        TextButton(onPressed: () { onDelete?.call(); Navigator.pop(ctx); }, child: Text('Delete', style: TextStyle(color: ext.error))),
      ],
    ),
  );
}
