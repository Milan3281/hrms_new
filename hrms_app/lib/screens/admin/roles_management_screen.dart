import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/organization_provider.dart';

class RolesManagementScreen extends StatefulWidget {
  const RolesManagementScreen({super.key});

  @override
  State<RolesManagementScreen> createState() => _RolesManagementScreenState();
}

class _RolesManagementScreenState extends State<RolesManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrganizationProvider>(context, listen: false).fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: ext.background,
        appBar: AppBar(
          title: const Text('Organization Structure'),
          bottom: TabBar(
            labelColor: ext.primary,
            unselectedLabelColor: ext.textSecondary,
            indicatorColor: ext.primary,
            tabs: const [
              Tab(text: 'Departments'),
              Tab(text: 'Designations'),
              Tab(text: 'Branches'),
            ],
          ),
        ),
        body: Consumer<OrganizationProvider>(
          builder: (context, org, _) {
            if (org.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              children: [
                _buildList(
                    org.departments.map((e) => e.name).toList(), Icons.business_outlined, ext),
                _buildList(
                    org.designations.map((e) => e.name).toList(), Icons.work_outline, ext),
                _buildList(
                    org.branches.map((e) => e.name).toList(), Icons.location_city_outlined, ext),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          backgroundColor: ext.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildList(List<String> items, IconData icon, AppThemeExtension ext) {
    if (items.isEmpty) {
      return Center(child: Text('No data found', style: TextStyle(color: ext.textSecondary)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: ext.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ext.border),
          ),
          child: ListTile(
            leading: Icon(icon, color: ext.primary, size: 20),
            title: Text(
              items[i],
              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: ext.textPrimary),
            ),
            trailing: Icon(Icons.chevron_right, size: 18, color: ext.textSecondary),
            onTap: () {},
          ),
        );
      },
    );
  }
}
