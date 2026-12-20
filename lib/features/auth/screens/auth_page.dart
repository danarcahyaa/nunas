import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_containers.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../inventory/data/inventory_repository.dart';
import '../../reports/data/report_repository.dart';
import '../data/auth_repository.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  int _modeIndex = 0; // 0 = Masuk, 1 = Daftar
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool get _isRegister => _modeIndex == 1;

  bool _isValidEmail(String email) {
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return pattern.hasMatch(email);
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (!_isValidEmail(email)) {
      setState(() => _errorMessage = 'Masukkan alamat email yang valid.');
      return;
    }
    if (password.length < 6) {
      setState(() => _errorMessage = 'Password minimal 6 karakter.');
      return;
    }

    setState(() {
      _errorMessage = null;
      _submitting = true;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      if (_isRegister) {
        await repo.register(email: email, password: password);
      } else {
        await repo.signIn(email: email, password: password);
      }
      ref.invalidate(itemsProvider);
      ref.invalidate(reportProvider);
      if (mounted) {
        setState(() => _submitting = false);
        showAppToast(
          context,
          _isRegister ? 'Akun berhasil dibuat' : 'Berhasil masuk',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorMessage = mapAuthErrorMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.xxl,
            ),
            child: ResponsiveBody(
              desktopMaxWidth: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const ScallopAvatar(initial: 'N', size: 48),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nunas',
                              style: AppTypography.screenTitle,
                            ),
                            Text(
                              'Catatan stok, kasir, dan laba toko',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  HeroSageCard(
                    headlineSpans: [
                      TextSpan(
                        text: _isRegister ? 'Buat akun toko ' : 'Kelola toko ',
                      ),
                      TextSpan(
                        text: _isRegister ? 'baru' : 'lebih rapi',
                        style: AppTypography.heroHeadlineItalic,
                      ),
                    ],
                    description: _isRegister
                        ? 'Daftarkan email dan password untuk menyimpan seluruh barang serta transaksi akun Anda.'
                        : 'Masuk dengan email dan password untuk mengakses stok, kasir, dan laporan harian.',
                  ),
                  const SizedBox(height: AppSpace.xl),
                  SegmentedTabs(
                    labels: const ['Masuk', 'Daftar'],
                    selectedIndex: _modeIndex,
                    onChanged: _submitting
                        ? (_) {}
                        : (i) => setState(() {
                              _modeIndex = i;
                              _errorMessage = null;
                            }),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  if (_errorMessage != null) ...[
                    InlineWarningBanner(message: _errorMessage!),
                    const SizedBox(height: AppSpace.md),
                  ],
                  TextField(
                    controller: _emailCtrl,
                    enabled: !_submitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (_) => setState(() => _errorMessage = null),
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'nama@toko.com',
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  TextField(
                    controller: _passwordCtrl,
                    enabled: !_submitting,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: _isRegister
                        ? const [AutofillHints.newPassword]
                        : const [AutofillHints.password],
                    onChanged: (_) => setState(() => _errorMessage = null),
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText: 'Minimal 6 karakter',
                      helperStyle: AppTypography.caption,
                      suffixIcon: Tooltip(
                        message: _obscurePassword
                            ? 'Tampilkan password'
                            : 'Sembunyikan password',
                        child: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: AppIcon(
                            _obscurePassword
                                ? AppIconKind.eye
                                : AppIconKind.eyeOff,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  PrimaryPillButton(
                    label: _isRegister ? 'Buat Akun' : 'Masuk ke Toko',
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
