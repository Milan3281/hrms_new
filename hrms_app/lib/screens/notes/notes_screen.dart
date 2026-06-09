import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _isGrid = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    final _notes = [
      _Note('Q2 Performance Notes', 'Key observations from team reviews. Priya exceeds expectations on delivery speed…',
          'Personal', 'May 10', ext.primary, Icons.sticky_note_2_outlined),
      _Note('Onboarding Checklist - Batch 5', 'Welcome kit ✅ | ID Card ✅ | Laptop setup ⏳ | Buddy assigned ⏳',
          'Team', 'May 8', ext.success, Icons.checklist_outlined),
      _Note('Leave Policy Update Summary', 'New WFH policy effective June 1. Max 3 days/week for permanent employees…',
          'Organization', 'May 5', ext.warning, Icons.policy_outlined),
      _Note('Interview Notes - Flutter Dev', 'Candidate: Arjun Mehta. Strong Flutter + Dart. Moderate backend. Recommend L3.',
          'Personal', 'May 3', ext.accent, Icons.person_search_outlined),
      _Note('Payroll Anomalies - April', 'EMP0042 OT mismatch. EMP0078 bank file failed. Follow up with Finance.',
          'Team', 'Apr 30', ext.error, Icons.receipt_long_outlined),
      _Note('Team Building Ideas 2026', 'Cubbon Park outing ✅ | Escape room | Cooking class | Hackathon',
          'Team', 'Apr 22', ext.info, Icons.celebration_outlined),
    ];

    final _files = [
      _FileItem('Offer_Letter_Template.docx', 'HR Templates', '245 KB', Icons.description_outlined, ext.primary),
      _FileItem('Q1_2026_Payroll_Register.xlsx', 'Payroll Reports', '1.2 MB', Icons.table_chart_outlined, ext.success),
      _FileItem('Employee_Handbook_v3.2.pdf', 'Policies', '4.8 MB', Icons.menu_book_outlined, ext.error),
      _FileItem('Appraisal_Form_Template.xlsx', 'Performance', '320 KB', Icons.assignment_outlined, ext.warning),
      _FileItem('WFH_Policy_June2026.pdf', 'Policies', '198 KB', Icons.work_history_outlined, ext.info),
      _FileItem('Org_Chart_May2026.png', 'HR Documents', '890 KB', Icons.account_tree_outlined, ext.accent),
    ];

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Notes & Files'),
        actions: [
          IconButton(
            icon: Icon(_isGrid ? Icons.view_list_outlined : Icons.grid_view_outlined),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'My Notes'), Tab(text: 'Shared'), Tab(text: 'Files')],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewNoteSheet(context, ext),
        backgroundColor: ext.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('New', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildNotesList(context, _notes.where((n) => n.scope == 'Personal').toList(), ext),
          _buildNotesList(context, _notes.where((n) => n.scope == 'Team' || n.scope == 'Organization').toList(), ext),
          _buildFilesList(context, _files, ext),
        ],
      ),
    );
  }

  Widget _buildNotesList(BuildContext context, List<_Note> notes, AppThemeExtension ext) {
    if (notes.isEmpty) {
      return const EmptyState(
        icon: Icons.sticky_note_2_outlined,
        title: 'No notes yet',
        subtitle: 'Tap + to create your first note.',
      );
    }
    if (_isGrid) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.9,
        ),
        itemCount: notes.length,
        itemBuilder: (_, i) => _NoteGridCard(note: notes[i], ext: ext),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (_, i) => _NoteListCard(note: notes[i], ext: ext),
    );
  }

  Widget _buildFilesList(BuildContext context, List<_FileItem> files, AppThemeExtension ext) {
    return Column(
      children: [
        // Storage usage
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ext.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ext.border),
          ),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [
                Icon(Icons.cloud_outlined, color: ext.primary, size: 18),
                const SizedBox(width: 8),
                Text('Storage Used', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: ext.textPrimary)),
              ]),
              Text('3.2 GB / 10 GB', style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0.32,
                backgroundColor: ext.border,
                valueColor: AlwaysStoppedAnimation(ext.primary),
                minHeight: 8,
              ),
            ),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: files.length,
            itemBuilder: (_, i) => _FileCard(file: files[i], ext: ext),
          ),
        ),
      ],
    );
  }

  void _showNewNoteSheet(BuildContext context, AppThemeExtension ext) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ext.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('New Note', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: ext.textPrimary)),
            IconButton(icon: Icon(Icons.close, color: ext.textPrimary), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 12),
          TextField(style: TextStyle(color: ext.textPrimary), decoration: InputDecoration(hintText: 'Note title...', hintStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: ext.textTertiary), border: InputBorder.none)),
          TextField(style: TextStyle(color: ext.textPrimary), maxLines: 5, decoration: InputDecoration(hintText: 'Write your note here...', hintStyle: TextStyle(color: ext.textTertiary), border: InputBorder.none)),
          const SizedBox(height: 8),
          Row(children: [
            _editorBtn(Icons.format_bold_outlined, ext),
            _editorBtn(Icons.format_italic_outlined, ext),
            _editorBtn(Icons.format_list_bulleted_outlined, ext),
            _editorBtn(Icons.attach_file_outlined, ext),
            _editorBtn(Icons.alternate_email_outlined, ext),
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: ext.primary, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ]),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  Widget _editorBtn(IconData icon, AppThemeExtension ext) => IconButton(
    icon: Icon(icon, size: 20, color: ext.textSecondary),
    onPressed: () {},
    padding: const EdgeInsets.all(4),
    constraints: const BoxConstraints(),
  );
}

class _Note {
  final String title, body, scope, date;
  final Color color;
  final IconData icon;
  _Note(this.title, this.body, this.scope, this.date, this.color, this.icon);
}

class _NoteGridCard extends StatelessWidget {
  final _Note note;
  final AppThemeExtension ext;
  const _NoteGridCard({required this.note, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: note.color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: note.color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(note.icon, color: note.color, size: 20),
          Text(note.date, style: GoogleFonts.outfit(fontSize: 10, color: ext.textTertiary)),
        ]),
        const SizedBox(height: 10),
        Text(note.title, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: ext.textPrimary)),
        const SizedBox(height: 6),
        Expanded(child: Text(note.body, maxLines: 3, overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary, height: 1.4))),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: note.color.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
            child: Text(note.scope, style: GoogleFonts.outfit(fontSize: 10, color: note.color, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _NoteListCard extends StatelessWidget {
  final _Note note;
  final AppThemeExtension ext;
  const _NoteListCard({required this.note, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: note.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(note.icon, color: note.color, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(note.title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          const SizedBox(height: 4),
          Text(note.body, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(fontSize: 12, color: ext.textSecondary)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(note.date, style: GoogleFonts.outfit(fontSize: 11, color: ext.textTertiary)),
          const SizedBox(height: 4),
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: note.color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
              child: Text(note.scope, style: GoogleFonts.outfit(fontSize: 9, color: note.color, fontWeight: FontWeight.w600))),
        ]),
      ]),
    );
  }
}

class _FileItem {
  final String name, folder, size;
  final IconData icon;
  final Color color;
  _FileItem(this.name, this.folder, this.size, this.icon, this.color);
}

class _FileCard extends StatelessWidget {
  final _FileItem file;
  final AppThemeExtension ext;
  const _FileCard({required this.file, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: ext.border)),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: file.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(file.icon, color: file.color, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(file.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
          Text('${file.folder} · ${file.size}', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
        ])),
        IconButton(icon: Icon(Icons.more_vert, size: 18, color: ext.textTertiary), onPressed: () {
          showModalBottomSheet(context: context,
              backgroundColor: ext.surface,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
                ListTile(leading: Icon(Icons.remove_red_eye_outlined, color: ext.textPrimary), title: Text('Preview', style: TextStyle(color: ext.textPrimary)), onTap: () => Navigator.pop(context)),
                ListTile(leading: Icon(Icons.download_outlined, color: ext.textPrimary), title: Text('Download', style: TextStyle(color: ext.textPrimary)), onTap: () => Navigator.pop(context)),
                ListTile(leading: Icon(Icons.share_outlined, color: ext.textPrimary), title: Text('Share', style: TextStyle(color: ext.textPrimary)), onTap: () => Navigator.pop(context)),
                ListTile(leading: Icon(Icons.delete_outline, color: ext.error), title: Text('Delete', style: TextStyle(color: ext.error)), onTap: () => Navigator.pop(context)),
              ]));
        }),
      ]),
    );
  }
}
