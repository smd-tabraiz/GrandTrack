import 'package:flutter/material.dart';

// ─── App-wide reusable models ────────────────────────────────────────────────

class UserModel {
  final String id;
  final String name;
  final String email;
  final String password;
  final String role; // 'sponsor' | 'student' | 'mentor'
  final String walletAddress;
  final String avatarUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.walletAddress,
    this.avatarUrl = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'walletAddress': walletAddress,
        'avatarUrl': avatarUrl,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        password: json['password'] as String,
        role: json['role'] as String,
        walletAddress: json['walletAddress'] as String,
        avatarUrl: (json['avatarUrl'] as String?) ?? '',
      );
}

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final String sponsorId;
  final String sponsorName;
  final String studentId;
  final String studentName;
  final String mentorId;
  final String mentorName;
  final double totalFunding;    // in ALGO
  final double fundedSoFar;
  final List<MilestoneModel> milestones;
  final String status;          // 'open' | 'active' | 'completed'
  final DateTime createdAt;
  final String category;        // Domain
  final List<String> technologies;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.sponsorId,
    required this.sponsorName,
    required this.studentId,
    required this.studentName,
    required this.mentorId,
    required this.mentorName,
    required this.totalFunding,
    required this.fundedSoFar,
    required this.milestones,
    required this.status,
    required this.createdAt,
    required this.category,
    required this.technologies,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'sponsorId': sponsorId,
        'sponsorName': sponsorName,
        'studentId': studentId,
        'studentName': studentName,
        'mentorId': mentorId,
        'mentorName': mentorName,
        'totalFunding': totalFunding,
        'fundedSoFar': fundedSoFar,
        'milestones': milestones.map((m) => m.toJson()).toList(),
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'category': category,
        'technologies': technologies,
      };

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        sponsorId: json['sponsorId'] as String,
        sponsorName: json['sponsorName'] as String,
        studentId: json['studentId'] as String,
        studentName: json['studentName'] as String,
        mentorId: json['mentorId'] as String,
        mentorName: json['mentorName'] as String,
        totalFunding: (json['totalFunding'] as num).toDouble(),
        fundedSoFar: (json['fundedSoFar'] as num).toDouble(),
        milestones: (json['milestones'] as List)
            .map((m) => MilestoneModel.fromJson(m as Map<String, dynamic>))
            .toList(),
        status: json['status'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        category: json['category'] as String,
        technologies: List<String>.from(json['technologies'] as List),
      );
}

class MilestoneModel {
  final String id;
  final String name; // 'Ideation' | 'Prototype' | 'Final Deployment'
  final int index; // 0, 1, 2
  final double amount; // ALGO allocation
  final String status; // 'pending'|'submitted'|'under_review'|'approved'|'rejected'
  final String? submissionText;
  final String? githubLink;
  final String? documentUrl;
  final AIEvaluation? aiEval;
  final String? txId; // Algorand transaction ID after release
  final DateTime? submittedAt;
  final DateTime? approvedAt;

  const MilestoneModel({
    required this.id,
    required this.name,
    required this.index,
    required this.amount,
    required this.status,
    this.submissionText,
    this.githubLink,
    this.documentUrl,
    this.aiEval,
    this.txId,
    this.submittedAt,
    this.approvedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'index': index,
        'amount': amount,
        'status': status,
        'submissionText': submissionText,
        'githubLink': githubLink,
        'documentUrl': documentUrl,
        'aiEval': aiEval?.toJson(),
        'txId': txId,
        'submittedAt': submittedAt?.toIso8601String(),
        'approvedAt': approvedAt?.toIso8601String(),
      };

  factory MilestoneModel.fromJson(Map<String, dynamic> json) => MilestoneModel(
        id: json['id'] as String,
        name: json['name'] as String,
        index: json['index'] as int,
        amount: (json['amount'] as num).toDouble(),
        status: json['status'] as String,
        submissionText: json['submissionText'] as String?,
        githubLink: json['githubLink'] as String?,
        documentUrl: json['documentUrl'] as String?,
        aiEval: json['aiEval'] != null
            ? AIEvaluation.fromJson(json['aiEval'] as Map<String, dynamic>)
            : null,
        txId: json['txId'] as String?,
        submittedAt: json['submittedAt'] != null
            ? DateTime.parse(json['submittedAt'] as String)
            : null,
        approvedAt: json['approvedAt'] != null
            ? DateTime.parse(json['approvedAt'] as String)
            : null,
      );
}

class AIEvaluation {
  final String grade; // 'A' | 'B' | 'C' | 'F'
  final String decision; // 'approve' | 'reject' | 'flag'
  final double score; // 0-100
  final List<String> flags; // fraud / quality warnings
  final String summary;
  final String recommendation;
  final DateTime evaluatedAt;

  const AIEvaluation({
    required this.grade,
    required this.decision,
    required this.score,
    required this.flags,
    required this.summary,
    required this.recommendation,
    required this.evaluatedAt,
  });

  Map<String, dynamic> toJson() => {
        'grade': grade,
        'decision': decision,
        'score': score,
        'flags': flags,
        'summary': summary,
        'recommendation': recommendation,
        'evaluatedAt': evaluatedAt.toIso8601String(),
      };

  factory AIEvaluation.fromJson(Map<String, dynamic> json) => AIEvaluation(
        grade: json['grade'] as String,
        decision: json['decision'] as String,
        score: (json['score'] as num).toDouble(),
        flags: List<String>.from(json['flags'] as List),
        summary: json['summary'] as String,
        recommendation: json['recommendation'] as String,
        evaluatedAt: DateTime.parse(json['evaluatedAt'] as String),
      );

  Color get gradeColor {
    switch (grade) {
      case 'A':
        return const Color(0xFF4CAF87);
      case 'B':
        return const Color(0xFF6C63FF);
      case 'C':
        return const Color(0xFFFFB547);
      default:
        return const Color(0xFFFF5C7A);
    }
  }
}

/// Enhanced TransactionRecord — now carries full context so both
/// the sponsor and student views can show meaningful details.
class TransactionRecord {
  final String txId;
  final String from;
  final String to;
  final double amount;
  final String type;          // 'deposit' | 'release' | 'escrow_lock'
  final String milestone;
  final DateTime timestamp;
  final bool confirmed;

  // ── Extra context fields ──────────────────────────────────────────────────
  final String studentName;   // Who earned this?
  final String projectTitle;  // Which project?
  final String projectId;
  final String sponsorName;
  final String category;
  final String? mentorName;   // Who approved?

  const TransactionRecord({
    required this.txId,
    required this.from,
    required this.to,
    required this.amount,
    required this.type,
    required this.milestone,
    required this.timestamp,
    required this.confirmed,
    this.studentName = '',
    this.projectTitle = '',
    this.projectId = '',
    this.sponsorName = '',
    this.category = '',
    this.mentorName,
  });

  Map<String, dynamic> toJson() => {
        'txId': txId,
        'from': from,
        'to': to,
        'amount': amount,
        'type': type,
        'milestone': milestone,
        'timestamp': timestamp.toIso8601String(),
        'confirmed': confirmed,
        'studentName': studentName,
        'projectTitle': projectTitle,
        'projectId': projectId,
        'sponsorName': sponsorName,
        'category': category,
        'mentorName': mentorName,
      };

  factory TransactionRecord.fromJson(Map<String, dynamic> json) =>
      TransactionRecord(
        txId: json['txId'] as String,
        from: json['from'] as String,
        to: json['to'] as String,
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        milestone: json['milestone'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        confirmed: json['confirmed'] as bool,
        studentName: json['studentName'] as String,
        projectTitle: json['projectTitle'] as String,
        projectId: json['projectId'] as String,
        sponsorName: json['sponsorName'] as String,
        category: json['category'] as String,
        mentorName: json['mentorName'] as String?,
      );

  /// Friendly label for the transaction type
  String get typeLabel {
    switch (type) {
      case 'release':
        return 'Milestone Release';
      case 'deposit':
        return 'Escrow Deposit';
      case 'escrow_lock':
        return 'Locked in Escrow';
      default:
        return type;
    }
  }

  Color typeColor(BuildContext context) {
    switch (type) {
      case 'release':
        return const Color(0xFF4CAF87);
      case 'deposit':
        return const Color(0xFF6C63FF);
      default:
        return const Color(0xFFFFB547);
    }
  }

  IconData get typeIcon {
    switch (type) {
      case 'release':
        return Icons.call_received_rounded;
      case 'deposit':
        return Icons.add_circle_outline_rounded;
      default:
        return Icons.lock_outline_rounded;
    }
  }
}

/// In-app notification model
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type; // 'milestone' | 'enrollment' | 'alert' | 'approval'
  final DateTime timestamp;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  IconData get icon {
    switch (type) {
      case 'milestone':
        return Icons.assignment_turned_in_rounded;
      case 'enrollment':
        return Icons.person_add_rounded;
      case 'alert':
        return Icons.warning_rounded;
      case 'approval':
        return Icons.check_circle_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color get color {
    switch (type) {
      case 'milestone':
        return const Color(0xFF6C63FF);
      case 'enrollment':
        return const Color(0xFF00D4AA);
      case 'alert':
        return const Color(0xFFFF5C7A);
      case 'approval':
        return const Color(0xFF4CAF87);
      default:
        return const Color(0xFFFFB547);
    }
  }
}

class MockData {
  static List<ProjectModel> get projects => [

    // ─── ACTIVE (pre-seeded with student enrolled & 1 milestone approved) ────

    ProjectModel(
      id: 'ht_01',
      title: 'Decentralized EHR with Patient Privacy',
      description: 'Build a cross-platform Flutter app that stores medical records securely on Algorand/IPFS, allowing patients to grant temporary access to doctors via verifiable credentials.',
      sponsorId: 'sp_001', sponsorName: 'TechGrants Foundation',
      studentId: 'st_001', studentName: 'Alex Chen',
      mentorId: 'mt_001', mentorName: 'Dr. Riya Sharma',
      totalFunding: 5000, fundedSoFar: 1000,
      milestones: [
        MilestoneModel(
          id: 'ht1_1', name: 'Ideation', index: 0, amount: 1000,
          status: 'approved',
          submissionText: 'Designed system architecture for EHR platform with Algorand integration.',
          githubLink: 'github.com/alexchen/ehr-algo',
          aiEval: AIEvaluation(
            grade: 'A', decision: 'approve', score: 92,
            flags: [],
            summary: 'Excellent architecture design. MVC pattern well implemented. On-chain logic is sound.',
            recommendation: 'Approved — proceed to Prototype phase.',
            evaluatedAt: DateTime.now().subtract(const Duration(days: 3)),
          ),
          txId: 'TX_REL_1709123456001',
          submittedAt: DateTime.now().subtract(const Duration(days: 5)),
          approvedAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        MilestoneModel(
          id: 'ht1_2', name: 'Prototype', index: 1, amount: 2000,
          status: 'under_review',
          submissionText: 'Built working prototype with Pera Wallet integration and IPFS record storage.',
          githubLink: 'github.com/alexchen/ehr-algo',
          aiEval: AIEvaluation(
            grade: 'B', decision: 'approve', score: 84,
            flags: ['Minor: test coverage at 62%, target is 80%'],
            summary: 'Solid prototype with working wallet integration. Minor testing gap.',
            recommendation: 'Recommend approval with note to improve test coverage in final phase.',
            evaluatedAt: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          submittedAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
        MilestoneModel(
          id: 'ht1_3', name: 'Final Deployment', index: 2, amount: 2000, status: 'pending'),
      ],
      status: 'active', createdAt: DateTime.now().subtract(const Duration(days: 14)),
      category: 'HealthTech', technologies: ['Flutter', 'Algorand', 'IPFS'],
    ),

    ProjectModel(
      id: 'ag_01',
      title: 'AI-Based Crop Disease Shield',
      description: 'A mobile app to take photos of leaves and receive instant disease diagnosis using computer vision.',
      sponsorId: 'sp_001', sponsorName: 'TechGrants Foundation',
      studentId: 'st_002', studentName: 'Priya Patel',
      mentorId: 'mt_001', mentorName: 'Dr. Riya Sharma',
      totalFunding: 4500, fundedSoFar: 2500,
      milestones: [
        MilestoneModel(
          id: 'ag1_1', name: 'Ideation', index: 0, amount: 1500,
          status: 'approved',
          txId: 'TX_REL_1709123456002',
          submittedAt: DateTime.now().subtract(const Duration(days: 20)),
          approvedAt: DateTime.now().subtract(const Duration(days: 18)),
          aiEval: AIEvaluation(
            grade: 'A', decision: 'approve', score: 95, flags: [],
            summary: 'Exceptional problem framing and dataset research.',
            recommendation: 'Immediately approved.',
            evaluatedAt: DateTime.now().subtract(const Duration(days: 18)),
          ),
        ),
        MilestoneModel(
          id: 'ag1_2', name: 'Prototype', index: 1, amount: 1000,
          status: 'approved',
          txId: 'TX_REL_1709123456003',
          submittedAt: DateTime.now().subtract(const Duration(days: 10)),
          approvedAt: DateTime.now().subtract(const Duration(days: 8)),
          aiEval: AIEvaluation(
            grade: 'B', decision: 'approve', score: 81, flags: [],
            summary: 'Working ML model with 88% accuracy on test dataset.',
            recommendation: 'Approved.',
            evaluatedAt: DateTime.now().subtract(const Duration(days: 8)),
          ),
        ),
        MilestoneModel(
          id: 'ag1_3', name: 'Final Deployment', index: 2, amount: 2000,
          status: 'submitted',
          submissionText: 'Deployed app to Play Store with full disease detection + treatment recommendation.',
          githubLink: 'github.com/priyapatel/cropshield',
          submittedAt: DateTime.now().subtract(const Duration(hours: 2)),
          aiEval: AIEvaluation(
            grade: 'A', decision: 'approve', score: 93, flags: [],
            summary: 'Production-ready app. 94% accuracy on live dataset. Excellent documentation.',
            recommendation: 'Strongly recommended for approval.',
            evaluatedAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ),
      ],
      status: 'active', createdAt: DateTime.now().subtract(const Duration(days: 30)),
      category: 'AgriTech', technologies: ['PyTorch', 'FastUI', 'SQLite'],
    ),

    ProjectModel(
      id: 'ce_01',
      title: 'P2P Micro-Grid Energy Trading',
      description: 'A decentralized marketplace where neighbors can trade excess solar energy using stablecoins on Algorand.',
      sponsorId: 'sp_002', sponsorName: 'TechGrants Foundation',
      studentId: 'st_003', studentName: 'Rahul Verma',
      mentorId: 'mt_001', mentorName: 'Dr. Riya Sharma',
      totalFunding: 11000, fundedSoFar: 0,
      milestones: [
        MilestoneModel(id: 'ce1_1', name: 'Ideation', index: 0, amount: 3000, status: 'active'),
        MilestoneModel(id: 'ce1_2', name: 'Prototype', index: 1, amount: 4000, status: 'pending'),
        MilestoneModel(id: 'ce1_3', name: 'Final Deployment', index: 2, amount: 4000, status: 'pending'),
      ],
      status: 'active', createdAt: DateTime.now().subtract(const Duration(days: 7)),
      category: 'Environment', technologies: ['Smart Meters', 'DApp', 'Go'],
    ),

    // ─── OPEN grants (5+ per domain) ───────────────────────────────────────

    // ── HealthTech (5) ──
    _p('ht_02', 'HealthTech', 'AI-Driven Early Cancer Detection',
      'Develop a mobile solution using locally-hosted ML models to analyze diagnostic imagery, providing early-stage risk assessments that can be validated by medical professionals.',
      7500, ['TensorFlow Lite', 'Python', 'React Native'], 'mt_001', 'Dr. Riya Sharma'),
    _p('ht_03', 'HealthTech', 'Real-time Vital Monitoring for Elderly',
      'A wearable-free IoT system using ambient sensors and AI to detect falls or abnormal heart rates, notifying emergency services immediately via a mobile dashboard.',
      4200, ['ESP32', 'AWS IoT', 'Flutter'], 'mt_003', 'Elena Petrova'),
    _p('ht_04', 'HealthTech', 'Mental Health Companion App',
      'An AI-driven chatbot using Cognitive Behavioral Therapy (CBT) techniques to provide 24/7 mental health support while ensuring total anonymity through zero-knowledge proofs.',
      3800, ['OpenAI API', 'ZKP', 'React'], 'mt_003', 'Elena Petrova'),
    _p('ht_05', 'HealthTech', 'Blockchain-Based Drug Supply Chain',
      'Track pharmaceuticals from manufacturer to patient on an immutable ledger, preventing counterfeit drugs with QR-based verification and real-time alerts.',
      6000, ['Algorand', 'QR Scan', 'Node.js'], 'mt_001', 'Dr. Riya Sharma'),
    _p('ht_06', 'HealthTech', 'Telemedicine Platform for Rural Areas',
      'A low-bandwidth video consultation app that works over 2G/3G networks, connecting rural patients with specialists and storing prescriptions on-chain for tamper-proof records.',
      5500, ['WebRTC', 'Flutter', 'IPFS'], 'mt_002', 'Prof. James Wilson'),

    // ── EdTech (5) ──
    _p('ed_01', 'EdTech', 'AI-Powered Personalized Tutor',
      'An adaptive learning platform that uses NLP to assess student knowledge gaps and generates customized lesson plans, quizzes, and flashcards in real-time.',
      5000, ['OpenAI API', 'Flutter', 'Firebase'], 'mt_001', 'Dr. Riya Sharma'),
    _p('ed_02', 'EdTech', 'Blockchain Credential Verification',
      'Issue tamper-proof digital diplomas and certificates as NFTs on Algorand, allowing employers to verify student credentials instantly without contacting the university.',
      6500, ['Algorand', 'W3C DID', 'React'], 'mt_001', 'Dr. Riya Sharma'),
    _p('ed_03', 'EdTech', 'Gamified Coding Bootcamp',
      'A competitive coding platform where students earn crypto tokens for solving challenges, with an integrated leaderboard, mentorship matching, and code review system.',
      4500, ['Node.js', 'Docker', 'React'], 'mt_003', 'Elena Petrova'),
    _p('ed_04', 'EdTech', 'AR-Based Science Lab Simulator',
      'An augmented reality app that lets students perform virtual chemistry and physics experiments on their phone, reducing the need for expensive lab equipment in schools.',
      7000, ['ARCore', 'Unity', 'C#'], 'mt_002', 'Prof. James Wilson'),
    _p('ed_05', 'EdTech', 'Peer-to-Peer Skill Exchange',
      'A marketplace where students can teach each other skills (e.g., coding for design) using a token-based credit system, with smart contract escrow for session payments.',
      3500, ['Algorand', 'Flutter', 'WebSocket'], 'mt_003', 'Elena Petrova'),

    // ── AgriTech (5) ──
    _p('ag_02', 'AgriTech', 'Blockchain-Driven Seed Insurance',
      'A smart-contract based insurance platform that automatically triggers payouts when weather oracle data confirms drought or flood conditions, removing intermediaries.',
      6000, ['Algorand', 'TEAL', 'Oracle'], 'mt_002', 'Prof. James Wilson'),
    _p('ag_03', 'AgriTech', 'Autonomous Soil Nutrient Analyst',
      'A low-cost robotic rover that travels through fields to sample soil and provides a nitrogen-phosphorus-potassium (N-P-K) nutrient map via a mobile dashboard.',
      8000, ['Arduino', 'C++', 'Firebase'], 'mt_002', 'Prof. James Wilson'),
    _p('ag_04', 'AgriTech', 'Smart Solar Irrigation System',
      'An automated irrigation controller that optimizes water usage based on real-time soil moisture and local weather forecasts, powered entirely by solar energy panels.',
      5500, ['LoRa', 'Solar Power', 'Mobile App'], 'mt_002', 'Prof. James Wilson'),
    _p('ag_05', 'AgriTech', 'Farm-to-Table Supply Chain Tracker',
      'Track produce from farm to supermarket shelf using IoT sensors and blockchain, giving consumers full traceability and farmers direct market pricing data.',
      7000, ['IoT', 'Algorand', 'React'], 'mt_001', 'Dr. Riya Sharma'),
    _p('ag_06', 'AgriTech', 'AI Livestock Health Monitor',
      'Computer vision system using affordable cameras to detect early signs of illness in cattle and poultry, alerting farmers and logging health records on-chain.',
      6500, ['YOLO v8', 'Python', 'Edge AI'], 'mt_003', 'Elena Petrova'),

    // ── IoT (5) ──
    _p('io_01', 'IoT', 'Smart Home Network Firewall',
      'A Raspberry Pi-based firewall that auto-discovers IoT devices on your network and isolates them into a separate secure VLAN, managed via a mobile app.',
      4500, ['Linux', 'Networking', 'Flutter'], 'mt_001', 'Dr. Riya Sharma'),
    _p('io_02', 'IoT', 'Industrial Predictive Maintenance',
      'Vibration and temperature sensors on factory equipment predict failures 48 hours in advance using ML, reducing downtime by 60% and maintenance costs by 40%.',
      9000, ['TinyML', 'ESP32', 'AWS'], 'mt_002', 'Prof. James Wilson'),
    _p('io_03', 'IoT', 'Smart Parking System',
      'Ultrasonic sensors detect vacant parking spots in real-time and guide drivers via a mobile app, reducing urban congestion and fuel waste by 25%.',
      3800, ['Arduino', 'MQTT', 'React Native'], 'mt_003', 'Elena Petrova'),
    _p('io_04', 'IoT', 'Connected Beehive Monitor',
      'Monitor bee colony health through weight, temperature, and acoustic sensors, alerting beekeepers to swarming, disease, or queen loss events.',
      4000, ['LoRaWAN', 'Python', 'Grafana'], 'mt_002', 'Prof. James Wilson'),
    _p('io_05', 'IoT', 'Real-time Water Quality Guardian',
      'A network of low-cost buoy sensors measuring pH, turbidity, and chemical levels in rivers, logging data permanently on Algorand for environmental accountability.',
      7000, ['LoRaWAN', 'IoT', 'Algorand'], 'mt_002', 'Prof. James Wilson'),

    // ── CyberSecurity (5) ──
    _p('cs_01', 'CyberSecurity', 'Zero-Trust File Encryption Hub',
      'A web dashboard that encrypts files locally using AES-256 before uploading to IPFS, with private keys stored only on the user\'s device — zero server trust.',
      6500, ['WebCrypto', 'IPFS', 'Vue.js'], 'mt_001', 'Dr. Riya Sharma'),
    _p('cs_02', 'CyberSecurity', 'AI Phishing Detector Plugin',
      'A browser extension that uses NLP and LSTM networks to analyze email headers and body content in real-time to detect sophisticated social engineering attacks.',
      4000, ['Python', 'JavaScript', 'ML'], 'mt_001', 'Dr. Riya Sharma'),
    _p('cs_03', 'CyberSecurity', 'Decentralized Identity (DID)',
      'Implement a Self-Sovereign Identity system where student IDs and diplomas are stored as verifiable credentials on Algorand, eliminating forgery.',
      5500, ['Algorand', 'W3C DID', 'Kotlin'], 'mt_001', 'Dr. Riya Sharma'),
    _p('cs_04', 'CyberSecurity', 'Honeypot Network Simulator',
      'Deploy realistic fake services that lure attackers, capturing their techniques in a sandboxed environment and auto-generating threat intelligence reports.',
      5000, ['Docker', 'Python', 'ELK Stack'], 'mt_003', 'Elena Petrova'),
    _p('cs_05', 'CyberSecurity', 'Secure Voting Platform',
      'A blockchain-based e-voting system with biometric authentication and end-to-end encryption, making election results transparent and tamper-proof.',
      8000, ['Algorand', 'Biometrics', 'React'], 'mt_002', 'Prof. James Wilson'),

    // ── FinTech (5) ──
    _p('ft_01', 'FinTech', 'Micro-Lending P2P Platform',
      'A decentralized peer-to-peer lending platform on Algorand using social credit scoring and reputation-based smart contracts for collateral-free micro-loans.',
      10000, ['Algorand', 'Node.js', 'React'], 'mt_003', 'Elena Petrova'),
    _p('ft_02', 'FinTech', 'Algorithmic Stablecoin Protocol',
      'A non-custodial stablecoin protocol on Algorand that maintains USD parity through algorithmic supply-demand balancing, enabling stable crypto payments.',
      12000, ['PyTeal', 'Web3.js', 'Finance'], 'mt_003', 'Elena Petrova'),
    _p('ft_03', 'FinTech', 'DeFi Portfolio Manager for Gen-Z',
      'A simplified "Robinhood-style" mobile dashboard for managing cross-chain yield farming, staking, and liquidity pools with AI-driven risk advice.',
      5000, ['Flutter', 'REST APIs', 'Chart.js'], 'mt_003', 'Elena Petrova'),
    _p('ft_04', 'FinTech', 'Tokenized Real Estate Investing',
      'Fractional real estate ownership through Algorand Standard Assets (ASAs), allowing anyone to buy shares in commercial buildings and automatically earn rental income.',
      15000, ['Smart Contracts', 'LegalTech', 'DApp'], 'mt_003', 'Elena Petrova'),
    _p('ft_05', 'FinTech', 'Cross-Border Remittance Gateway',
      'Near-instant international money transfers using Algorand stablecoins, bypassing SWIFT fees and reducing costs from 7% to under 0.5% for migrant workers.',
      8500, ['Algorand', 'KYC API', 'Flutter'], 'mt_001', 'Dr. Riya Sharma'),

    // ── Environment (5) ──
    _p('ce_02', 'Environment', 'Tokenized Carbon Offset Tracking',
      'A transparent ledger on Algorand tracking carbon credits from planting site (IoT-verified) to purchasing corporations, preventing greenwashing.',
      9500, ['Algorand', 'Remote Sensing', 'D3.js'], 'mt_002', 'Prof. James Wilson'),
    _p('ce_03', 'Environment', 'Smart Waste Sorting Robot',
      'An AI-vision-powered robotic arm on a conveyor belt that automatically sorts plastic, glass, paper, and metal with 95% accuracy, reducing landfill waste.',
      13000, ['Python', 'Robotics', 'CV'], 'mt_002', 'Prof. James Wilson'),
    _p('ce_04', 'Environment', 'Ocean Plastic Cleanup Tracker',
      'GPS-tagged collection vessels report plastic cleanup volumes to an Algorand ledger, giving donors verified proof-of-impact for every dollar contributed.',
      6000, ['GPS', 'Algorand', 'React'], 'mt_001', 'Dr. Riya Sharma'),
    _p('ce_05', 'Environment', 'Urban Air Quality Monitor Network',
      'Deploy 50+ low-cost PM2.5 and NO₂ sensors across a city, creating a real-time pollution heatmap accessible via a public dashboard and mobile alerts.',
      7500, ['Particulate Sensors', 'MQTT', 'Grafana'], 'mt_002', 'Prof. James Wilson'),
    _p('ce_06', 'Environment', 'Reforestation Drone Planner',
      'Autonomous drones that scan deforested areas, calculate optimal planting patterns, and drop seed pods — with each tree geo-tagged and tracked on blockchain.',
      11000, ['Drones', 'Computer Vision', 'Algorand'], 'mt_003', 'Elena Petrova'),
  ];

  /// Short helper to build open project entries
  static ProjectModel _p(String id, String category, String title, String desc,
      double funding, List<String> tech, String mentorId, String mentorName) {
    return ProjectModel(
      id: id,
      title: title,
      description: desc,
      sponsorId: 'sp_001',
      sponsorName: 'TechGrants Foundation',
      studentId: '',
      studentName: '',
      mentorId: mentorId,
      mentorName: mentorName,
      totalFunding: funding,
      fundedSoFar: 0,
      milestones: _genMilestones(id, [funding * 0.3, funding * 0.4, funding * 0.3]),
      status: 'open',
      createdAt: DateTime.now(),
      category: category,
      technologies: tech,
    );
  }

  static List<MilestoneModel> _genMilestones(
      String prefix, List<double> amounts) {
    final names = ['Ideation', 'Prototype', 'Final Deployment'];
    return List.generate(3, (i) => MilestoneModel(
      id: '${prefix}_${i + 1}',
      name: names[i],
      index: i,
      amount: amounts[i],
      status: 'pending',
    ));
  }

  /// Pre-seeded transactions matching the active projects above
  static List<TransactionRecord> get seedTransactions => [
    TransactionRecord(
      txId: 'TX_REL_1709123456001',
      from: 'Escrow_ht_01',
      to: 'ALGO_Alex_Wallet',
      amount: 1000,
      type: 'release',
      milestone: 'Ideation',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      confirmed: true,
      studentName: 'Alex Chen',
      projectTitle: 'Decentralized EHR with Patient Privacy',
      projectId: 'ht_01',
      sponsorName: 'TechGrants Foundation',
      category: 'HealthTech',
      mentorName: 'Dr. Riya Sharma',
    ),
    TransactionRecord(
      txId: 'TX_REL_1709123456002',
      from: 'Escrow_ag_01',
      to: 'ALGO_Priya_Wallet',
      amount: 1500,
      type: 'release',
      milestone: 'Ideation',
      timestamp: DateTime.now().subtract(const Duration(days: 18)),
      confirmed: true,
      studentName: 'Priya Patel',
      projectTitle: 'AI-Based Crop Disease Shield',
      projectId: 'ag_01',
      sponsorName: 'TechGrants Foundation',
      category: 'AgriTech',
      mentorName: 'Dr. Riya Sharma',
    ),
    TransactionRecord(
      txId: 'TX_REL_1709123456003',
      from: 'Escrow_ag_01',
      to: 'ALGO_Priya_Wallet',
      amount: 1000,
      type: 'release',
      milestone: 'Prototype',
      timestamp: DateTime.now().subtract(const Duration(days: 8)),
      confirmed: true,
      studentName: 'Priya Patel',
      projectTitle: 'AI-Based Crop Disease Shield',
      projectId: 'ag_01',
      sponsorName: 'TechGrants Foundation',
      category: 'AgriTech',
      mentorName: 'Dr. Riya Sharma',
    ),
  ];
}

/// Domain metadata for the student browsing UI
class DomainInfo {
  final String name;
  final IconData icon;
  final Color color;
  final String emoji;
  final String tagline;

  const DomainInfo({
    required this.name,
    required this.icon,
    required this.color,
    required this.emoji,
    required this.tagline,
  });

  static const List<DomainInfo> all = [
    DomainInfo(name: 'HealthTech', icon: Icons.health_and_safety_rounded,
        color: Color(0xFF4CAF87), emoji: '🏥', tagline: 'Saving lives with technology'),
    DomainInfo(name: 'EdTech', icon: Icons.school_rounded,
        color: Color(0xFF6C63FF), emoji: '🎓', tagline: 'Reimagining how we learn'),
    DomainInfo(name: 'AgriTech', icon: Icons.agriculture_rounded,
        color: Color(0xFF8BC34A), emoji: '🌾', tagline: 'Feeding the future'),
    DomainInfo(name: 'IoT', icon: Icons.devices_other_rounded,
        color: Color(0xFFFF8C00), emoji: '📡', tagline: 'Connecting the physical world'),
    DomainInfo(name: 'CyberSecurity', icon: Icons.security_rounded,
        color: Color(0xFFFF5C7A), emoji: '🛡️', tagline: 'Defending the digital frontier'),
    DomainInfo(name: 'FinTech', icon: Icons.account_balance_rounded,
        color: Color(0xFF00D4AA), emoji: '💰', tagline: 'Finance for everyone'),
    DomainInfo(name: 'Environment', icon: Icons.eco_rounded,
        color: Color(0xFF26A69A), emoji: '🌍', tagline: 'Building a greener planet'),
    DomainInfo(name: 'Other', icon: Icons.category_rounded,
        color: Color(0xFF9E9E9E), emoji: '📦', tagline: 'Miscellaneous innovation'),
  ];

  static DomainInfo forCategory(String category) {
    return all.firstWhere(
      (d) => d.name == category,
      orElse: () => all.first,
    );
  }
}
