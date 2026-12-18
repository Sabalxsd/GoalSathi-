import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../repository/team_repository.dart';
import '../../viewmodel/auth_viewmodel.dart';

class JoinTeamScreen extends StatefulWidget {
  const JoinTeamScreen({super.key});

  @override
  State<JoinTeamScreen> createState() => _JoinTeamScreenState();
}

class _JoinTeamScreenState extends State<JoinTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  bool _isLoading = false;

  static const Color _deep = Color(0xFF06130B);
  static const Color _forest = Color(0xFF1F5C3B);
  static const Color _forestLight = Color(0xFF2F7D52);
  static const Color _cream = Color(0xFFF6F0E1);
  static const Color _coral = Color(0xFFFF6B5E);
  static const Color _coralLight = Color(0xFFFF9A8B);

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String? _validateCode(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) {
      return 'Please enter the team invite code';
    }
    if (code.length < 4) {
      return 'Invite code must be at least 4 characters';
    }
    return null;
  }

  Future<void> _handleJoinTeam() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final authVm = context.read<AuthViewModel>();
    final user = authVm.currentUser;

    if (user == null) {
      _showSnackBar('You must be signed in to join a team.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final teamRepo = TeamRepository();
      await teamRepo.joinTeamWithInviteCode(
        inviteCode: _codeController.text,
        user: user,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);
      _showSnackBar('Successfully joined team!', isError: false);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showSnackBar(e.toString().replaceAll('Exception: ', ''), isError: true);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? _coral : _forestLight,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _deep,
      body: Stack(
        children: [
          const Positioned(
            top: -110,
            left: -100,
            child: _GlowBlob(color: _forest, size: 300),
          ),
          const Positioned(
            bottom: -100,
            right: -90,
            child: _GlowBlob(color: _coral, size: 260, opacity: 0.18),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBrand(),
                      const SizedBox(height: 34),
                      _buildCard(),
                      const SizedBox(height: 22),
                      Text(
                        'Goal Sathi · Team Collaboration',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _cream.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrand() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _cream, width: 2),
          ),
          child: Center(
            child: Container(
              width: 17,
              height: 17,
              decoration: const BoxDecoration(
                color: _coral,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Goal Sathi',
          style: TextStyle(
            color: _cream,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: const Color(0xFF102319).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _cream.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 35,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Join a team',
              style: TextStyle(
                color: _cream,
                fontSize: 26,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Enter the invite code provided by your coach to join your team squad.',
              style: TextStyle(
                color: _cream.withValues(alpha: 0.68),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Invite code',
              style: TextStyle(
                color: _coralLight,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _codeController,
              validator: _validateCode,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              style: const TextStyle(
                color: _cream,
                letterSpacing: 2.0,
                fontWeight: FontWeight.bold,
              ),
              onFieldSubmitted: (_) => _handleJoinTeam(),
              decoration: _inputDecoration(
                hint: 'e.g. GS1234',
                icon: Icons.vpn_key_outlined,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleJoinTeam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _coral,
                  disabledBackgroundColor: _coral.withValues(alpha: 0.55),
                  foregroundColor: _deep,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 5,
                ),
                child: _isLoading
                    ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: _deep,
                  ),
                )
                    : const Text(
                  'Join team',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 17),
                label: const Text('Back'),
                style: TextButton.styleFrom(
                  foregroundColor: _coralLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _cream.withValues(alpha: 0.35)),
      prefixIcon: Icon(icon, color: _coralLight, size: 20),
      filled: true,
      fillColor: _deep.withValues(alpha: 0.65),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: _cream.withValues(alpha: 0.16)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _coral, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _coral),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _coral, width: 1.4),
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({
    required this.color,
    required this.size,
    this.opacity = 0.28,
  });

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
