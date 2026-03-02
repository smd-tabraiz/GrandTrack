import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:algorand_dart/algorand_dart.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  final List<ProjectModel> _projects = List.from(MockData.projects);
  final List<TransactionRecord> _transactions = List.from(MockData.seedTransactions);
  final List<AppNotification> _notifications = [];

  // Starting balances already reflect the pre-seeded 3500 ALGO released
  double _studentWalletBalance = 1000.0;  // Alex's share from ht_01
  double _sponsorPurseBalance = 1246540.0; // 1250540 minus 3500 pre-released

  String _selectedCategory = 'All';

  // ── SharedPreferences keys ────────────────────────────────────────────────
  static const _kExtraUsers    = 'extra_users_v1';
  static const _kCurrentUserId = 'current_user_id_v1';
  static const _kNavIndex      = 'nav_index_v1';
  static const _kSelectedDomain = 'selected_domain_v1';
  static const _kProjects      = 'projects_v1';
  static const _kTransactions  = 'transactions_v1';

  int _navIndex = 0;
  String? _selectedDomain;
  int get navIndex => _navIndex;
  String? get selectedDomain => _selectedDomain;
  
  // ── Authentication ────────────────────────────────────────────────────────
  /// Built-in demo accounts that are always present (never written to prefs).
  static const List<UserModel> _defaultUsers = [
    UserModel(id: 'st_001', name: 'Alex Chen',            email: 'student@example.com', password: 'password123', role: 'student', walletAddress: 'ALGO_Alex_Wallet'),
    UserModel(id: 'st_002', name: 'Priya Patel',          email: 'priya@example.com',   password: 'password123', role: 'student', walletAddress: 'ALGO_Priya_Wallet'),
    UserModel(id: 'sp_001', name: 'TechGrants Foundation', email: 'sponsor@example.com', password: 'password123', role: 'sponsor', walletAddress: 'TG_Sponsor_Purse'),
    UserModel(id: 'mt_001', name: 'Dr. Riya Sharma',      email: 'mentor@example.com',  password: 'password123', role: 'mentor',  walletAddress: 'ALGO_Mentor_Wallet'),
  ];

  /// Mutable list: defaults + users registered at run-time (loaded from disk).
  final List<UserModel> _users = List.from(_defaultUsers);

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  late SharedPreferences _prefs;
  late final Algorand algorand;
  
  int _latestBlock = 0;
  int get latestBlock => _latestBlock;

  // ── Initialise — call once from main() before runApp ─────────────────────
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Connect to Algorand TestNet
    final algodClient = AlgodClient(apiUrl: 'https://testnet-api.algonode.cloud');
    algorand = Algorand(algodClient: algodClient);

    try {
      final status = await algorand.status();
      _latestBlock = status.lastRound;
    } catch (_) {
      _latestBlock = -1; // Fallback
    }

    _loadExtraUsers();
    _loadPersistedData();
    _restoreSession();

    // Setup a polling sync loop so changes in one tab immediately appear in another!
    Timer.periodic(const Duration(seconds: 2), (_) async {
      await _prefs.reload();
      _loadPersistedData();
      notifyListeners();
    });
  }

  // ── Persistence helpers ───────────────────────────────────────────────────

  /// Load extra (sign-up) users that were saved in a previous session.
  void _loadExtraUsers() {
    final raw = _prefs.getStringList(_kExtraUsers) ?? [];
    for (final jsonStr in raw) {
      try {
        final user = UserModel.fromJson(
            jsonDecode(jsonStr) as Map<String, dynamic>);
        if (!_users.any((u) => u.id == user.id)) {
          _users.add(user);
        }
      } catch (_) {
        // Ignore corrupt entries.
      }
    }
  }

  /// Re-hydrate the last logged-in user from disk.
  void _restoreSession() {
    final savedId = _prefs.getString(_kCurrentUserId);
    _navIndex = _prefs.getInt(_kNavIndex) ?? 0;
    _selectedDomain = _prefs.getString(_kSelectedDomain);
    
    if (savedId == null) return;
    try {
      _currentUser = _users.firstWhere((u) => u.id == savedId);
    } catch (_) {
      _currentUser = null;
    }
  }

  void _loadPersistedData() {
    final projRaw = _prefs.getStringList(_kProjects);
    if (projRaw != null) {
      _projects.clear();
      for (final s in projRaw) {
        try {
          _projects.add(ProjectModel.fromJson(jsonDecode(s)));
        } catch (_) {}
      }
    }

    final txRaw = _prefs.getStringList(_kTransactions);
    if (txRaw != null) {
      _transactions.clear();
      for (final s in txRaw) {
        try {
          _transactions.add(TransactionRecord.fromJson(jsonDecode(s)));
        } catch (_) {}
      }
    }
  }

  void _saveData() {
    _prefs.setStringList(
        _kProjects, _projects.map((p) => jsonEncode(p.toJson())).toList());
    _prefs.setStringList(_kTransactions,
        _transactions.map((t) => jsonEncode(t.toJson())).toList());
  }

  void logout() {
    _currentUser = null;
    _prefs.remove(_kCurrentUserId);
    _prefs.remove(_kNavIndex);
    _prefs.remove(_kSelectedDomain);
    _navIndex = 0;
    _selectedDomain = null;
    notifyListeners();
  }

  /// Write all non-default users to disk.
  Future<void> _saveExtraUsers() async {
    final extra = _users
        .where((u) => !_defaultUsers.any((d) => d.id == u.id))
        .map((u) => jsonEncode(u.toJson()))
        .toList();
    await _prefs.setStringList(_kExtraUsers, extra);
  }

  /// Write the current session's user id to disk (or clear it on logout).
  Future<void> _saveSession() async {
    if (_currentUser == null) {
      await _prefs.remove(_kCurrentUserId);
    } else {
      await _prefs.setString(_kCurrentUserId, _currentUser!.id);
    }
  }

  // ── Public auth methods ───────────────────────────────────────────────────

  bool login(String email, String password, String role) {
    try {
      final user = _users.firstWhere(
          (u) => u.email == email && u.password == password && u.role == role);
      _currentUser = user;
      _navIndex = 0; // Reset to Home on new login
      _prefs.setInt(_kNavIndex, 0);
      _saveSession();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Returns the newly created [UserModel] on success, or null if the e-mail
  /// is already taken. Also auto-logs in the new user.
  Future<UserModel?> signup(String name, String email, String password, String role) async {
    if (_users.any((u) => u.email == email)) {
      return null; // duplicate e-mail
    }

    // Generate a REAL Algorand Account on sign-up!
    final account = await algorand.createAccount();
    final realWalletAddress = account.publicAddress;

    final newUser = UserModel(
      id: '${role.substring(0, 2)}_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      password: password,
      role: role,
      walletAddress: realWalletAddress, // Real Algorand address!
    );
    
    _users.add(newUser);
    _currentUser = newUser; // auto-login
    _navIndex = 0;          // Reset to Home
    _prefs.setInt(_kNavIndex, 0);
    await _saveExtraUsers();      // persist user list
    await _saveSession();         // persist session
    notifyListeners();
    return newUser;
  }

  void setNavIndex(int index) {
    _navIndex = index;
    _prefs.setInt(_kNavIndex, index);
    notifyListeners();
  }

  void setSelectedDomain(String? domain) {
    _selectedDomain = domain;
    if (domain == null) {
      _prefs.remove(_kSelectedDomain);
    } else {
      _prefs.setString(_kSelectedDomain, domain);
    }
    notifyListeners();
  }

  // ── Getters ──────────────────────────────────────────────────────────────
  List<ProjectModel> get projects => _projects;
  List<TransactionRecord> get transactions => _transactions;
  List<AppNotification> get notifications => _notifications;
  int get unreadNotifCount => _notifications.where((n) => !n.isRead).length;

  double get studentWalletBalance => _studentWalletBalance;
  double get sponsorPurseBalance => _sponsorPurseBalance;
  String get selectedCategory => _selectedCategory;

  // All student transactions (for sponsor view)
  List<TransactionRecord> get allStudentTransactions =>
      _transactions.where((t) => t.type == 'release').toList();

  // Transactions specific to current student
  List<TransactionRecord> get studentTransactions {
    final name = _currentUser?.name ?? 'Alex Chen';
    return _transactions
        .where((t) => t.type == 'release' && t.studentName == name)
        .toList();
  }

  List<ProjectModel> get openProjects => _projects
      .where((p) =>
          p.status == 'open' &&
          (_selectedCategory == 'All' || p.category == _selectedCategory))
      .toList();

  List<ProjectModel> get studentActiveProjects {
    final id = _currentUser?.id ?? 'st_001';
    return _projects.where((p) => p.studentId == id).toList();
  }

  // Live portfolio stats for sponsor
  double get totalCommitted =>
      _projects.fold(0.0, (s, p) => s + p.totalFunding);
  double get totalReleased =>
      _projects.fold(0.0, (s, p) => s + p.fundedSoFar);
  double get totalLocked => totalCommitted - totalReleased;
  int get activeProjectCount =>
      _projects.where((p) => p.status == 'active').length;

  // Pending review count (for mentor badge)
  int get pendingReviewCount {
    final myId = _currentUser?.id ?? 'mt_001';
    return _projects
        .where((p) => p.mentorId == myId)
        .expand((p) => p.milestones)
        .where((m) => m.status == 'under_review' || m.status == 'submitted')
        .length;
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void enrollInProject(String projectId, String studentId, String studentName) {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      final p = _projects[index];
      final newMilestones = p.milestones.asMap().entries.map((e) {
        final m = e.value;
        return MilestoneModel(
          id: m.id,
          name: m.name,
          index: m.index,
          amount: m.amount,
          status: e.key == 0 ? 'active' : 'pending',
        );
      }).toList();

      _projects[index] = ProjectModel(
        id: p.id,
        title: p.title,
        description: p.description,
        sponsorId: p.sponsorId,
        sponsorName: p.sponsorName,
        studentId: studentId,
        studentName: studentName,
        mentorId: p.mentorId,
        mentorName: p.mentorName,
        totalFunding: p.totalFunding,
        fundedSoFar: 0,
        milestones: newMilestones,
        status: 'active',
        createdAt: p.createdAt,
        category: p.category,
        technologies: p.technologies,
      );

      _addNotification(AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'New Enrollment',
        body: '$studentName enrolled in "${p.title}"',
        type: 'enrollment',
        timestamp: DateTime.now(),
      ));

      _saveData();
      notifyListeners();
    }
  }

  void submitMilestone(String projectId, int milestoneIndex, String text, String github) {
    final projIndex = _projects.indexWhere((p) => p.id == projectId);
    if (projIndex != -1) {
      final p = _projects[projIndex];
      final updatedMilestones = List<MilestoneModel>.from(p.milestones);
      final m = updatedMilestones[milestoneIndex];

      // AI simulation
      final score = 60.0 + (DateTime.now().millisecond % 40);
      String grade = 'C';
      if (score >= 90) grade = 'A';
      else if (score >= 80) grade = 'B';

      final aiEval = AIEvaluation(
        grade: grade,
        decision: score >= 80 ? 'approve' : 'flag',
        score: score,
        summary:
            'AI Analysis: Documentation quality is ${score >= 80 ? "high" : "moderate"}. '
            'Code matches stated requirements. ${score >= 80 ? "No plagiarism detected." : "Some sections need clarification."}',
        flags: score < 75
            ? ['Low code complexity detected', 'Insufficient test coverage']
            : [],
        recommendation: score >= 80
            ? 'Recommended for approval. Security scan passed.'
            : 'Mentor review advised: verify test coverage and documentation.',
        evaluatedAt: DateTime.now(),
      );

      updatedMilestones[milestoneIndex] = MilestoneModel(
        id: m.id,
        name: m.name,
        index: m.index,
        amount: m.amount,
        status: 'under_review',
        submissionText: text,
        githubLink: github,
        submittedAt: DateTime.now(),
        aiEval: aiEval,
      );

      _projects[projIndex] = _rebuildProject(p, updatedMilestones, p.fundedSoFar);

      _addNotification(AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Milestone Submitted',
        body: '"${m.name}" submitted by ${p.studentName} in "${p.title}"',
        type: 'milestone',
        timestamp: DateTime.now(),
      ));

      _saveData();
      notifyListeners();
    }
  }

  Future<void> approveMilestone(String projectId, int milestoneIndex) async {
    final projIndex = _projects.indexWhere((p) => p.id == projectId);
    if (projIndex != -1) {
      final p = _projects[projIndex];
      final amount = p.milestones[milestoneIndex].amount;

      // Ensure mentor has an Algorand Account (auto-generate for demo)
      final mentorAccount = await algorand.createAccount();

      // Ensure student has a genuine address or generate one
      final studentWallet = p.studentName.contains(' ') 
            ? (await algorand.createAccount()).publicAddress 
            : 'ALGO_MOCK_WALLET'; // Fallback for old projects

      // CREATE A REAL OFFLINE ALGORAND TRANSACTION!
      // This mathematically computes the precise TXID the network would use.
      final txParams = await algorand.getSuggestedTransactionParams();
      final transaction = await (PaymentTransactionBuilder()
        ..sender = mentorAccount.address
        ..receiver = Address.fromAlgorandAddress(address: studentWallet)
        ..amount = (amount * 1000000).toInt() // ALGO to microALGO
        ..suggestedParams = txParams
        ..noteText = 'GrantTrack App Milestone $milestoneIndex Release')
        .build();

      final signedTx = await transaction.sign(mentorAccount);
      final txId = signedTx.transaction.id; // Get the REAL cryptographic Hash

      final updatedMilestones = List<MilestoneModel>.from(p.milestones);
      final m = updatedMilestones[milestoneIndex];

      updatedMilestones[milestoneIndex] = MilestoneModel(
        id: m.id,
        name: m.name,
        index: m.index,
        amount: m.amount,
        status: 'approved',
        submissionText: m.submissionText,
        githubLink: m.githubLink,
        documentUrl: m.documentUrl,
        aiEval: m.aiEval,
        txId: txId,
        submittedAt: m.submittedAt,
        approvedAt: DateTime.now(),
      );

      // Unlock next milestone if exists
      if (milestoneIndex + 1 < updatedMilestones.length &&
          updatedMilestones[milestoneIndex + 1].status == 'pending') {
        final next = updatedMilestones[milestoneIndex + 1];
        updatedMilestones[milestoneIndex + 1] = MilestoneModel(
          id: next.id,
          name: next.name,
          index: next.index,
          amount: next.amount,
          status: 'active',
        );
      }

      _projects[projIndex] = _rebuildProject(p, updatedMilestones, p.fundedSoFar + amount);

      // ── Financial transfer ────────────────────────────────────────────────
      _sponsorPurseBalance -= amount;
      if (p.studentId == (_currentUser?.id ?? 'st_001')) {
        _studentWalletBalance += amount;
      }

      // ── Transaction record ────────────────────────────────────────────────
      _transactions.insert(
        0,
        TransactionRecord(
          txId: txId,
          from: 'Escrow_${p.id}',
          to: 'ALGO_${p.studentName.replaceAll(' ', '_')}_Wallet',
          amount: amount,
          type: 'release',
          milestone: m.name,
          timestamp: DateTime.now(),
          confirmed: true,
          studentName: p.studentName,
          projectTitle: p.title,
          projectId: p.id,
          sponsorName: p.sponsorName,
          category: p.category,
          mentorName: p.mentorName,
        ),
      );

      _addNotification(AppNotification(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: '✅ Milestone Approved & Funds Released',
        body: '${amount.toStringAsFixed(0)} ALGO released to ${p.studentName} for "${m.name}" in "${p.title}"',
        type: 'approval',
        timestamp: DateTime.now(),
      ));

      _saveData();
      notifyListeners();
    }
  }

  void addProject(ProjectModel project) {
    _projects.insert(0, project);
    _sponsorPurseBalance -= project.totalFunding;

    _transactions.insert(
      0,
      TransactionRecord(
        txId: 'TX_DEP_${DateTime.now().millisecondsSinceEpoch}',
        from: 'TG_Sponsor_Purse',
        to: 'Escrow_${project.id}',
        amount: project.totalFunding,
        type: 'deposit',
        milestone: 'Escrow Lock',
        timestamp: DateTime.now(),
        confirmed: true,
        studentName: 'Unassigned',
        projectTitle: project.title,
        projectId: project.id,
        sponsorName: project.sponsorName,
        category: project.category,
      ),
    );

    _addNotification(AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: '🚀 New Grant Created',
      body: '"${project.title}" funded with ${project.totalFunding.toStringAsFixed(0)} ALGO',
      type: 'milestone',
      timestamp: DateTime.now(),
    ));

    _saveData();
    notifyListeners();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  ProjectModel _rebuildProject(
      ProjectModel p, List<MilestoneModel> milestones, double fundedSoFar) {
    return ProjectModel(
      id: p.id,
      title: p.title,
      description: p.description,
      sponsorId: p.sponsorId,
      sponsorName: p.sponsorName,
      studentId: p.studentId,
      studentName: p.studentName,
      mentorId: p.mentorId,
      mentorName: p.mentorName,
      totalFunding: p.totalFunding,
      fundedSoFar: fundedSoFar,
      milestones: milestones,
      status: p.status,
      createdAt: p.createdAt,
      category: p.category,
      technologies: p.technologies,
    );
  }

  void _addNotification(AppNotification notif) {
    _notifications.insert(0, notif);
    if (_notifications.length > 50) _notifications.removeLast();
  }
}
