import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../state/app_state.dart';
import '../widgets/custom_bottom_nav.dart';
import 'login_screen.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/ai_grade_badge.dart';

class MentorDashboard extends StatefulWidget {
  const MentorDashboard({super.key});
  @override
  State<MentorDashboard> createState() => _MentorDashboardState();
}

class _MentorDashboardState extends State<MentorDashboard>
    with TickerProviderStateMixin {
  int _navIndex = 0;
  late TabController _reviewTabController;
  late AnimationController _pulseController;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _navIndex = appState.navIndex;
    _pageController = PageController(initialPage: _navIndex);
    
    _reviewTabController = TabController(length: 2, vsync: this);
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _reviewTabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '??';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length > 1 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final myId = appState.currentUser?.id ?? 'mt_001';
    final projects = appState.projects;
    final reviewQueue = projects
        .where((p) => p.mentorId == myId)
        .expand((p) => p.milestones)
        .where((m) => m.status == 'under_review' || m.status == 'submitted')
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: PageView(
            controller: _pageController,
            onPageChanged: (i) {
              setState(() => _navIndex = i);
              appState.setNavIndex(i);
            },
            physics: const BouncingScrollPhysics(),
            children: [
              _buildDashboard(appState, reviewQueue),
              _buildReviewsTab(appState),
              _buildAnalyticsTab(appState),
              _buildProfileTab(appState),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _navIndex,
        items: mentorNavItems,
        onTap: (i) {
          _pageController.animateToPage(
            i,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
          );
        },
      ),
    );
  }

  // ─── DASHBOARD HOME ─────────────────────────────────────────────────────────
  Widget _buildDashboard(AppState appState, List<MilestoneModel> reviewQueue) {
    final myMentees = appState.projects
        .where((p) => p.mentorId == (appState.currentUser?.id ?? 'mt_001') && p.studentName.isNotEmpty)
        .toList();

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      physics: const BouncingScrollPhysics(),
      children: [
        // ── Header ──
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$greeting,',
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 13)),
                  Text('${appState.currentUser?.name ?? 'Dr. Riya Sharma'} 🎓',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800, fontSize: 22)),
                  const SizedBox(height: 4),
                  Text('Your mentees need your guidance',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                  const SizedBox(height: 10),
                  if (appState.latestBlock > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.success.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6, height: 6,
                            decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Text('Algorand TestNet: Block ${appState.latestBlock}',
                              style: const TextStyle(
                                  color: AppTheme.success,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ).animate().fadeIn(),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _NotifBell(count: reviewQueue.length),
            const SizedBox(width: 10),
            AnimatedBuilder(
              animation: _pulseController,
              builder: (_, child) => Transform.scale(
                scale: 1.0 + _pulseController.value * 0.05,
                child: child,
              ),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.accent, Color(0xFFFF8C00)],
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: AppTheme.accent.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Center(
                  child: Text(_getInitials(appState.currentUser?.name ?? 'Riya Sharma'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                ),
              ),
            ),
          ],
        ).animate().fadeIn(duration: 500.ms),

        const SizedBox(height: 24),

        // ── Action Required Banner ──
        if (reviewQueue.isNotEmpty)
          _buildActionBanner(reviewQueue.length)
              .animate(delay: 50.ms)
              .fadeIn()
              .slideY(begin: -0.1),

        const SizedBox(height: 20),

        // ── Stats ──
        const SectionHeader(title: '📊 Overview'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Mentees',
                value: '${myMentees.length}',
                icon: Icons.people_alt_rounded,
                color: AppTheme.accent,
              ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: StatCard(
                label: 'Pending Reviews',
                value: '${reviewQueue.length}',
                icon: Icons.pending_actions_rounded,
                color: reviewQueue.isNotEmpty ? AppTheme.warning : AppTheme.success,
              ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Funds Approved',
                value: '11,334 ALGO',
                icon: Icons.verified_rounded,
                color: AppTheme.success,
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: StatCard(
                label: 'AI Flags',
                value: '3',
                icon: Icons.flag_rounded,
                color: AppTheme.danger,
              ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.2),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // ── Quick Actions ──
        const SectionHeader(title: '⚡ Quick Actions'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _MentorActionButton(
                icon: Icons.rate_review_rounded,
                label: 'Review\nQueue',
                color: AppTheme.primary,
                onTap: () => setState(() => _navIndex = 1),
                badge: reviewQueue.length > 0 ? reviewQueue.length : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MentorActionButton(
                icon: Icons.analytics_rounded,
                label: 'Analytics',
                color: AppTheme.secondary,
                onTap: () => setState(() => _navIndex = 2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MentorActionButton(
                icon: Icons.message_rounded,
                label: 'Messages',
                color: AppTheme.accent,
                onTap: () {},
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MentorActionButton(
                icon: Icons.gpp_bad_rounded,
                label: 'Fraud\nAlerts',
                color: AppTheme.danger,
                onTap: () {},
                badge: 3,
              ),
            ),
          ],
        ).animate(delay: 300.ms).fadeIn(),

        const SizedBox(height: 28),

        // ── My Mentees ──
        const SectionHeader(title: '👤 My Mentees'),
        const SizedBox(height: 12),
        if (myMentees.isEmpty)
          _EmptyState(
              icon: Icons.person_off_rounded,
              message: 'No assigned mentees yet'),
        ...myMentees
            .map((p) => _MenteeCard(project: p))
            .toList()
            .animate(interval: 80.ms)
            .fadeIn()
            .slideX(begin: -0.05),

        const SizedBox(height: 24),

        // ── Review Queue Preview ──
        if (reviewQueue.isNotEmpty) ...[
          const SectionHeader(title: '⏳ Pending Reviews'),
          const SizedBox(height: 12),
          ...reviewQueue.take(2).map((m) {
            final project = appState.projects.firstWhere(
                (p) => p.milestones.any((pm) => pm.id == m.id));
            return _ReviewCard(
              milestone: m,
              project: project,
              onDecision: (id, approved) =>
                  _handleDecision(id, approved, appState, project),
            );
          }),
          if (reviewQueue.length > 2)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: GestureDetector(
                onTap: () => setState(() => _navIndex = 1),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                  ),
                  child: Center(
                    child: Text(
                        'View ${reviewQueue.length - 2} more pending reviews',
                        style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],

        // ── Fraud Alert Card ──
        _buildFraudAlertCard().animate(delay: 350.ms).fadeIn(),
      ],
    );
  }

  Widget _buildActionBanner(int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppTheme.warning.withValues(alpha: 0.15),
            AppTheme.accent.withValues(alpha: 0.1),
          ],
        ),
        border: Border.all(color: AppTheme.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_active_rounded,
                color: AppTheme.warning, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count Reviews Awaiting',
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const Text('Students are waiting for your approval',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _navIndex = 1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.warning.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppTheme.warning.withValues(alpha: 0.4)),
              ),
              child: const Text('Review',
                  style: TextStyle(
                      color: AppTheme.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFraudAlertCard() {
    return GlassCard(
      borderColor: AppTheme.danger.withValues(alpha: 0.4),
      backgroundColor: AppTheme.danger.withValues(alpha: 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.danger.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.gpp_bad_rounded,
                    color: AppTheme.danger, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AI Fraud Detection Alert',
                        style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                    Text('Requires your attention',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.danger.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('3 Flags',
                    style: TextStyle(
                        color: AppTheme.danger,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _AlertRow('Submission too fast (< 2 min after grant creation)',
              AppTheme.danger, Icons.timer_off_rounded),
          const SizedBox(height: 8),
          _AlertRow('Missing proof-of-work documentation', AppTheme.warning,
              Icons.description_outlined),
          const SizedBox(height: 8),
          _AlertRow('GitHub: no commits found in last 30 days', AppTheme.warning,
              Icons.code_off_rounded),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.folder_open_rounded,
                    color: AppTheme.textMuted, size: 14),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Health Records – Prototype Milestone',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ),
                const Text('Review →',
                    style: TextStyle(
                        color: AppTheme.danger,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── REVIEWS TAB ────────────────────────────────────────────────────────────
  Widget _buildReviewsTab(AppState appState) {
    final myId = appState.currentUser?.id ?? 'mt_001';
    final pendingMilestones = appState.projects
        .where((p) => p.mentorId == myId)
        .expand((p) => p.milestones.map((m) => MapEntry(p, m)))
        .where((e) =>
            e.value.status == 'under_review' || e.value.status == 'submitted')
        .toList();

    final completedMilestones = appState.projects
        .where((p) => p.mentorId == myId)
        .expand((p) => p.milestones.map((m) => MapEntry(p, m)))
        .where((e) => e.value.status == 'approved' || e.value.status == 'rejected')
        .toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Review Queue',
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('AI-assisted milestone evaluation',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 16),

                // Tabs
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppTheme.textMuted,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                    padding: const EdgeInsets.all(4),
                    tabs: [
                      Tab(
                          text:
                              'Pending (${pendingMilestones.length})'),
                      Tab(
                          text:
                              'Completed (${completedMilestones.length})'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              physics: const BouncingScrollPhysics(),
              children: [
                // Pending
                pendingMilestones.isEmpty
                    ? const _EmptyState(
                        icon: Icons.assignment_turned_in_rounded,
                        message: 'All caught up! No pending reviews.')
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        physics: const BouncingScrollPhysics(),
                        children: pendingMilestones
                            .map((entry) => _ReviewCard(
                                  milestone: entry.value,
                                  project: entry.key,
                                  onDecision: (id, approved) =>
                                      _handleDecision(
                                          id, approved, appState, entry.key),
                                ))
                            .toList(),
                      ),
                // Completed
                completedMilestones.isEmpty
                    ? const _EmptyState(
                        icon: Icons.history_rounded,
                        message: 'No completed reviews yet.')
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        physics: const BouncingScrollPhysics(),
                        children: completedMilestones
                            .map((entry) => _ReviewCard(
                                  milestone: entry.value,
                                  project: entry.key,
                                  onDecision: (id, approved) =>
                                      _handleDecision(
                                          id, approved, appState, entry.key),
                                  readOnly: true,
                                ))
                            .toList(),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── ANALYTICS TAB ──────────────────────────────────────────────────────────
  Widget _buildAnalyticsTab(AppState appState) {
    final projects = appState.projects;
    final allMilestones = projects.expand((p) => p.milestones).toList();
    final approvedMilestones =
        allMilestones.where((m) => m.status == 'approved').toList();

    int gradeA = allMilestones.where((m) => m.aiEval?.grade == 'A').length;
    int gradeB = allMilestones.where((m) => m.aiEval?.grade == 'B').length;
    int gradeC = allMilestones.where((m) => m.aiEval?.grade == 'C').length;
    int totalEvaluated = gradeA + gradeB + gradeC;
    double fundsApproved =
        projects.fold(0.0, (sum, p) => sum + p.fundedSoFar);
    final approvalRate = allMilestones.isNotEmpty
        ? (approvedMilestones.length / allMilestones.length * 100)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        const Text('Analytics',
            style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Your mentoring performance at a glance',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),

        // Approval rate hero card
        _buildApprovalRateCard(approvalRate, approvedMilestones.length,
            allMilestones.length),
        const SizedBox(height: 14),

        // Funds card
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppTheme.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                        color: AppTheme.success, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Funds Disbursed via Mentoring',
                          style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      Text('Smart contract releases',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 11)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('${fundsApproved.toStringAsFixed(0)} ALGO',
                  style: const TextStyle(
                      color: AppTheme.success,
                      fontSize: 30,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('≈ \$${(fundsApproved * 0.12).toStringAsFixed(0)} USD equivalent',
                  style: const TextStyle(
                      color: AppTheme.textMuted, fontSize: 12)),
            ],
          ),
        ).animate(delay: 100.ms).fadeIn(),
        const SizedBox(height: 14),

        // Grade distribution
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.psychology_rounded,
                        color: AppTheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('AI Grade Distribution',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 18),
              _GradeBar('A – Excellent', gradeA, allMilestones.length,
                  AppTheme.success),
              const SizedBox(height: 10),
              _GradeBar('B – Good', gradeB, allMilestones.length,
                  AppTheme.primary),
              const SizedBox(height: 10),
              _GradeBar(
                  'C – Acceptable', gradeC, allMilestones.length, AppTheme.warning),
              const SizedBox(height: 10),
              _GradeBar('Flagged / Ungraded',
                  allMilestones.length - totalEvaluated,
                  allMilestones.length,
                  AppTheme.danger),
            ],
          ),
        ).animate(delay: 150.ms).fadeIn(),
        const SizedBox(height: 14),

        // Mentee leaderboard
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.leaderboard_rounded,
                        color: AppTheme.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('Mentee Leaderboard',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 14),
              ...appState.projects
                  .where((p) => p.studentName.isNotEmpty)
                  .toList()
                  .asMap()
                  .entries
                  .map((entry) {
                final rank = entry.key + 1;
                final p = entry.value;
                final done =
                    p.milestones.where((m) => m.status == 'approved').length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: rank == 1
                              ? AppTheme.accent.withValues(alpha: 0.2)
                              : AppTheme.card,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text('$rank',
                              style: TextStyle(
                                  color: rank == 1
                                      ? AppTheme.accent
                                      : AppTheme.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(p.studentName,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 13)),
                      ),
                      Text('$done milestones',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                );
              }),
            ],
          ),
        ).animate(delay: 200.ms).fadeIn(),
      ],
    );
  }

  Widget _buildApprovalRateCard(
      double rate, int approved, int total) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            AppTheme.accent.withValues(alpha: 0.15),
            AppTheme.primary.withValues(alpha: 0.1)
          ],
        ),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('APPROVAL RATE',
                    style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2)),
                const SizedBox(height: 10),
                Text('${rate.toStringAsFixed(0)}%',
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 42,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('$approved of $total milestones approved',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accent.withValues(alpha: 0.1),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3), width: 2),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: rate / 100,
                  backgroundColor: AppTheme.cardBorder,
                  valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                  strokeWidth: 5,
                ),
                Text('${rate.toStringAsFixed(0)}%',
                    style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  // ─── PROFILE TAB ────────────────────────────────────────────────────────────
  Widget _buildProfileTab(AppState appState) {
    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, child) => Transform.scale(
                  scale: 1.0 + _pulseController.value * 0.04,
                  child: child,
                ),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.accent, Color(0xFFFF8C00)],
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.accent.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8))
                    ],
                  ),
                  child: Center(
                    child: Text(_getInitials(appState.currentUser?.name ?? 'Riya Sharma'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 28)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(appState.currentUser?.name ?? 'Dr. Riya Sharma',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(appState.currentUser?.email ?? 'riya.sharma@university.edu',
                  style:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 10),
              const StatusBadge(status: 'approved'),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Stats row
        Row(
          children: const [
            Expanded(
              child: _MentorStat(
                  label: 'Reviewed', value: '12', color: AppTheme.accent),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _MentorStat(
                  label: 'Mentees', value: '4', color: AppTheme.primary),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _MentorStat(
                  label: 'Rating', value: '4.9★', color: AppTheme.success),
            ),
          ],
        ),

        const SizedBox(height: 24),

        GlassCard(
          child: const Column(
            children: [
              _InfoRow(Icons.school_rounded, 'Department', 'Computer Science'),
              Divider(color: AppTheme.cardBorder, height: 20),
              _InfoRow(Icons.work_rounded, 'Role', 'Senior Mentor'),
              Divider(color: AppTheme.cardBorder, height: 20),
              _InfoRow(Icons.star_rounded, 'Projects Reviewed', '12'),
              Divider(color: AppTheme.cardBorder, height: 20),
              _InfoRow(Icons.verified_rounded, 'Verification', 'University Verified'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        GlassCard(
          child: Column(
            children: [
              _SettingRow(Icons.notifications_rounded, 'Notifications', AppTheme.accent),
              const Divider(color: AppTheme.cardBorder, height: 16),
              _SettingRow(Icons.security_rounded, 'Security', AppTheme.primary),
              const Divider(color: AppTheme.cardBorder, height: 16),
              _SettingRow(Icons.help_rounded, 'Help & Support', AppTheme.secondary),
              const Divider(color: AppTheme.cardBorder, height: 16),
              GestureDetector(
                onTap: () {
                  appState.logout();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                child: _SettingRow(Icons.logout_rounded, 'Switch Account / Logout', AppTheme.danger),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleDecision(
      String milestoneId, bool approved, AppState state, ProjectModel project) async {
    final messenger = ScaffoldMessenger.of(context);
    if (approved) {
      final index = project.milestones.indexWhere((m) => m.id == milestoneId);
      if (index != -1) await state.approveMilestone(project.id, index);
    }
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
                approved
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: Colors.white),
            const SizedBox(width: 10),
            Text(approved
                ? '✅ Approved! Smart contract releasing funds…'
                : '❌ Rejected & student notified'),
          ],
        ),
        backgroundColor: approved ? AppTheme.success : AppTheme.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// ─────────────────────────── SUBWIDGETS ────────────────────────────────────

class _NotifBell extends StatelessWidget {
  final int count;
  const _NotifBell({required this.count});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.cardBorder)),
          child: const Icon(Icons.notifications_outlined,
              color: AppTheme.textSecondary, size: 22),
        ),
        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                  color: AppTheme.danger, shape: BoxShape.circle),
              child: Center(
                child: Text('$count',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800)),
              ),
            ),
          ),
      ],
    );
  }
}

class _MentorActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final int? badge;
  const _MentorActionButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap,
      this.badge});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 6),
                Text(label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: color,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        height: 1.3)),
              ],
            ),
          ),
          if (badge != null && badge! > 0)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                    color: AppTheme.danger, shape: BoxShape.circle),
                child: Center(
                  child: Text('$badge',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenteeCard extends StatelessWidget {
  final ProjectModel project;
  const _MenteeCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final completed =
        project.milestones.where((m) => m.status == 'approved').length;
    final total = project.milestones.length;
    final progress = total > 0 ? completed / total : 0.0;
    final aiSubmissions =
        project.milestones.where((m) => m.aiEval != null).toList();
    final avgScore = aiSubmissions.isEmpty
        ? 0.0
        : aiSubmissions.fold(0.0, (s, m) => s + m.aiEval!.score) /
            aiSubmissions.length;

    Color scoreColor = avgScore >= 80
        ? AppTheme.success
        : avgScore >= 60
            ? AppTheme.warning
            : AppTheme.danger;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryLight]),
                  ),
                  child: Center(
                    child: Text(
                      project.studentName.isNotEmpty
                          ? project.studentName[0]
                          : '?',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.studentName,
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      Text(project.title,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${avgScore.toStringAsFixed(0)}%',
                        style: TextStyle(
                            color: scoreColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                    Text('Avg AI Score',
                        style: TextStyle(
                            color: AppTheme.textMuted, fontSize: 9)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Milestone Progress',
                    style: TextStyle(
                        color: AppTheme.textMuted, fontSize: 11)),
                Text('$completed / $total',
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.cardBorder,
                valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppTheme.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(project.category,
                      style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                StatusBadge(status: project.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  final MilestoneModel milestone;
  final ProjectModel project;
  final Function(String, bool) onDecision;
  final bool readOnly;
  const _ReviewCard(
      {required this.milestone,
      required this.project,
      required this.onDecision,
      this.readOnly = false});

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.milestone;
    final canReview =
        !widget.readOnly && (m.status == 'under_review' || m.status == 'submitted');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.assignment_rounded,
                        color: AppTheme.primary, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${m.name} – ${widget.project.title}',
                            style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text('${m.amount.toStringAsFixed(0)} ALGO',
                                style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(width: 8),
                            Text('• ${widget.project.studentName}',
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: m.status),
                  const SizedBox(width: 6),
                  Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textMuted),
                ],
              ),
            ),
            if (m.aiEval != null) ...[
              const SizedBox(height: 10),
              AIGradeBadge(grade: m.aiEval!.grade, score: m.aiEval!.score),
            ],
            if (_expanded) ...[
              const SizedBox(height: 14),
              const Divider(color: AppTheme.cardBorder),
              const SizedBox(height: 12),
              if (m.aiEval != null) _AIEvalPanel(eval: m.aiEval!),
              if (m.submissionText != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppTheme.bg,
                      borderRadius: BorderRadius.circular(10)),
                  child: Text(m.submissionText!,
                      style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          height: 1.5),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis),
                ),
              ],
              if (canReview) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onDecision(m.id, false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: AppTheme.danger.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppTheme.danger.withValues(alpha: 0.35)),
                          ),
                          child: const Center(
                              child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close_rounded,
                                  color: AppTheme.danger, size: 16),
                              SizedBox(width: 6),
                              Text('Reject',
                                  style: TextStyle(
                                      color: AppTheme.danger,
                                      fontWeight: FontWeight.w700)),
                            ],
                          )),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onDecision(m.id, true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            gradient: AppTheme.secondaryGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                  color: AppTheme.secondary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3))
                            ],
                          ),
                          child: const Center(
                              child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_rounded,
                                  color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text('Approve & Release',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                            ],
                          )),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _AIEvalPanel extends StatelessWidget {
  final AIEvaluation eval;
  const _AIEvalPanel({required this.eval});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_rounded,
                  color: AppTheme.primary, size: 14),
              const SizedBox(width: 6),
              const Text('AI Evaluation Summary',
                  style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              const Spacer(),
              AIGradeBadge(grade: eval.grade, score: eval.score),
            ],
          ),
          const SizedBox(height: 10),
          Text(eval.summary,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12, height: 1.4)),
          if (eval.flags.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...eval.flags.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppTheme.warning, size: 12),
                    const SizedBox(width: 4),
                    Expanded(
                        child: Text(f,
                            style: const TextStyle(
                                color: AppTheme.warning, fontSize: 11))),
                  ]),
                )),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_rounded,
                    color: AppTheme.primary, size: 13),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(eval.recommendation,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 11))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const _AlertRow(this.text, this.color, this.icon);
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 11, height: 1.4))),
      ]);
}

class _GradeBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  const _GradeBar(this.label, this.count, this.total, this.color);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6)),
            child: Text('$count',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w700, fontSize: 11)),
          ),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? count / total : 0.0,
              backgroundColor: AppTheme.cardBorder,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 7,
            )),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppTheme.accent, size: 18),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style:
                    const TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
        Text(value,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ]);
}

class _MentorStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MentorStat(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SettingRow(this.icon, this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 14))),
        const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 18),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.08),
                  shape: BoxShape.circle),
              child: Icon(icon, color: AppTheme.success, size: 38),
            ),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
