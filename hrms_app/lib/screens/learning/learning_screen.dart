import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});
  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  @override
  void initState() { super.initState(); _tabs = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    final _courses = [
      _Course('Advanced Flutter & Dart', 'Mobile Dev', 'Udemy', '12h', 4.8, 82, ext.primary, 'Recommended based on your Skill DNA'),
      _Course('Kubernetes for Developers', 'DevOps', 'Coursera', '8h', 4.6, 0, ext.success, 'Skill gap: L5 role requirement'),
      _Course('System Design Fundamentals', 'Architecture', 'LinkedIn', '6h', 4.9, 35, ext.warning, 'Trending in your team'),
      _Course('Go Language Essentials', 'Backend', 'Udemy', '10h', 4.7, 0, ext.accent, 'Skill gap: L5 role requirement'),
      _Course('AWS Solutions Architect', 'Cloud', 'AWS', '20h', 4.8, 60, ext.info, 'Mandatory by Manager'),
    ];

    return Scaffold(
      backgroundColor: ext.background,
      appBar: AppBar(
        title: const Text('Learning & Development'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: ext.primary,
          unselectedLabelColor: ext.textSecondary,
          indicatorColor: ext.primary,
          labelStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'For You'), Tab(text: 'My Courses'), Tab(text: 'Paths')],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _CourseList(courses: _courses, ext: ext),
          _CourseList(courses: _courses.where((c) => c.progress > 0).toList(), ext: ext),
          _LearningPaths(ext: ext),
        ],
      ),
    );
  }
}

class _Course {
  final String title, category, provider, duration, reason;
  final double rating;
  final int progress;
  final Color color;
  _Course(this.title, this.category, this.provider, this.duration, this.rating, this.progress, this.color, this.reason);
}

class _CourseList extends StatelessWidget {
  final List<_Course> courses;
  final AppThemeExtension ext;
  const _CourseList({required this.courses, required this.ext});
  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) return const EmptyState(icon: Icons.school_outlined, title: 'No courses yet', subtitle: 'Start a course to see it here.');
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      itemBuilder: (_, i) => _CourseCard(course: courses[i], ext: ext),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final _Course course;
  final AppThemeExtension ext;
  const _CourseCard({required this.course, required this.ext});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: course.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.play_circle_outline, color: course.color, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 13, color: ext.textPrimary)),
            Text('${course.provider} · ${course.duration}', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 13),
              Text(' ${course.rating}', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600, color: ext.textPrimary)),
            ]),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: ext.surfaceVariant, borderRadius: BorderRadius.circular(4)),
                child: Text(course.category, style: GoogleFonts.outfit(fontSize: 9, color: ext.textTertiary))),
          ]),
        ]),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: ext.accent.withOpacity(0.07), borderRadius: BorderRadius.circular(6)),
            child: Row(children: [
              Icon(Icons.smart_toy_outlined, size: 11, color: ext.accent),
              const SizedBox(width: 4),
              Text(course.reason, style: GoogleFonts.outfit(fontSize: 11, color: ext.accent)),
            ])),
        if (course.progress > 0) ...[
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Progress', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
            Text('${course.progress}%', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: course.color)),
          ]),
          const SizedBox(height: 4),
          ClipRRect(borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: course.progress / 100, backgroundColor: course.color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation(course.color), minHeight: 6)),
        ],
        const SizedBox(height: 10),
        SizedBox(width: double.infinity,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(foregroundColor: course.color, side: BorderSide(color: course.color),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 10)),
            child: Text(course.progress > 0 ? 'Continue Learning' : 'Start Course'),
          ),
        ),
      ]),
    );
  }
}

class _LearningPaths extends StatelessWidget {
  final AppThemeExtension ext;
  const _LearningPaths({required this.ext});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _pathCard('Senior to Staff Engineer', [_Course('System Design', 'Arch', 'LinkedIn', '6h', 4.9, 35, ext.primary, '')], 35, ext.primary, ext),
      _pathCard('AWS Cloud Practitioner', [_Course('AWS Fundamentals', 'Cloud', 'AWS', '20h', 4.8, 60, ext.info, '')], 60, ext.info, ext),
      _pathCard('Engineering Manager Track', [_Course('Leadership 101', 'Management', 'Coursera', '8h', 4.7, 0, ext.success, '')], 0, ext.success, ext),
    ]);
  }

  Widget _pathCard(String title, List<_Course> courses, int progress, Color color, AppThemeExtension ext) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ext.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: ext.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.route_outlined, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14, color: ext.textPrimary))),
          Text('$progress%', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: progress / 100, backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(color), minHeight: 6)),
        const SizedBox(height: 8),
        Text('${courses.length + 2} courses · Estimated 34 hours', style: GoogleFonts.outfit(fontSize: 11, color: ext.textSecondary)),
      ]),
    );
  }
}
