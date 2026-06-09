import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/support_provider.dart';
import '../../models/support.dart' as model;

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SupportProvider>(context, listen: false).fetchTickets();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Support & Tickets'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'My Tickets'),
            Tab(text: 'Open'),
            Tab(text: 'Resolved'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTicketSheet(context, ext),
        backgroundColor: ext.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('New Ticket',
            style: GoogleFonts.outfit(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: Consumer<SupportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final tickets = provider.tickets;

          return TabBarView(
            controller: _tabs,
            children: [
              _TicketList(tickets: tickets, ext: ext),
              _TicketList(
                  tickets: tickets.where((t) => t.status.toLowerCase() == 'open' || t.status.toLowerCase() == 'in_progress').toList(), ext: ext),
              _TicketList(
                  tickets: tickets.where((t) => t.status.toLowerCase() == 'resolved' || t.status.toLowerCase() == 'closed').toList(), ext: ext),
            ],
          );
        },
      ),
    );
  }

  void _showCreateTicketSheet(BuildContext context, AppThemeExtension ext) {
    final categories = ['Payroll', 'IT Request', 'HR Query', 'Finance',
        'Facility', 'Compliance', 'Other'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ext.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Raise a Support Ticket',
                  style: GoogleFonts.outfit(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: ext.textPrimary)),
              const SizedBox(height: 16),
              TextField(
                style: TextStyle(color: ext.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Subject / Title',
                  labelStyle: TextStyle(color: ext.textSecondary),
                  prefixIcon: Icon(Icons.title_outlined, color: ext.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: 'Payroll',
                dropdownColor: ext.surface,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c, style: TextStyle(color: ext.textPrimary))))
                    .toList(),
                onChanged: (_) {},
                decoration: InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: ext.textSecondary),
                    prefixIcon: Icon(Icons.category_outlined, color: ext.textSecondary)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: 'Medium',
                dropdownColor: ext.surface,
                items: ['High', 'Medium', 'Low']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p, style: TextStyle(color: ext.textPrimary))))
                    .toList(),
                onChanged: (_) {},
                decoration: InputDecoration(
                    labelText: 'Priority',
                    labelStyle: TextStyle(color: ext.textSecondary),
                    prefixIcon: Icon(Icons.flag_outlined, color: ext.textSecondary)),
              ),
              const SizedBox(height: 12),
              TextField(
                maxLines: 4,
                style: TextStyle(color: ext.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: TextStyle(color: ext.textSecondary),
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                      padding: const EdgeInsets.only(bottom: 60),
                      child: Icon(Icons.description_outlined, color: ext.textSecondary)),
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Submit Ticket',
                width: double.infinity,
                icon: Icons.send_rounded,
                onPressed: () => Navigator.pop(ctx),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  final List<model.SupportTicket> tickets;
  final AppThemeExtension ext;
  const _TicketList({required this.tickets, required this.ext});

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return const EmptyState(
        icon: Icons.support_agent_outlined,
        title: 'No tickets',
        subtitle: 'You have no tickets in this category.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tickets.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => _showTicketDetail(context, tickets[i]),
        child: _TicketCard(ticket: tickets[i], ext: ext),
      ),
    );
  }

  void _showTicketDetail(BuildContext context, model.SupportTicket ticket) {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TicketDetailScreen(ticket: ticket)));
  }
}

class _TicketCard extends StatelessWidget {
  final model.SupportTicket ticket;
  final AppThemeExtension ext;
  const _TicketCard({required this.ticket, required this.ext});

  @override
  Widget build(BuildContext context) {
    Color pc;
    switch (ticket.priority.toLowerCase()) {
      case 'high':
        pc = ext.error;
        break;
      case 'medium':
        pc = ext.warning;
        break;
      default:
        pc = ext.success;
    }

    StatusType st;
    switch (ticket.status.toLowerCase()) {
      case 'open':
        st = StatusType.warning;
        break;
      case 'in_progress':
        st = StatusType.info;
        break;
      default:
        st = StatusType.success;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('TKT-${ticket.id}',
                  style: GoogleFonts.outfit(
                      fontSize: 11,
                      color: ext.primary,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              StatusBadge(label: ticket.status.toUpperCase(), type: st),
            ],
          ),
          const SizedBox(height: 6),
          Text(ticket.title,
              style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ext.textPrimary)),
          const SizedBox(height: 8),
          Row(
            children: [
              _chip(Icons.category_outlined, ticket.category,
                  ext.textSecondary, ext),
              const SizedBox(width: 8),
              _chip(Icons.flag_outlined, ticket.priority.toUpperCase(), pc, ext),
              const Spacer(),
              Icon(Icons.access_time,
                  size: 12, color: ext.textTertiary),
              const SizedBox(width: 4),
              Text(DateFormat('MMM d').format(ticket.createdAt),
                  style: GoogleFonts.outfit(
                      fontSize: 11, color: ext.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color, AppThemeExtension ext) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 11, fontWeight: FontWeight.w500, color: color)),
        ],
      ),
    );
  }
}

// ── Ticket Detail Screen ──────────────────────────────────────────
class TicketDetailScreen extends StatefulWidget {
  final model.SupportTicket ticket;
  const TicketDetailScreen({super.key, required this.ticket});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _replyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    
    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: Text('TKT-${widget.ticket.id}'),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ticket header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ext.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ext.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                                label: widget.ticket.status.toUpperCase(),
                                type: widget.ticket.status.toLowerCase() == 'open'
                                    ? StatusType.warning
                                    : StatusType.success),
                            Text(DateFormat('MMM d, h:mm a').format(widget.ticket.createdAt),
                                style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    color: ext.textTertiary)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(widget.ticket.title,
                            style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ext.textPrimary)),
                        if (widget.ticket.description != null) ...[
                          const SizedBox(height: 8),
                          Text(widget.ticket.description!,
                              style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  color: ext.textSecondary,
                                  height: 1.4)),
                        ],
                        const SizedBox(height: 12),
                        InfoRow(
                            icon: Icons.category_outlined,
                            label: 'Category',
                            value: widget.ticket.category),
                        InfoRow(
                            icon: Icons.flag_outlined,
                            label: 'Priority',
                            value: widget.ticket.priority.toUpperCase(),
                            iconColor: widget.ticket.priority.toLowerCase() == 'high'
                                ? ext.error
                                : ext.warning),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Timeline
                  const SectionHeader(title: 'Activity Timeline'),
                  const SizedBox(height: 12),
                  _timelineItem('Ticket Raised', 'You raised this ticket',
                      DateFormat('h:mm a').format(widget.ticket.createdAt), ext.primary, true, ext),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          // Reply box
          if (widget.ticket.status.toLowerCase() != 'resolved')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: ext.surface,
                border: Border(top: BorderSide(color: ext.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      style: TextStyle(color: ext.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Add a reply...',
                        hintStyle: TextStyle(color: ext.textSecondary),
                        filled: true,
                        fillColor: ext.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: ext.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _timelineItem(String title, String desc, String time, Color color,
      bool isFirst, AppThemeExtension ext) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            if (!isFirst)
              Container(width: 2, height: 48, color: ext.border),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title,
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: ext.textPrimary)),
                    Text(time,
                        style: GoogleFonts.outfit(
                            fontSize: 11, color: ext.textTertiary)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(desc,
                    style: GoogleFonts.outfit(
                        fontSize: 12, color: ext.textSecondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
