import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/san3a_background.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/ai_repository.dart';

/// Route: AppRoutes.setBudget ('/booking/budget') — matches Frame-33.png.
class SetBudgetScreen extends StatefulWidget {
  const SetBudgetScreen({
    super.key,
    this.serviceName = 'Electrical Repair',
    this.initialBudget = 250,
    this.seId,
    this.serviceType,
  });

  final String serviceName;
  final int initialBudget;
  final int? seId;
  final String? serviceType;

  @override
  State<SetBudgetScreen> createState() => _SetBudgetScreenState();
}

class _SetBudgetScreenState extends State<SetBudgetScreen> {
  late int _budget = widget.initialBudget;
  AiQuote? _aiQuote;

  @override
  void initState() {
    super.initState();
    _loadAiQuote();
  }

  Future<void> _loadAiQuote() async {
    try {
      final AiQuote q = await ApiAiRepository.instance.getQuote(
        serviceType: widget.serviceType,
        seId: widget.seId,
        serviceName: widget.serviceName,
      );
      if (!mounted) return;
      setState(() {
        _aiQuote = q;
      });
    } catch (_) {
      // Keep default range cleanly if offline
    }
  }

  void _adjust(int delta) {
    setState(() {
      _budget = (_budget + delta).clamp(50, 5000);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: San3aBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const San3aBackButton(),
                    Expanded(
                      child: Text(
                        AppL10n.pick('Set Service Budget', 'تحديد ميزانية الخدمة'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 22),
                // Service info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Color(0xFF06251B),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: Color(0xFFFACC15),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              AppL10n.tr(widget.serviceName),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppL10n.pick(
                                'Default estimated price based on scope',
                                'السعر التقديري الافتراضي حسب نطاق العمل',
                              ),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppL10n.pick('Your Offered Budget', 'الميزانية المقترحة'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 26),
                  decoration: BoxDecoration(
                    color: const Color(0xFF06271C),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primary,
                      width: 1.8,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        '$_budget',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppL10n.pick('EGP', 'ج.م'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    _StepChip(label: '- 50', onTap: () => _adjust(-50)),
                    const SizedBox(width: 10),
                    _StepChip(label: '- 10', onTap: () => _adjust(-10)),
                    const SizedBox(width: 10),
                    _StepChip(
                      label: '+ 10',
                      filled: true,
                      onTap: () => _adjust(10),
                    ),
                    const SizedBox(width: 10),
                    _StepChip(
                      label: '+ 50',
                      outlined: true,
                      onTap: () => _adjust(50),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            AppL10n.pick('Market Average:', 'متوسط السوق:'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            _aiQuote != null
                                ? _aiQuote!.rangeLabel(isArabic: AppL10n.isAr)
                                : AppL10n.pick('200 - 300 EGP', '٢٠٠ - ٣٠٠ ج.م'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      if (_aiQuote != null) ...<Widget>[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              AppL10n.pick(
                                'Expected Duration:',
                                'المدة المتوقعة:',
                              ),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              _aiQuote!.durationLabel(isArabic: AppL10n.isAr),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.lightbulb_rounded,
                            color: AppColors.creamCircle,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppL10n.pick(
                                'Craftsmen accept or negotiate based on this budget.',
                                'يقبل الحرفيون أو يتفاوضون بناءً على هذه الميزانية.',
                              ),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 13,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(_budget),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: const Color(0xFF052E20),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      AppL10n.pick('Confirm Price', 'تأكيد السعر'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.label,
    required this.onTap,
    this.filled = false,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : const Color(0xFF0B3F2E),
          borderRadius: BorderRadius.circular(10),
          border: outlined
              ? Border.all(color: AppColors.primary, width: 1.5)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled ? const Color(0xFF052E20) : Colors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
