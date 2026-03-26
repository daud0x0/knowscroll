import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/ugc_provider.dart';
import '../../../domain/entities/ugc_card.dart';
import '../../../domain/entities/card.dart';
import '../../widgets/cards/quiz_card_widget.dart';
import '../../widgets/cards/true_false_card_widget.dart';

class CreateCardScreen extends ConsumerStatefulWidget {
  const CreateCardScreen({super.key});

  @override
  ConsumerState<CreateCardScreen> createState() => _CreateCardScreenState();
}

class _CreateCardScreenState extends ConsumerState<CreateCardScreen> {
  final _pageController = PageController();
  int _step = 0;

  // Type selection
  String? _selectedType; // 'quiz' | 'trueFalse'

  // Form state
  final _questionCtrl = TextEditingController();
  final _option0Ctrl = TextEditingController();
  final _option1Ctrl = TextEditingController();
  final _option2Ctrl = TextEditingController();
  final _option3Ctrl = TextEditingController();
  final _explanationCtrl = TextEditingController();
  int _correctIndex = 0;
  bool _tfAnswer = true; // for T/F cards
  String _selectedCategory = 'Science';

  final _categories = [
    'Science', 'History', 'Vocabulary', 'Technology',
    'Mathematics', 'Philosophy', 'Culture',
  ];

  bool _submitted = false;

  @override
  void dispose() {
    _pageController.dispose();
    _questionCtrl.dispose();
    _option0Ctrl.dispose();
    _option1Ctrl.dispose();
    _option2Ctrl.dispose();
    _option3Ctrl.dispose();
    _explanationCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step < 3) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _step1Valid() => _selectedType != null;

  bool _step2Valid() {
    if (_selectedType == 'quiz') {
      return _questionCtrl.text.trim().isNotEmpty &&
          _option0Ctrl.text.trim().isNotEmpty &&
          _option1Ctrl.text.trim().isNotEmpty &&
          _explanationCtrl.text.trim().isNotEmpty;
    } else {
      return _questionCtrl.text.trim().isNotEmpty && _explanationCtrl.text.trim().isNotEmpty;
    }
  }

  void _submitCard() {
    final id = 'ugc_${DateTime.now().millisecondsSinceEpoch}';
    final KnowledgeCard card;

    if (_selectedType == 'quiz') {
      final options = [
        _option0Ctrl.text.trim(),
        _option1Ctrl.text.trim(),
        _option2Ctrl.text.trim().isEmpty ? null : _option2Ctrl.text.trim(),
        _option3Ctrl.text.trim().isEmpty ? null : _option3Ctrl.text.trim(),
      ].whereType<String>().toList();

      card = UgcQuizCard(
        id: id,
        category: _selectedCategory,
        question: _questionCtrl.text.trim(),
        options: options,
        correctOptionIndex: _correctIndex.clamp(0, options.length - 1),
        explanation: _explanationCtrl.text.trim(),
      );
    } else {
      card = UgcTrueFalseCard(
        id: id,
        category: _selectedCategory,
        statement: _questionCtrl.text.trim(),
        isTrue: _tfAnswer,
        explanation: _explanationCtrl.text.trim(),
      );
    }

    ref.read(ugcProvider.notifier).submitCard(card);
    setState(() {
      _submitted = true;
      _step = 3;
    });
    _pageController.animateToPage(3, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          ['Choose Type', 'Fill Content', 'Preview', 'Done'][_step],
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Step indicator
          _StepIndicator(currentStep: _step),
          const SizedBox(height: 8),

          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1(),
                _buildStep2(),
                _buildStep3(),
                _buildStep4(),
              ],
            ),
          ),

          // Navigation buttons
          if (_step < 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _prevStep,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _GradientButton(
                      label: _step == 2 ? 'Submit Card' : 'Continue',
                      onPressed: () {
                        if (_step == 0 && _step1Valid()) _nextStep();
                        if (_step == 1 && _step2Valid()) _nextStep();
                        if (_step == 2) _submitCard();
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Step 1: Type Picker ────────────────────────────────────────────────

  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What kind of card do you want to create?',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 24),
          _TypeCard(
            isSelected: _selectedType == 'quiz',
            icon: Icons.format_list_numbered_rounded,
            title: 'Quiz Card',
            subtitle: 'A multiple-choice question with 2–4 options',
            color: const Color(0xFF6200EA),
            onTap: () => setState(() => _selectedType = 'quiz'),
          ),
          const SizedBox(height: 16),
          _TypeCard(
            isSelected: _selectedType == 'trueFalse',
            icon: Icons.balance_rounded,
            title: 'True / False Card',
            subtitle: 'A statement the user marks as true or false',
            color: const Color(0xFF03DAC6),
            onTap: () => setState(() => _selectedType = 'trueFalse'),
          ),
        ],
      ),
    );
  }

  // ── Step 2: Content Form ───────────────────────────────────────────────

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category
          const Text('Category', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((cat) {
              final selected = _selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFF6200EA) : Colors.white10,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? const Color(0xFF6200EA) : Colors.white24,
                    ),
                  ),
                  child: Text(cat, style: TextStyle(color: selected ? Colors.white : Colors.white54, fontSize: 12)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Question/Statement
          _Field(
            controller: _questionCtrl,
            label: _selectedType == 'trueFalse' ? 'Statement' : 'Question',
            hint: _selectedType == 'trueFalse'
                ? 'e.g. The Great Wall of China is visible from space.'
                : 'e.g. Which planet is closest to the sun?',
            maxLines: 3,
          ),
          const SizedBox(height: 16),

          if (_selectedType == 'quiz') ...[
            Row(
              children: [
                Expanded(child: _OptionField(ctrl: _option0Ctrl, label: 'Option A', isCorrect: _correctIndex == 0, onCorrect: () => setState(() => _correctIndex = 0))),
                const SizedBox(width: 10),
                Expanded(child: _OptionField(ctrl: _option1Ctrl, label: 'Option B', isCorrect: _correctIndex == 1, onCorrect: () => setState(() => _correctIndex = 1))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _OptionField(ctrl: _option2Ctrl, label: 'Option C (opt.)', isCorrect: _correctIndex == 2, onCorrect: () => setState(() => _correctIndex = 2))),
                const SizedBox(width: 10),
                Expanded(child: _OptionField(ctrl: _option3Ctrl, label: 'Option D (opt.)', isCorrect: _correctIndex == 3, onCorrect: () => setState(() => _correctIndex = 3))),
              ],
            ),
            const SizedBox(height: 6),
            const Text('Tap ✓ to mark the correct answer', style: TextStyle(color: Colors.white38, fontSize: 11)),
          ] else ...[
            // True/False toggle
            Row(
              children: [
                const Text('Answer:', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(width: 16),
                _TFToggle(value: _tfAnswer, onChanged: (v) => setState(() => _tfAnswer = v)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          _Field(
            controller: _explanationCtrl,
            label: 'Explanation',
            hint: 'A short explanation of why this answer is correct.',
            maxLines: 3,
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ── Step 3: Preview ────────────────────────────────────────────────────

  Widget _buildStep3() {
    final options = [
      _option0Ctrl.text.trim(),
      _option1Ctrl.text.trim(),
      _option2Ctrl.text.trim().isEmpty ? null : _option2Ctrl.text.trim(),
      _option3Ctrl.text.trim().isEmpty ? null : _option3Ctrl.text.trim(),
    ].whereType<String>().toList();

    Widget previewCard;
    if (_selectedType == 'quiz') {
      previewCard = QuizCardWidget(
        card: UgcQuizCard(
          id: 'preview',
          category: _selectedCategory,
          question: _questionCtrl.text.trim().isEmpty ? 'Your question here...' : _questionCtrl.text.trim(),
          options: options.isEmpty ? ['Option A', 'Option B'] : options,
          correctOptionIndex: _correctIndex.clamp(0, (options.isEmpty ? 1 : options.length - 1)),
          explanation: _explanationCtrl.text.trim().isEmpty ? 'Your explanation here.' : _explanationCtrl.text.trim(),
        ),
      );
    } else {
      previewCard = TrueFalseCardWidget(
        card: UgcTrueFalseCard(
          id: 'preview',
          category: _selectedCategory,
          statement: _questionCtrl.text.trim().isEmpty ? 'Your statement here...' : _questionCtrl.text.trim(),
          isTrue: _tfAnswer,
          explanation: _explanationCtrl.text.trim().isEmpty ? 'Your explanation here.' : _explanationCtrl.text.trim(),
        ),
      );
    }

    return Stack(
      children: [
        previewCard,
        Positioned(
          top: 60,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.preview_rounded, color: Colors.white54, size: 14),
                  SizedBox(width: 6),
                  Text('Preview Mode', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 108,
          left: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF6200EA).withOpacity(0.85),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_rounded, size: 12, color: Colors.white),
                SizedBox(width: 4),
                Text('Created by You', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Step 4: Success ────────────────────────────────────────────────────

  Widget _buildStep4() {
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
                gradient: const LinearGradient(
                  colors: [Color(0xFF6200EA), Color(0xFF03DAC6)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6200EA).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded, size: 54, color: Colors.white),
            ),
            const SizedBox(height: 32),
            const Text(
              'Card Submitted!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange.withOpacity(0.4)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_top_rounded, color: Colors.orange, size: 14),
                  SizedBox(width: 6),
                  Text('Pending Review — Auto-approving in 3s',
                      style: TextStyle(color: Colors.orange, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your card is now in the review queue.\nOnce approved, it will appear live in the feed for all users.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 40),
            _GradientButton(
              label: 'Back to Feed',
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('View My Cards', style: TextStyle(color: Colors.white54)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable sub-widgets ─────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: List.generate(4, (i) {
          final active = i <= currentStep;
          return Expanded(
            child: Container(
              height: 3,
              margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: active
                    ? const LinearGradient(colors: [Color(0xFF6200EA), Color(0xFF03DAC6)])
                    : null,
                color: active ? null : Colors.white12,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final bool isSelected;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _TypeCard({
    required this.isSelected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : const Color(0xFF161620),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? color : Colors.white.withOpacity(0.08),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: color, size: 22),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;

  const _Field({required this.controller, required this.label, required this.hint, required this.maxLines});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24),
            filled: true,
            fillColor: const Color(0xFF1A1A28),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF6200EA)),
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final bool isCorrect;
  final VoidCallback onCorrect;

  const _OptionField({required this.ctrl, required this.label, required this.isCorrect, required this.onCorrect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: ctrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Answer...',
                  hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  filled: true,
                  fillColor: const Color(0xFF1A1A28),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white12)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF6200EA))),
                ),
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onCorrect,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCorrect ? const Color(0xFF4CAF50).withOpacity(0.2) : Colors.white10,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isCorrect ? const Color(0xFF4CAF50) : Colors.white12),
                ),
                child: Icon(Icons.check, size: 16, color: isCorrect ? const Color(0xFF4CAF50) : Colors.white38),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TFToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _TFToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _TFBtn(label: 'TRUE', selected: value, color: const Color(0xFF4CAF50), onTap: () => onChanged(true)),
        const SizedBox(width: 10),
        _TFBtn(label: 'FALSE', selected: !value, color: const Color(0xFFE53935), onTap: () => onChanged(false)),
      ],
    );
  }
}

class _TFBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _TFBtn({required this.label, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.2) : Colors.white10,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : Colors.white24),
        ),
        child: Text(label, style: TextStyle(color: selected ? color : Colors.white54, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _GradientButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6200EA), Color(0xFF03DAC6)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6200EA).withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
