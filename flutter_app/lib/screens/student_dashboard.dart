import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../state/app_state.dart';
import 'milestone_submission_screen.dart';
import 'login_screen.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/status_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/ai_grade_badge.dart';
import '../widgets/tx_chip.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});
  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with SingleTickerProviderStateMixin {
  int _navIndex = 0;
  late AnimationController _pulseController;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _navIndex = appState.navIndex;
    _pageController = PageController(initialPage: _navIndex);
    
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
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
              _buildHome(appState),
              _buildMilestonesTab(appState),
              _buildWalletTab(appState),
              _buildProfileTab(appState),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _navIndex,
        items: studentNavItems,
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

  // ─── HOME TAB ──────────────────────────────────────────────────────────────
  Widget _buildHome(AppState appState) {
    final activeProjects = appState.studentActiveProjects;
    final hasActive = activeProjects.isNotEmpty;
    final approvedMilestones = hasActive
        ? activeProjects.fold<int>(
            0, (s, p) => s + p.milestones.where((m) => m.status == 'approved').length)
        : 0;
    final totalMilestones = hasActive
        ? activeProjects.fold<int>(0, (s, p) => s + p.milestones.length)
        : 0;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Greeting ──
                _buildGreetingHeader(appState),
                const SizedBox(height: 20),

                // ── XP bar ──
                if (hasActive) ...[
                  _buildXpBanner(approvedMilestones, totalMilestones),
                  const SizedBox(height: 20),
                ],

                // ── Active Project (compact) ──
                if (hasActive) ...[
                  const SectionHeader(title: '⚡ My Active Projects'),
                  const SizedBox(height: 12),
                  ...activeProjects.map((p) {
                    final approved =
                        p.milestones.where((m) => m.status == 'approved').length;
                    final progress = approved / p.milestones.length;
                    return _ActiveProjectMini(
                      project: p,
                      progress: progress,
                      onTap: () => setState(() => _navIndex = 1),
                    );
                  }),
                  const SizedBox(height: 28),
                ],

                // ── Domain Browsing ──
                const SectionHeader(title: '🚀 Explore Grant Domains'),
                const SizedBox(height: 6),
                Text(
                    '${appState.openProjects.length} grants across ${DomainInfo.all.length} domains',
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 12)),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),

        // ── Domain cards (horizontal scroll) ──
        SliverToBoxAdapter(child: _buildDomainScroller(appState)),

        // ── Selected domain projects OR all-domain preview ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: appState.selectedDomain != null
                ? _buildDomainProjects(appState, appState.selectedDomain!)
                : _buildAllDomainsPreview(appState),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }

  // ─── GREETING HEADER ──────────────────────────────────────────────────────
  Widget _buildGreetingHeader(AppState appState) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting,
                  style: const TextStyle(
                      color: AppTheme.textMuted, fontSize: 13)),
              Text('${appState.currentUser?.name ?? 'Alex'} 👋',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800, fontSize: 22)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                              color: AppTheme.success,
                              shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 5),
                        Text(
                            '${appState.studentWalletBalance.toStringAsFixed(0)} ALGO',
                            style: const TextStyle(
                                color: AppTheme.success,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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
                  colors: [AppTheme.primary, AppTheme.primaryLight]),
              boxShadow: [
                BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 5))
              ],
            ),
            child: Center(
              child: Text(_getInitials(appState.currentUser?.name ?? 'Alex Chen'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15)),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms);
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '??';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length > 1 ? 2 : 1).toUpperCase();
  }

  // ─── XP BANNER ────────────────────────────────────────────────────────────
  Widget _buildXpBanner(int approved, int total) {
    final xp = approved * 350;
    final xpPercent = total > 0 ? approved / total : 0.0;
    final level = approved >= 6
        ? 'Research Lead'
        : approved >= 3
            ? 'Builder'
            : 'Explorer';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: [
          AppTheme.accent.withValues(alpha: 0.12),
          AppTheme.primary.withValues(alpha: 0.08),
        ]),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.emoji_events_rounded,
                color: AppTheme.accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('$xp XP',
                        style: const TextStyle(
                            color: AppTheme.accent,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(level,
                          style: const TextStyle(
                              color: AppTheme.accent,
                              fontSize: 10,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: xpPercent,
                    backgroundColor: AppTheme.cardBorder,
                    valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn().slideY(begin: -0.1);
  }

  // ─── DOMAIN HORIZONTAL SCROLLER ──────────────────────────────────────────
  Widget _buildDomainScroller(AppState appState) {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: DomainInfo.all.length,
        itemBuilder: (_, i) {
          final domain = DomainInfo.all[i];
          final count =
              appState.openProjects.where((p) => p.category == domain.name).length;
          final isSelected = appState.selectedDomain == domain.name;

          return GestureDetector(
            onTap: () {
              appState.setSelectedDomain(
                  appState.selectedDomain == domain.name ? null : domain.name);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 120,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [
                          domain.color.withValues(alpha: 0.25),
                          domain.color.withValues(alpha: 0.1)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected ? null : AppTheme.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? domain.color.withValues(alpha: 0.5)
                      : AppTheme.cardBorder,
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: domain.color.withValues(alpha: 0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        )
                      ]
                    : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: domain.color.withValues(alpha: isSelected ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(domain.icon,
                        color: domain.color, size: 22),
                  ),
                  const SizedBox(height: 10),
                  Text(domain.name,
                      style: TextStyle(
                          color: isSelected
                              ? domain.color
                              : AppTheme.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 3),
                  Text('$count grants',
                      style: TextStyle(
                          color: isSelected
                              ? domain.color.withValues(alpha: 0.7)
                              : AppTheme.textMuted,
                          fontSize: 9)),
                ],
              ),
            ),
          );
        },
      ),
    ).animate(delay: 200.ms).fadeIn();
  }

  // ─── ALL DOMAINS PREVIEW (default view) ───────────────────────────────────
  Widget _buildAllDomainsPreview(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: DomainInfo.all.map((domain) {
        final projects =
            appState.openProjects.where((p) => p.category == domain.name).toList();
        if (projects.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => appState.setSelectedDomain(domain.name),
              child: Row(
                children: [
                  Text('${domain.emoji} ${domain.name}',
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${projects.length} projects →',
                      style: TextStyle(
                          color: domain.color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(domain.tagline,
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 11)),
            const SizedBox(height: 12),
            // Show first 2 projects as a preview
            ...projects.take(2).map((p) => _ProjectCard(
                  project: p,
                  domainColor: domain.color,
                  onEnroll: () => _handleEnrollment(p, appState),
                )),
            if (projects.length > 2)
              GestureDetector(
                onTap: () => appState.setSelectedDomain(domain.name),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: domain.color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: domain.color.withValues(alpha: 0.2)),
                  ),
                  child: Center(
                    child: Text(
                        'View all ${projects.length} ${domain.name} projects',
                        style: TextStyle(
                            color: domain.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            const SizedBox(height: 18),
          ],
        );
      }).toList(),
    );
  }

  // ─── SINGLE DOMAIN VIEW ──────────────────────────────────────────────────
  Widget _buildDomainProjects(AppState appState, String domainName) {
    final domain = DomainInfo.forCategory(domainName);
    final projects = appState.openProjects
        .where((p) => p.category == domainName)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back & header
        GestureDetector(
          onTap: () => appState.setSelectedDomain(null),
          child: Row(
            children: [
              Icon(Icons.arrow_back_ios_rounded,
                  color: domain.color, size: 16),
              const SizedBox(width: 6),
              Text('Back to all domains',
                  style: TextStyle(
                      color: domain.color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Domain hero card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [
              domain.color.withValues(alpha: 0.15),
              domain.color.withValues(alpha: 0.06),
            ]),
            border: Border.all(color: domain.color.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: domain.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(domain.icon, color: domain.color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${domain.emoji} ${domain.name}',
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(domain.tagline,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text('${projects.length} open grants available',
                        style: TextStyle(
                            color: domain.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn().slideY(begin: -0.1),
        const SizedBox(height: 20),

        // All projects for this domain
        ...projects
            .asMap()
            .entries
            .map((entry) => _ProjectCard(
                  project: entry.value,
                  domainColor: domain.color,
                  onEnroll: () =>
                      _handleEnrollment(entry.value, appState),
                  showFullDescription: true,
                )
                    .animate(delay: Duration(milliseconds: 60 * entry.key))
                    .fadeIn()
                    .slideY(begin: 0.06))
            .toList(),

        if (projects.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(domain.icon,
                      color: domain.color.withValues(alpha: 0.3), size: 48),
                  const SizedBox(height: 14),
                  const Text('No open grants in this domain',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 14)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ─── ENROLLMENT HANDLER ──────────────────────────────────────────────────
  void _handleEnrollment(ProjectModel project, AppState state) {
    state.enrollInProject(project.id, state.currentUser?.id ?? 'st_001', state.currentUser?.name ?? 'Alex Chen');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Enrolled in ${project.title}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('Mentor ${project.mentorName} notified',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.success,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ─── MILESTONES TAB ──────────────────────────────────────────────────────
  Widget _buildMilestonesTab(AppState appState) {
    final activeProjects = appState.studentActiveProjects;
    final allMilestones = activeProjects
        .expand((p) => p.milestones.map((m) => MapEntry(p, m)))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        const Text('My Milestones',
            style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Track your progress across all projects',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 20),

        if (allMilestones.isEmpty)
          _EmptyState(
              icon: Icons.assignment_outlined,
              message:
                  'No milestones yet!\nEnroll in a project to get started'),

        ...allMilestones.asMap().entries.map((e) {
          final project = e.value.key;
          final milestone = e.value.value;
          return _MilestoneDetailCard(
            project: project,
            milestone: milestone,
          );
        }),
      ],
    );
  }

  // ─── WALLET TAB ──────────────────────────────────────────────────────────
  Widget _buildWalletTab(AppState appState) {
    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        const Text('Wallet',
            style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        _WalletCard(balance: appState.studentWalletBalance),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _WalletStat(
                  label: 'Earned', icon: Icons.trending_up_rounded,
                  value: '${appState.studentWalletBalance.toStringAsFixed(0)}',
                  color: AppTheme.success),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _WalletStat(
                  label: 'Projects', icon: Icons.folder_rounded,
                  value: '${appState.studentActiveProjects.length}',
                  color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _WalletStat(
                  label: 'Pending', icon: Icons.hourglass_bottom_rounded,
                  value: '${appState.pendingReviewCount}',
                  color: AppTheme.accent),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: '📝 Transaction History'),
        const SizedBox(height: 12),
        ...appState.studentTransactions.map((tx) => _TxCard(tx: tx)),
        if (appState.studentTransactions.isEmpty)
          const _EmptyState(
              icon: Icons.receipt_long_rounded,
              message: 'No transactions yet'),
      ],
    );
  }

  // ─── PROFILE TAB ─────────────────────────────────────────────────────────
  Widget _buildProfileTab(AppState appState) {
    final activeProjects = appState.studentActiveProjects;
    final approvedMilestones = activeProjects.fold<int>(
        0, (s, p) => s + p.milestones.where((m) => m.status == 'approved').length);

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
                        colors: [AppTheme.primary, AppTheme.primaryLight]),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8))
                    ],
                  ),
                  child: Center(
                    child: Text(_getInitials(appState.currentUser?.name ?? 'Alex Chen'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 28)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(appState.currentUser?.name ?? 'Alex Chen',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(appState.currentUser?.email ?? 'alex.chen@university.edu',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 10),
              const StatusBadge(status: 'approved'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _ProfileStat(
                  label: 'XP Earned',
                  value: '${approvedMilestones * 350}',
                  color: AppTheme.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProfileStat(
                  label: 'Projects',
                  value: '${activeProjects.length}',
                  color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProfileStat(
                  label: 'Wallet',
                  value: '${appState.studentWalletBalance.toStringAsFixed(0)}',
                  color: AppTheme.success),
            ),
          ],
        ),
        const SizedBox(height: 24),
        GlassCard(
          child: Column(
            children: const [
              _ProfileInfoRow(Icons.school_rounded, 'University', 'IIT Mumbai'),
              Divider(color: AppTheme.cardBorder, height: 20),
              _ProfileInfoRow(Icons.code_rounded, 'Specialization', 'Computer Science'),
              Divider(color: AppTheme.cardBorder, height: 20),
              _ProfileInfoRow(Icons.calendar_today_rounded, 'Year', '3rd Year'),
              Divider(color: AppTheme.cardBorder, height: 20),
              _ProfileInfoRow(Icons.verified_rounded, 'Verification', 'University Verified'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GlassCard(
          child: Column(
            children: [
              _SettingsRow(Icons.notifications_rounded, 'Notifications', AppTheme.primary),
              const Divider(color: AppTheme.cardBorder, height: 16),
              _SettingsRow(Icons.security_rounded, 'Security', AppTheme.accent),
              const Divider(color: AppTheme.cardBorder, height: 16),
              _SettingsRow(Icons.help_rounded, 'Help & Support', AppTheme.secondary),
              const Divider(color: AppTheme.cardBorder, height: 16),
              GestureDetector(
                onTap: () {
                  appState.logout();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                child: _SettingsRow(Icons.logout_rounded, 'Switch Account / Logout', AppTheme.danger),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────── SUBWIDGETS ────────────────────────────────────

/// Compact active project card for home screen
class _ActiveProjectMini extends StatelessWidget {
  final ProjectModel project;
  final double progress;
  final VoidCallback onTap;
  const _ActiveProjectMini(
      {required this.project, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final domain = DomainInfo.forCategory(project.category);
    final completed =
        project.milestones.where((m) => m.status == 'approved').length;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          borderColor: domain.color.withValues(alpha: 0.2),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: domain.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(domain.icon, color: domain.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.title,
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text('$completed/${project.milestones.length} milestones',
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 11)),
                        const Spacer(),
                        Text('${(progress * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                                color: domain.color,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppTheme.cardBorder,
                        valueColor: AlwaysStoppedAnimation(domain.color),
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right_rounded,
                  color: AppTheme.textMuted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// Beautiful project card with description, tech stack, funding, and enrollment
class _ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final Color domainColor;
  final VoidCallback onEnroll;
  final bool showFullDescription;
  const _ProjectCard({
    required this.project,
    required this.domainColor,
    required this.onEnroll,
    this.showFullDescription = false,
  });

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final color = widget.domainColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        borderColor: color.withValues(alpha: 0.15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ──
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(p.category,
                      style: TextStyle(
                          color: color,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
                ),
                const Spacer(),
                Text('${p.totalFunding.toStringAsFixed(0)} ALGO',
                    style: const TextStyle(
                        color: AppTheme.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 10),

            // ── Title ──
            Text(p.title,
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),

            // ── Description ──
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(
                p.description,
                style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    height: 1.5),
                maxLines: (_expanded || widget.showFullDescription) ? 10 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!widget.showFullDescription && p.description.length > 100) ...[
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_expanded ? 'Show less' : 'Read more',
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
            const SizedBox(height: 12),

            // ── Tech Stack ──
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: p.technologies
                  .map((t) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.cardBorder),
                        ),
                        child: Text(t,
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),

            // ── Milestone info + Mentor ──
            Row(
              children: [
                Icon(Icons.flag_rounded, color: color, size: 13),
                const SizedBox(width: 4),
                const Text('3 Milestones',
                    style: TextStyle(
                        color: AppTheme.textMuted, fontSize: 10)),
                const SizedBox(width: 14),
                const Icon(Icons.school_rounded,
                    color: AppTheme.textMuted, size: 13),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(p.mentorName,
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 10),
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Enroll Button ──
            GestureDetector(
              onTap: widget.onEnroll,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.7)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.rocket_launch_rounded,
                          color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text('Enroll & Start Building',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final double balance;
  const _WalletCard({required this.balance});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1630), Color(0xFF221E42), Color(0xFF1A1630)],
        ),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.15),
              blurRadius: 24,
              offset: const Offset(0, 10))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('WALLET BALANCE',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2)),
                const SizedBox(height: 8),
                Text('${balance.toStringAsFixed(0)} ALGO',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800)),
                Text('≈ \$${(balance * 0.12).toStringAsFixed(0)} USD',
                    style: const TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.account_balance_wallet_rounded,
                color: AppTheme.primary, size: 28),
          ),
        ],
      ),
    );
  }
}

class _WalletStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _WalletStat(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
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
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 10)),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ProfileStat(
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
              style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 10)),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SettingsRow(this.icon, this.label, this.color);
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 14))),
        const Icon(Icons.chevron_right_rounded,
            color: AppTheme.textMuted, size: 18),
      ]);
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileInfoRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppTheme.primary, size: 18),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13))),
        Text(value,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ]);
}

class _MilestoneDetailCard extends StatelessWidget {
  final ProjectModel project;
  final MilestoneModel milestone;
  const _MilestoneDetailCard(
      {required this.project,
      required this.milestone});

  @override
  Widget build(BuildContext context) {
    final m = milestone;
    final domain = DomainInfo.forCategory(project.category);
    final isActive = m.status == 'active';
    final isApproved = m.status == 'approved';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        borderColor: isApproved
            ? AppTheme.success.withValues(alpha: 0.2)
            : isActive
                ? domain.color.withValues(alpha: 0.2)
                : AppTheme.cardBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isApproved
                        ? AppTheme.success.withValues(alpha: 0.1)
                        : domain.color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('${m.index + 1}',
                        style: TextStyle(
                            color: isApproved
                                ? AppTheme.success
                                : domain.color,
                            fontWeight: FontWeight.w800,
                            fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name,
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      Text(project.title,
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${m.amount.toStringAsFixed(0)} ALGO',
                        style: TextStyle(
                            color: isApproved
                                ? AppTheme.success
                                : AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    StatusBadge(status: m.status),
                  ],
                ),
              ],
            ),
            if (m.aiEval != null) ...[
              const SizedBox(height: 10),
              AIGradeBadge(grade: m.aiEval!.grade, score: m.aiEval!.score),
            ],
            if (m.txId != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('TX: ',
                      style: TextStyle(
                          color: AppTheme.textMuted, fontSize: 10)),
                  TxChip(txId: m.txId!),
                ],
              ),
            ],
            if (isActive) ...[
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MilestoneSubmissionScreen(
                      project: project,
                      milestone: milestone,
                    ),
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [domain.color, domain.color.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.upload_rounded,
                            color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Text('Submit Work',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TxCard extends StatelessWidget {
  final TransactionRecord tx;
  const _TxCard({required this.tx});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.call_received_rounded,
                  color: AppTheme.success, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${tx.milestone} Release',
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                  Text(tx.projectTitle,
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Text('+${tx.amount.toStringAsFixed(0)} ALGO',
                style: const TextStyle(
                    color: AppTheme.success,
                    fontSize: 14,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      ),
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
                  color: AppTheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle),
              child: Icon(icon, color: AppTheme.primary, size: 38),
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
