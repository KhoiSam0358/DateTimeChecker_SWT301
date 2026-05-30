import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../logic/date_validator.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _dayController = TextEditingController();
  final _monthController = TextEditingController();
  final _yearController = TextEditingController();

  final _dayFocus = FocusNode();
  final _monthFocus = FocusNode();
  final _yearFocus = FocusNode();

  late AnimationController _bgAnimController;
  late AnimationController _resultAnimController;
  late Animation<double> _resultScaleAnim;
  late Animation<double> _resultOpacityAnim;

  bool? _isValidResult; // null = not checked yet
  String _resultMessage = '';
  bool _useServer = false;  // toggle: local vs server validation
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _resultAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _resultScaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _resultAnimController, curve: Curves.elasticOut),
    );

    _resultOpacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultAnimController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _dayFocus.dispose();
    _monthFocus.dispose();
    _yearFocus.dispose();
    _bgAnimController.dispose();
    _resultAnimController.dispose();
    super.dispose();
  }

  Future<void> _onCheck() async {
    if (!_formKey.currentState!.validate()) return;

    final day = int.parse(_dayController.text);
    final month = int.parse(_monthController.text);
    final year = int.parse(_yearController.text);

    if (_useServer) {
      // ── Server mode ──
      setState(() => _isLoading = true);
      final result = await ApiService.checkDate(day: day, month: month, year: year);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isValidResult = result.valid;
        _resultMessage = result.valid
            ? '$day/$month/$year là ngày hợp lệ! ✓ (Server)'
            : '${result.message} (Server)';
      });
    } else {
      // ── Local mode ──
      final isValid = DateValidator.isValidDate(year, month, day);
      setState(() {
        _isValidResult = isValid;
        _resultMessage = isValid
            ? '$day/$month/$year là ngày hợp lệ! ✓'
            : '$day/$month/$year KHÔNG phải ngày hợp lệ! ✗';
      });
    }

    _resultAnimController.reset();
    _resultAnimController.forward();

    HapticFeedback.mediumImpact();
  }

  void _onClear() {
    _dayController.clear();
    _monthController.clear();
    _yearController.clear();
    setState(() {
      _isValidResult = null;
      _resultMessage = '';
    });
    _resultAnimController.reset();
    _dayFocus.requestFocus();
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgAnimController,
        builder: (context, child) {
          return Container(
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            child: child,
          );
        },
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildHeader(),
                const SizedBox(height: 20),
                _buildModeToggle(),
                const SizedBox(height: 24),
                _buildInputCard(),
                const SizedBox(height: 24),
                _buildButtons(),
                const SizedBox(height: 24),
                _buildResultCard(),
                const SizedBox(height: 32),
                _buildInfoSection(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Animated calendar icon
        AnimatedBuilder(
          animation: _bgAnimController,
          builder: (context, child) {
            final pulse = 1.0 + 0.05 * sin(_bgAnimController.value * 2 * pi);
            return Transform.scale(
              scale: pulse,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.accentGradient,
                  boxShadow: AppTheme.glowShadow(AppTheme.accentBlue),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  size: 36,
                  color: AppTheme.primaryDark,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text('Date Time', style: AppTheme.headingLarge),
        ShaderMask(
          shaderCallback: (rect) => AppTheme.accentGradient.createShader(rect),
          child: Text(
            'Checker',
            style: AppTheme.headingLarge.copyWith(color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Kiểm tra tính hợp lệ của ngày tháng năm',
          style: AppTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(
          color: _useServer
              ? AppTheme.accentCyan.withValues(alpha: 0.5)
              : AppTheme.inputBorder.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                _useServer ? Icons.cloud_rounded : Icons.phone_android_rounded,
                color: _useServer ? AppTheme.accentCyan : AppTheme.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                _useServer ? 'Server Mode (localhost:3000)' : 'Local Mode',
                style: AppTheme.bodyMedium.copyWith(
                  color: _useServer ? AppTheme.accentCyan : AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Switch(
            value: _useServer,
            activeThumbColor: AppTheme.accentCyan,
            activeTrackColor: AppTheme.accentCyan.withValues(alpha: 0.3),
            inactiveThumbColor: AppTheme.textSecondary,
            inactiveTrackColor: AppTheme.inputBorder.withValues(alpha: 0.3),
            onChanged: (v) => setState(() => _useServer = v),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.inputBorder.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text('NHẬP NGÀY THÁNG', style: AppTheme.label),
              ],
            ),
            const SizedBox(height: 24),
            _buildTextField(
              controller: _dayController,
              focusNode: _dayFocus,
              label: 'Ngày (Day)',
              hint: '1 - 31',
              icon: Icons.today_rounded,
              validator: (v) => DateValidator.validateDay(v ?? ''),
              nextFocus: _monthFocus,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _monthController,
              focusNode: _monthFocus,
              label: 'Tháng (Month)',
              hint: '1 - 12',
              icon: Icons.date_range_rounded,
              validator: (v) => DateValidator.validateMonth(v ?? ''),
              nextFocus: _yearFocus,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _yearController,
              focusNode: _yearFocus,
              label: 'Năm (Year)',
              hint: '1000 - 3000',
              icon: Icons.calendar_view_month_rounded,
              validator: (v) => DateValidator.validateYear(v ?? ''),
              onSubmitted: (_) => _onCheck(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    FocusNode? nextFocus,
    void Function(String)? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9-]'))],
      style: AppTheme.bodyLarge,
      validator: validator,
      textInputAction: nextFocus != null ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: onSubmitted ?? (_) {
        if (nextFocus != null) nextFocus.requestFocus();
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: AppTheme.bodyMedium,
        hintStyle: AppTheme.bodyMedium.copyWith(
          color: AppTheme.textSecondary.withValues(alpha: 0.4),
        ),
        prefixIcon: Icon(icon, color: AppTheme.accentBlue, size: 22),
        filled: true,
        fillColor: AppTheme.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          borderSide: BorderSide(color: AppTheme.inputBorder.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          borderSide: BorderSide(color: AppTheme.inputBorder.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          borderSide: const BorderSide(color: AppTheme.inputFocusBorder, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          borderSide: const BorderSide(color: AppTheme.accentRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          borderSide: const BorderSide(color: AppTheme.accentRed, width: 2),
        ),
        errorStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppTheme.accentRed,
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        // Clear button
        Expanded(
          child: _AnimatedButton(
            onPressed: _onClear,
            gradient: null,
            borderColor: AppTheme.textSecondary.withValues(alpha: 0.3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.clear_all_rounded, color: AppTheme.textSecondary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Xóa',
                  style: AppTheme.buttonText.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Check button
        Expanded(
          flex: 2,
          child: _AnimatedButton(
            onPressed: _isLoading ? () {} : _onCheck,
            gradient: AppTheme.accentGradient,
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppTheme.primaryDark,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppTheme.primaryDark, size: 22),
                      const SizedBox(width: 8),
                      Text('Kiểm tra', style: AppTheme.buttonText),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    if (_isValidResult == null) return const SizedBox.shrink();

    final isValid = _isValidResult!;
    final gradient = isValid ? AppTheme.successGradient : AppTheme.errorGradient;
    final icon = isValid ? Icons.check_circle_rounded : Icons.cancel_rounded;
    final shadowColor = isValid ? AppTheme.accentGreen : AppTheme.accentRed;

    return AnimatedBuilder(
      animation: _resultAnimController,
      builder: (context, child) {
        return Opacity(
          opacity: _resultOpacityAnim.value,
          child: Transform.scale(
            scale: _resultScaleAnim.value,
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          gradient: gradient,
          boxShadow: AppTheme.glowShadow(shadowColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: Colors.white),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                _resultMessage,
                style: AppTheme.bodyLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.inputBorder.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppTheme.accentBlue, size: 18),
              const SizedBox(width: 8),
              Text('Quy tắc kiểm tra', style: AppTheme.label.copyWith(color: AppTheme.accentBlue)),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow(Icons.arrow_right_rounded, 'Ngày: 1 – 31'),
          _infoRow(Icons.arrow_right_rounded, 'Tháng: 1 – 12'),
          _infoRow(Icons.arrow_right_rounded, 'Năm: 1000 – 3000'),
          _infoRow(Icons.arrow_right_rounded, 'Tháng 2 năm nhuận: chia hết cho 4 (trừ bội 100, nhưng bội 400 vẫn nhuận)'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 18),
          const SizedBox(width: 4),
          Expanded(child: Text(text, style: AppTheme.bodyMedium)),
        ],
      ),
    );
  }
}

// ── Animated Button ─────────────────────────────────────────────────────────

class _AnimatedButton extends StatefulWidget {
  final VoidCallback onPressed;
  final LinearGradient? gradient;
  final Color? borderColor;
  final Widget child;

  const _AnimatedButton({
    required this.onPressed,
    required this.child,
    this.gradient,
    this.borderColor,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        ),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: widget.borderColor != null
                ? Border.all(color: widget.borderColor!)
                : null,
            boxShadow: widget.gradient != null
                ? [
                    BoxShadow(
                      color: AppTheme.accentBlue.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}

// ── Helper to avoid importing dart:math in the build ────────────────────────
// We already import it at the top of this file.
