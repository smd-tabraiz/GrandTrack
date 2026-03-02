import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../widgets/status_badge.dart';
import '../state/app_state.dart';

class MilestoneSubmissionScreen extends StatefulWidget {
  final MilestoneModel milestone;
  final ProjectModel project;
  const MilestoneSubmissionScreen({super.key, required this.milestone, required this.project});
  @override
  State<MilestoneSubmissionScreen> createState() => _MilestoneSubmissionScreenState();
}

class _MilestoneSubmissionScreenState extends State<MilestoneSubmissionScreen> {
  final _textCtrl   = TextEditingController();
  final _githubCtrl = TextEditingController();
  bool _submitting  = false;
  bool _submitted   = false;

  @override
  void initState() {
    super.initState();
    if (widget.milestone.submissionText != null) {
      _textCtrl.text = widget.milestone.submissionText!;
    }
    if (widget.milestone.githubLink != null) {
      _githubCtrl.text = widget.milestone.githubLink!;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _githubCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_textCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a progress description.'),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      context.read<AppState>().submitMilestone(
        widget.project.id,
        widget.milestone.index,
        _textCtrl.text.trim(),
        _githubCtrl.text.trim(),
      );
      setState(() { _submitting = false; _submitted = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.milestone;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('${m.name} Submission'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context)),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: _submitted ? _buildSuccessView() : _buildForm(m),
      ),
    );
  }

  Widget _buildForm(MilestoneModel m) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Milestone header card
          GlassCard(
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(14)),
                  child: Center(
                    child: Text('M${m.index + 1}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name,
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text('${m.amount.toStringAsFixed(0)} ALGO on approval',
                          style: const TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                StatusBadge(status: m.status),
              ],
            ),
          ).animate().fadeIn(),

          const SizedBox(height: 24),

          // Progress description
          const Text('Progress Description',
              style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _textCtrl,
            maxLines: 6,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText:
                  'Describe what you built, challenges faced, and outcomes achieved...',
              hintStyle:
                  const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              filled: true,
              fillColor: AppTheme.card,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.cardBorder)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.cardBorder)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppTheme.primary, width: 1.5)),
              contentPadding: const EdgeInsets.all(16),
            ),
          ).animate(delay: 100.ms).fadeIn(),

          const SizedBox(height: 20),

          // GitHub / Demo link
          const Text('GitHub / Demo Link',
              style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _githubCtrl,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'https://github.com/yourrepo',
              hintStyle:
                  const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              prefixIcon: const Icon(Icons.link_rounded,
                  color: AppTheme.secondary, size: 20),
              filled: true,
              fillColor: AppTheme.card,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.cardBorder)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.cardBorder)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppTheme.secondary, width: 1.5)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ).animate(delay: 150.ms).fadeIn(),

          const SizedBox(height: 24),

          // AI notice
          GlassCard(
            borderColor: AppTheme.primary.withValues(alpha: 0.3),
            backgroundColor: AppTheme.primary.withValues(alpha: 0.05),
            child: Row(
              children: [
                const Icon(Icons.psychology_rounded,
                    color: AppTheme.primary, size: 22),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AI Agent will review this submission',
                          style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 3),
                      Text(
                          'Graded A/B/C • Fraud detection • Auto-notify mentor',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate(delay: 200.ms).fadeIn(),

          const SizedBox(height: 24),

          // Submit button
          GestureDetector(
            onTap: _submitting ? null : _submit,
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppTheme.primaryGradient,
                boxShadow: [
                  BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8))
                ],
              ),
              child: Center(
                child: _submitting
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white)),
                          SizedBox(width: 12),
                          Text('Submitting to AI Agent...',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ],
                      )
                    : const Text('Submit Milestone',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
              ),
            ),
          ).animate(delay: 250.ms).fadeIn(),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.success.withValues(alpha: 0.15),
                  border: Border.all(color: AppTheme.success, width: 2)),
              child: const Icon(Icons.check_rounded,
                  color: AppTheme.success, size: 52),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            const Text('Submission Received!',
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700))
                .animate(delay: 300.ms)
                .fadeIn()
                .slideY(begin: 0.2),
            const SizedBox(height: 10),
            const Text(
                    'The AI agent is now evaluating your submission.\nYour mentor will be notified for final approval.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 14))
                .animate(delay: 400.ms)
                .fadeIn(),
            const SizedBox(height: 28),
            GlassCard(
              child: Column(children: [
                _SuccessStep('1', 'Submitted to AI Agent', true),
                _SuccessStep('2', 'AI Grading & Fraud Check', false),
                _SuccessStep('3', 'Mentor Notification Sent', false),
                _SuccessStep('4', 'Awaiting Mentor Approval', false),
                _SuccessStep('5', 'Smart Contract Fund Release', false),
              ]),
            ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14)),
                child: const Text('Back to Dashboard',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ).animate(delay: 600.ms).fadeIn(),
          ],
        ),
      ),
    );
  }
}

class _SuccessStep extends StatelessWidget {
  final String number;
  final String label;
  final bool done;
  const _SuccessStep(this.number, this.label, this.done);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? AppTheme.success.withValues(alpha: 0.2)
                  : AppTheme.card,
              border: Border.all(
                  color: done ? AppTheme.success : AppTheme.cardBorder),
            ),
            child: done
                ? const Icon(Icons.check_rounded,
                    color: AppTheme.success, size: 14)
                : Center(
                    child: Text(number,
                        style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700))),
          ),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  color: done ? AppTheme.success : AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight:
                      done ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }
}
