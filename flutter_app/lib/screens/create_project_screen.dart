import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/glass_card.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});
  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final List<double> _milestonePercents = [30, 30, 40];
  String _category = 'HealthTech';
  bool _submitting = false;

  final _categories = ['HealthTech', 'EdTech', 'AgriTech', 'IoT', 'CyberSecurity', 'FinTech', 'Environment', 'Other'];
  final _milestoneNames = ['Ideation', 'Prototype', 'Final Deployment'];

  double get _total => double.tryParse(_totalCtrl.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Create Grant Project')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Project Title'),
              _field(_titleCtrl, 'e.g. Decentralized Health Records', Icons.title_rounded),

              const SizedBox(height: 16),
              _label('Description'),
              TextField(
                controller: _descCtrl,
                maxLines: 4,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                decoration: _inputDec('Describe the project goals, expected impact...', Icons.description_rounded),
              ),

              const SizedBox(height: 16),
              _label('Category'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((c) {
                    final sel = c == _category;
                    return GestureDetector(
                      onTap: () => setState(() => _category = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: sel ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.card,
                          border: Border.all(color: sel ? AppTheme.primary : AppTheme.cardBorder),
                        ),
                        child: Text(c, style: TextStyle(color: sel ? AppTheme.primary : AppTheme.textSecondary, fontSize: 12, fontWeight: sel ? FontWeight.w700 : FontWeight.w500)),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),
              _label('Total Funding (ALGO)'),
              _field(_totalCtrl, 'e.g. 5000', Icons.payments_rounded, onChanged: (_) => setState(() {})),

              const SizedBox(height: 20),
              _label('Milestone Fund Allocation'),
              const SizedBox(height: 10),
              ...List.generate(3, (i) {
                final amount = _total * _milestonePercents[i] / 100;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(10)),
                          child: Center(child: Text('M${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_milestoneNames[i], style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
                              Text('${_milestonePercents[i].toInt()}% · ${amount.toStringAsFixed(0)} ALGO',
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 24),

              GlassCard(
                borderColor: AppTheme.secondary.withValues(alpha: 0.3),
                backgroundColor: AppTheme.secondary.withValues(alpha: 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lock_rounded, color: AppTheme.secondary, size: 18),
                        SizedBox(width: 8),
                        Text('Algorand Escrow Smart Contract', style: TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Funds will be deposited into an escrow smart contract. Release is only triggered after AI validation AND mentor approval for each milestone.',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              GestureDetector(
                onTap: _submitting ? null : _createProject,
                child: Container(
                  width: double.infinity, height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: AppTheme.secondaryGradient,
                    boxShadow: [BoxShadow(color: AppTheme.secondary.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
                  ),
                  child: Center(
                    child: _submitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text('Deploy to Escrow', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createProject() async {
    if (_titleCtrl.text.isEmpty || _total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter project details')));
      return;
    }

    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 2500));
    
    if (mounted) {
      final total = _total;
      final milestones = List.generate(3, (i) => MilestoneModel(
        id: 'new_m_${DateTime.now().millisecondsSinceEpoch}_$i',
        name: _milestoneNames[i],
        index: i,
        amount: total * _milestonePercents[i] / 100,
        status: 'pending',
      ));

      final currentUser = context.read<AppState>().currentUser;

      final newProject = ProjectModel(
        id: 'proj_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleCtrl.text,
        description: _descCtrl.text,
        sponsorId: currentUser?.id ?? 'sp_001',
        sponsorName: currentUser?.name ?? 'TechGrants Foundation',
        studentId: '',
        studentName: '',
        mentorId: 'mt_001',
        mentorName: 'Dr. Sarah Smith',
        totalFunding: total,
        fundedSoFar: 0,
        milestones: milestones,
        status: 'open',
        createdAt: DateTime.now(),
        category: _category,
        technologies: [_category, 'Algorand'],
      );

      context.read<AppState>().addProject(newProject);
      setState(() => _submitting = false);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🎉 Grant deployed to Algorand escrow!'),
              Text('Smart contract address: 0xAlg...4f2', style: TextStyle(fontSize: 10)),
            ],
          ),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
  );

  Widget _field(TextEditingController ctrl, String hint, IconData icon, {ValueChanged<String>? onChanged}) {
    return TextField(
      controller: ctrl,
      onChanged: onChanged,
      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
      decoration: _inputDec(hint, icon),
    );
  }

  InputDecoration _inputDec(String hint, IconData icon) => InputDecoration(
    hintText: hint, hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 12),
    prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 20),
    filled: true, fillColor: AppTheme.card,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.cardBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.cardBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.primary, width: 1.5)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
}
