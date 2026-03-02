import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../state/app_state.dart';
import 'create_project_screen.dart';
import 'transaction_history_screen.dart';
import 'login_screen.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/section_header.dart';

class SponsorDashboard extends StatefulWidget {
  const SponsorDashboard({super.key});
  @override
  State<SponsorDashboard> createState() => _SponsorDashboardState();
}

class _SponsorDashboardState extends State<SponsorDashboard>
    with TickerProviderStateMixin {
  int _navIndex = 0;
  late AnimationController _shimmerController;
  late AnimationController _pulseController;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    _navIndex = appState.navIndex;
    _pageController = PageController(initialPage: _navIndex);
    
    _shimmerController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _pulseController.dispose();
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
    final projects = appState.projects
        .where((p) => p.sponsorId == (appState.currentUser?.id ?? 'sp_001'))
        .toList();

    double totalFunding = projects.fold(0.0, (s, p) => s + p.totalFunding);
    double totalReleased = projects.fold(0.0, (s, p) => s + p.fundedSoFar);
    double totalLocked = totalFunding - totalReleased;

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
              _buildDashboard(appState, totalFunding, totalReleased, totalLocked, projects),
              _buildPortfolioTab(projects),
              const TransactionHistoryScreen(sponsorView: true),
              _buildProfileTab(appState),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _navIndex,
        items: sponsorNavItems,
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

  // ─── DASHBOARD HOME ──────────────────────────────────────────────────────────
  Widget _buildDashboard(AppState appState, double totalFunding,
      double totalReleased, double totalLocked, List<ProjectModel> projects) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(appState)),
        SliverToBoxAdapter(
            child: _buildPurseCard(appState.sponsorPurseBalance,
                totalFunding, totalReleased)),
        SliverToBoxAdapter(
            child: _buildImpactRow(
                totalFunding, totalReleased, totalLocked, projects)),
        SliverToBoxAdapter(child: _buildQuickActions(appState)),
        SliverToBoxAdapter(child: _buildLiveActivityFeed(appState)),
        SliverToBoxAdapter(child: _buildFundingBreakdown()),
        SliverToBoxAdapter(
            child: _buildRecentProjects(projects)),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }

  // ─── LIVE ACTIVITY FEED ──────────────────────────────────────────────────────
  Widget _buildLiveActivityFeed(AppState appState) {
    final feed = appState.allStudentTransactions;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: AppTheme.success, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  const Text('Live Activity',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                ],
              ),
              GestureDetector(
                onTap: () => setState(() => _navIndex = 2),
                child: Text('View All (${feed.length})',
                    style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Real-time student milestone fund releases',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          const SizedBox(height: 14),
          if (feed.isEmpty)
            GlassCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppTheme.secondary.withValues(alpha: 0.1),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.hourglass_empty_rounded,
                        color: AppTheme.secondary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Awaiting first release',
                            style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        SizedBox(height: 3),
                        Text(
                            'Transactions appear here instantly when a mentor approves a milestone',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11,
                                height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            ...feed.take(4).map((tx) => _ActivityFeedCard(tx: tx)),
        ],
      ),
    );
  }

  Widget _buildHeader(AppState appState) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$greeting,',
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 13)),
                Text('${appState.currentUser?.name ?? 'TechGrants Foundation'} 👋',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, fontSize: 22)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                          color: AppTheme.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${appState.activeProjectCount} active · '
                      '${appState.allStudentTransactions.length} releases',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          _SponsorNotifBell(count: appState.unreadNotifCount),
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
                  colors: [AppTheme.primary, AppTheme.primaryLight],
                ),
                boxShadow: [
                  BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 5))
                ],
              ),
              child: Center(
                child: Text(_getInitials(appState.currentUser?.name ?? 'TechGrants Foundation'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 500.ms),
    );
  }

  Widget _buildPurseCard(
      double balance, double totalFunding, double totalReleased) {
    final utilizationPct =
        totalFunding > 0 ? (totalReleased / totalFunding) : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            colors: [Color(0xFF1A1630), Color(0xFF221E42), Color(0xFF1A1630)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 12))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('GRANT PURSE BALANCE',
                          style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2)),
                      const SizedBox(height: 8),
                      Text('${balance.toStringAsFixed(0)} ALGO',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5)),
                      const SizedBox(height: 4),
                      Text(
                          '≈ \$${(balance * 0.12).toStringAsFixed(0)} USD',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded,
                      color: AppTheme.primary, size: 30),
                ),
              ],
            ),
            const SizedBox(height: 22),
            // Utilization bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Funding Utilization',
                        style: TextStyle(
                            color: Colors.white60, fontSize: 11)),
                    Text(
                        '${(utilizationPct * 100).toStringAsFixed(0)}% disbursed',
                        style: const TextStyle(
                            color: AppTheme.secondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: utilizationPct,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    valueColor:
                        const AlwaysStoppedAnimation(AppTheme.secondary),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white10),
            const SizedBox(height: 16),
            Row(
              children: [
                _PurseBadge(
                    icon: Icons.auto_awesome_rounded,
                    text: 'Auto-Disbursement',
                    color: AppTheme.success),
                const SizedBox(width: 10),
                _PurseBadge(
                    icon: Icons.security_rounded,
                    text: 'Algorand Secured',
                    color: AppTheme.primary),
                const SizedBox(width: 10),
                _PurseBadge(
                    icon: Icons.verified_rounded,
                    text: 'KYC Verified',
                    color: AppTheme.accent),
              ],
            ),
          ],
        ),
      ).animate(delay: 50.ms).fadeIn().slideY(begin: 0.1),
    );
  }

  Widget _buildImpactRow(double totalFunding, double totalReleased,
      double totalLocked, List<ProjectModel> projects) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: '📈 Funding Impact'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Total Committed',
                  value: '${totalFunding.toStringAsFixed(0)}',
                  icon: Icons.payments_rounded,
                  color: AppTheme.primary,
                  subtitle: '${projects.length} projects',
                ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Released',
                  value: '${totalReleased.toStringAsFixed(0)}',
                  icon: Icons.send_rounded,
                  color: AppTheme.success,
                  subtitle: 'On-chain ✓',
                ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'In Escrow',
                  value: '${totalLocked.toStringAsFixed(0)}',
                  icon: Icons.lock_rounded,
                  color: AppTheme.accent,
                  subtitle: 'Smart Contract',
                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Active Projects',
                  value:
                      '${projects.where((p) => p.status == "active").length}',
                  icon: Icons.rocket_launch_rounded,
                  color: AppTheme.secondary,
                  subtitle: 'In Progress',
                ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(AppState appState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: '⚡ Quick Actions'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SponsorActionButton(
                  icon: Icons.add_circle_rounded,
                  label: 'Fund New\nProject',
                  color: AppTheme.primary,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateProjectScreen())),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SponsorActionButton(
                  icon: Icons.bar_chart_rounded,
                  label: 'View\nPortfolio',
                  color: AppTheme.secondary,
                  onTap: () => setState(() => _navIndex = 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SponsorActionButton(
                  icon: Icons.receipt_long_rounded,
                  label: 'Transactions',
                  color: AppTheme.accent,
                  onTap: () => setState(() => _navIndex = 2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SponsorActionButton(
                  icon: Icons.analytics_rounded,
                  label: 'ROI\nReport',
                  color: AppTheme.success,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ).animate(delay: 300.ms).fadeIn(),
    );
  }

  Widget _buildFundingBreakdown() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fund Distribution',
                        style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('By sector (ALGO)',
                        style: TextStyle(
                            color: AppTheme.textMuted, fontSize: 11)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('2025',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 10000,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppTheme.card,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final labels = ['HealthTech', 'AgriTech', 'CleanEnergy'];
                        return BarTooltipItem(
                          '${labels[group.x]}\n${rod.toY.toStringAsFixed(0)} ALGO',
                          const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          final labels = ['Health', 'Agri', 'Energy'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(labels[val.toInt()],
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 11)),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: AppTheme.cardBorder, strokeWidth: 0.5),
                  ),
                  barGroups: [
                    _barGroup(0, 3000, 2000, AppTheme.primary),
                    _barGroup(1, 5000, 3500, AppTheme.secondary),
                    _barGroup(2, 2000, 1500, AppTheme.accent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Legend(AppTheme.primary.withValues(alpha: 0.3), 'Locked'),
                const SizedBox(width: 20),
                _Legend(AppTheme.primary, 'Released'),
                const SizedBox(width: 20),
                _Legend(AppTheme.secondary, 'In Progress'),
              ],
            ),
          ],
        ),
      ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.15),
    );
  }

  Widget _buildRecentProjects(List<ProjectModel> projects) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        children: [
          SectionHeader(
            title: '📁 Funded Projects',
            action: '+ New Grant',
            onAction: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CreateProjectScreen())),
          ),
          const SizedBox(height: 14),
          ...projects.map((p) => _ProjectCard(project: p)).toList(),
        ],
      ).animate(delay: 400.ms).fadeIn(),
    );
  }

  // ─── PORTFOLIO TAB ──────────────────────────────────────────────────────────
  Widget _buildPortfolioTab(List<ProjectModel> projects) {
    final activeCount = projects.where((p) => p.status == 'active').length;
    final totalFunding = projects.fold(0.0, (s, p) => s + p.totalFunding);
    final totalReleased = projects.fold(0.0, (s, p) => s + p.fundedSoFar);

    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        // Header
        const Text('My Portfolio',
            style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('All your funded research projects',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 22),

        // Portfolio summary
        _buildPortfolioSummary(
            activeCount, projects.length, totalFunding, totalReleased),
        const SizedBox(height: 22),

        // Filter tabs
        _PortfolioFilter(
          counts: {
            'All': projects.length,
            'Active': activeCount,
            'Completed': projects.where((p) => p.status == 'completed').length,
          },
        ),
        const SizedBox(height: 18),

        // Project list
        ...projects.map((p) => _ProjectCard(project: p, detailed: true)).toList(),
      ],
    );
  }

  Widget _buildPortfolioSummary(
      int active, int total, double funding, double released) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppTheme.secondary.withValues(alpha: 0.1),
            AppTheme.primary.withValues(alpha: 0.08)
          ],
        ),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
              child: _PortfolioStat(
                  label: 'Projects', value: '$total', color: AppTheme.primary)),
          _Divider(),
          Expanded(
              child: _PortfolioStat(
                  label: 'Active', value: '$active', color: AppTheme.secondary)),
          _Divider(),
          Expanded(
              child: _PortfolioStat(
                  label: 'ROI Rate',
                  value: '${(released / (funding > 0 ? funding : 1) * 100).toStringAsFixed(0)}%',
                  color: AppTheme.accent)),
        ],
      ),
    );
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
                      colors: [AppTheme.primary, AppTheme.primaryLight],
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8))
                    ],
                  ),
                  child: Center(
                    child: Text(_getInitials(appState.currentUser?.name ?? 'TechGrants Foundation'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 28)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(appState.currentUser?.name ?? 'TechGrants Foundation',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(appState.currentUser?.email ?? 'sponsor@techgrants.org',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 10),
              const StatusBadge(status: 'approved'),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // Stats
        Row(
          children: const [
            Expanded(
              child: _SponsorStat(
                  label: 'Total Grants', value: '3', color: AppTheme.primary),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _SponsorStat(
                  label: 'Impact Score', value: '94', color: AppTheme.secondary),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _SponsorStat(
                  label: 'Students', value: '4', color: AppTheme.accent),
            ),
          ],
        ),

        const SizedBox(height: 24),

        GlassCard(
          child: Column(
            children: [
              _ProfileItem(Icons.account_balance_wallet_rounded, 'Wallet Address',
                  'ALGO7X9K…F1G'),
              const Divider(color: AppTheme.cardBorder, height: 20),
              _ProfileItem(Icons.verified_rounded, 'KYC Status', '✅ Verified'),
              const Divider(color: AppTheme.cardBorder, height: 20),
              _ProfileItem(Icons.email_outlined, 'Notifications', 'Email ON'),
              const Divider(color: AppTheme.cardBorder, height: 20),
              _ProfileItem(
                  Icons.business_rounded, 'Organization Type', 'Foundation'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Impact statement
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                AppTheme.secondary.withValues(alpha: 0.1),
                AppTheme.primary.withValues(alpha: 0.06)
              ],
            ),
            border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppTheme.accent, size: 20),
                  const SizedBox(width: 8),
                  const Text('Impact Statement',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Your funding has enabled 4 students to pursue cutting-edge research across HealthTech, AgriTech, and CleanEnergy sectors — directly contributing to real-world impact through blockchain-verified milestones.',
                style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    height: 1.6),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        GlassCard(
          child: Column(
            children: [
              _SettingsItem(Icons.notifications_rounded, 'Notifications', AppTheme.primary),
              const Divider(color: AppTheme.cardBorder, height: 16),
              _SettingsItem(Icons.privacy_tip_rounded, 'Privacy Policy', AppTheme.accent),
              const Divider(color: AppTheme.cardBorder, height: 16),
              _SettingsItem(Icons.help_rounded, 'Help & Support', AppTheme.secondary),
              const Divider(color: AppTheme.cardBorder, height: 16),
              GestureDetector(
                onTap: () {
                  appState.logout();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                child: _SettingsItem(Icons.logout_rounded, 'Switch Account / Logout', AppTheme.danger),
              ),
            ],
          ),
        ),
      ],
    );
  }

  BarChartGroupData _barGroup(int x, double total, double released, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: total,
          width: 26,
          borderRadius: BorderRadius.circular(8),
          color: color.withValues(alpha: 0.2),
          rodStackItems: [BarChartRodStackItem(0, released, color)],
        ),
      ],
    );
  }
}

// ─────────────────────────── SUBWIDGETS ────────────────────────────────────

class _SponsorActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SponsorActionButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
    );
  }
}

class _PortfolioFilter extends StatefulWidget {
  final Map<String, int> counts;
  const _PortfolioFilter({required this.counts});
  @override
  State<_PortfolioFilter> createState() => _PortfolioFilterState();
}

class _PortfolioFilterState extends State<_PortfolioFilter> {
  String _selected = 'All';
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: widget.counts.entries.map((e) {
          final isSelected = _selected == e.key;
          return GestureDetector(
            onTap: () => setState(() => _selected = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.primaryGradient : null,
                color: isSelected ? null : AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : AppTheme.cardBorder),
              ),
              child: Row(
                children: [
                  Text(e.key,
                      style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500)),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.2)
                          : AppTheme.cardBorder,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${e.value}',
                        style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final bool detailed;
  const _ProjectCard({required this.project, this.detailed = false});

  @override
  Widget build(BuildContext context) {
    final progress = project.totalFunding > 0
        ? project.fundedSoFar / project.totalFunding
        : 0.0;
    final milestonesDone =
        project.milestones.where((m) => m.status == 'approved').length;
    final milestonesTotal = project.milestones.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: AppTheme.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(project.category,
                      style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
                ),
                const Spacer(),
                StatusBadge(status: project.status),
              ],
            ),
            const SizedBox(height: 10),
            Text(project.title,
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),

            // People
            Row(
              children: [
                _Badge(Icons.person_rounded, project.studentName),
                const SizedBox(width: 8),
                _Badge(Icons.school_rounded, project.mentorName),
              ],
            ),
            const SizedBox(height: 14),

            // Funding row
            Row(
              children: [
                Expanded(
                  child: _MiniStat2(
                      'Total Grant',
                      '${project.totalFunding.toStringAsFixed(0)} ALGO',
                      AppTheme.textPrimary),
                ),
                Expanded(
                  child: _MiniStat2('Released',
                      '${project.fundedSoFar.toStringAsFixed(0)} ALGO',
                      AppTheme.success),
                ),
                Expanded(
                  child: _MiniStat2(
                      'Locked',
                      '${(project.totalFunding - project.fundedSoFar).toStringAsFixed(0)} ALGO',
                      AppTheme.accent),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Progress bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${(progress * 100).toStringAsFixed(0)}% disbursed',
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 11)),
                Text('$milestonesDone / $milestonesTotal milestones',
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.cardBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 0.8 ? AppTheme.success : AppTheme.primary),
                minHeight: 7,
              ),
            ),

            if (detailed) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppTheme.primary.withValues(alpha: 0.2)),
                      ),
                      child: const Text('View Details',
                          style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.secondary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppTheme.secondary.withValues(alpha: 0.2)),
                      ),
                      child: const Text('View Work (PDF)',
                          style: TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 10),
              const Text('View Work (PDF/PPT) →',
                  style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Badge(this.icon, this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
          color: AppTheme.cardBorder.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(5)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.textMuted, size: 10),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 9,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _MiniStat2 extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat2(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis),
        ],
      );
}

class _SponsorNotifBell extends StatelessWidget {
  final int count;
  const _SponsorNotifBell({this.count = 0});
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

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileItem(this.icon, this.label, this.value);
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
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ]);
}

class _PurseBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _PurseBadge(
      {required this.icon, required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 11),
            const SizedBox(width: 5),
            Text(text,
                style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend(this.color, this.label);
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 11)),
      ]);
}

class _PortfolioStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _PortfolioStat(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 11)),
        ],
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
      width: 1,
      height: 40,
      color: AppTheme.cardBorder.withValues(alpha: 0.6));
}

class _SponsorStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SponsorStat(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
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

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SettingsItem(this.icon, this.label, this.color);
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
                style:
                    const TextStyle(color: AppTheme.textPrimary, fontSize: 14))),
        const Icon(Icons.chevron_right_rounded,
            color: AppTheme.textMuted, size: 18),
      ]);
}

/// Compact activity feed card shown on the sponsor home — refreshes in
/// real-time via Provider whenever a milestone is approved by the mentor.
class _ActivityFeedCard extends StatelessWidget {
  final TransactionRecord tx;
  const _ActivityFeedCard({required this.tx});

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.success.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.success.withValues(alpha: 0.8),
                    AppTheme.secondary,
                  ],
                ),
              ),
              child: Center(
                child: Text(
                  tx.studentName.isNotEmpty ? tx.studentName[0] : '?',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        tx.studentName.isNotEmpty
                            ? tx.studentName
                            : 'Student',
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Milestone ✓',
                            style: TextStyle(
                                color: AppTheme.success,
                                fontSize: 9,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${tx.milestone} · ${tx.projectTitle}',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppTheme.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(tx.category,
                            style: const TextStyle(
                                color: AppTheme.secondary,
                                fontSize: 9,
                                fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 6),
                      Text(_timeAgo(tx.timestamp),
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),

            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '+${tx.amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: AppTheme.success,
                      fontSize: 16,
                      fontWeight: FontWeight.w800),
                ),
                const Text('ALGO',
                    style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
