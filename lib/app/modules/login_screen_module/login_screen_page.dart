import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/login_screen_module/login_screen_controller.dart';
import 'package:shazomgps/app/theme/app_colors.dart';

/// Professional Login Screen Design - FIXED VERSION
/// Fixes:
/// - Opacity validation error resolved
/// - Logo size reduced (not stretched)
/// - Compact layout (no excessive scrolling)
/// - Everything fits on one screen
class LoginScreenPage extends StatelessWidget {
  const LoginScreenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ApplicationColors.lightBlue,
              ApplicationColors.lightBlue2,
              ApplicationColors.darkPurple.withOpacity(0.8),
            ],
          ),
        ),
        child: const SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 20),
                  _LogoSection(),
                  SizedBox(height: 32),
                  _LoginCard(),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Professional Logo Section - FIXED
class _LogoSection extends StatelessWidget {
  const _LogoSection();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        // Clamp values to ensure they're within valid range
        final clampedValue = value.clamp(0.0, 1.0);

        return Transform.scale(
          scale: clampedValue,
          child: Opacity(
            opacity: clampedValue,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xff216C98),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      "assets/images/app_logo.png",
                      height: 100, // Fixed size instead of percentage
                      width: 100, // Fixed size
                      cacheHeight: 120,
                      cacheWidth: 300,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'SHAZCOM GPS',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(2, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fleet Management System',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Modern Login Card - COMPACT VERSION
class _LoginCard extends StatelessWidget {
  const _LoginCard();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        // Clamp values to ensure they're within valid range
        final clampedValue = value.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(0, 30 * (1 - clampedValue)),
          child: Opacity(
            opacity: clampedValue,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 30,
                    spreadRadius: 5,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff2E323A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sign in to continue',
                        style: TextStyle(
                          fontSize: 13,
                          color: ApplicationColors.greyColor7676,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Form Fields
                      _UsernameField(),
                      const SizedBox(height: 16),
                      _PasswordField(),
                      const SizedBox(height: 12),

                      // Forgot Password
                      Align(
                        alignment: Alignment.centerRight,
                        child: _ForgotPasswordButton(),
                      ),
                      const SizedBox(height: 24),

                      // Login Button
                      _LoginButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Professional Username Field
class _UsernameField extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            'Email or Username',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ApplicationColors.darkBlack,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: ApplicationColors.greyColorF7,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ApplicationColors.greyColorC0.withOpacity(0.3),
            ),
          ),
          child: TextFormField(
            controller: controller.usernameController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Enter your email',
              hintStyle: TextStyle(
                color: ApplicationColors.greyHinttextColor,
                fontSize: 13,
              ),
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: ApplicationColors.lightBlue2,
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Professional Password Field
class _PasswordField extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            'Password',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ApplicationColors.darkBlack,
            ),
          ),
        ),
        Obx(() {
          return Container(
            decoration: BoxDecoration(
              color: ApplicationColors.greyColorF7,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ApplicationColors.greyColorC0.withOpacity(0.3),
              ),
            ),
            child: TextFormField(
              controller: controller.passwordController,
              obscureText: !controller.isPasswordVisible.value,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: const TextStyle(
                  color: ApplicationColors.greyHinttextColor,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: ApplicationColors.lightBlue2,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isPasswordVisible.value
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    color: ApplicationColors.greyColor7676,
                    size: 20,
                  ),
                  onPressed: controller.togglePasswordVisibility,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Styled Forgot Password Button
class _ForgotPasswordButton extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: controller.onForgotPassword,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        minimumSize: const Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: const Text(
        'Forgot Password?',
        style: TextStyle(
          color: ApplicationColors.lightBlue2,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Professional Login Button with Loading State
class _LoginButton extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isLoading
                ? [
                    ApplicationColors.greyColor7676,
                    ApplicationColors.greyColor7676,
                  ]
                : [
                    ApplicationColors.lightBlue2,
                    ApplicationColors.lightBlue,
                  ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isLoading
              ? []
              : [
                  BoxShadow(
                    color: ApplicationColors.lightBlue2.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : controller.onLogin,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sign In',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
        ),
      );
    });
  }
}
