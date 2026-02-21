// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shazomgps/app/modules/login_screen_module/login_screen_controller.dart';
//
//
// class LoginScreenPage extends GetView<LoginScreenController> {
//   LoginScreenPage({super.key});
//   final LoginScreenController controller = Get.put(LoginScreenController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               minHeight: MediaQuery.of(context).size.height,
//             ),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 30.0),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   // Logo Section
//                   _buildLogoSection(context),
//                   const SizedBox(height: 40),
//
//                   // Login Form
//                   _buildLoginForm(context),
//                   const SizedBox(height: 30),
//
//                   // Login Button
//                   _buildLoginButton(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLogoSection(BuildContext context) {
//     var width = MediaQuery.of(context).size.width;
//     var height = MediaQuery.of(context).size.height;
//
//     return Center(
//       child: Image.asset("assets/images/logo_loginpage.png",
//           height: height * 0.2, width: width * 0.70),
//     );
//   }
//
//   Widget _buildLoginForm(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(30),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             spreadRadius: 5,
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Login Title
//           const Text(
//             'Login',
//             style: TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 30),
//
//           // Username Field
//           _buildUsernameField(),
//           const SizedBox(height: 25),
//
//           // Password Field
//           _buildPasswordField(),
//           const SizedBox(height: 25),
//
//           // Server Dropdown (if needed)
//           // _buildServerDropdown(),
//
//           const SizedBox(height: 20),
//
//           // Forgot Password
//           _buildForgotPasswordButton(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildUsernameField() {
//     return TextFormField(
//       controller: controller.usernameController,
//       decoration: InputDecoration(
//         labelText: 'Username',
//         hintText: 'Enter your username',
//         prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.grey),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.grey),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
//         ),
//         contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
//       ),
//       style: const TextStyle(fontSize: 16),
//       keyboardType: TextInputType.emailAddress,
//     );
//   }
//
//   Widget _buildPasswordField() {
//     return Obx(
//           () => TextFormField(
//         controller: controller.passwordController,
//         obscureText: !controller.isPasswordVisible.value,
//         decoration: InputDecoration(
//           labelText: 'Password',
//           hintText: 'Enter your password',
//           prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
//           suffixIcon: IconButton(
//             icon: Icon(
//               controller.isPasswordVisible.value
//                   ? Icons.visibility
//                   : Icons.visibility_off,
//               color: Colors.grey,
//             ),
//             onPressed: controller.togglePasswordVisibility,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: const BorderSide(color: Colors.grey),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: const BorderSide(color: Colors.grey),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
//           ),
//           contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
//         ),
//         style: const TextStyle(fontSize: 16),
//       ),
//     );
//   }
//
//   Widget _buildForgotPasswordButton() {
//     return Center(
//       child: TextButton(
//         onPressed: controller.onForgotPassword,
//         child: const Text(
//           'Forgot Your Password?',
//           style: TextStyle(
//             color: Color(0xFF1976D2),
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLoginButton() {
//     return Obx(
//           () => SizedBox(
//         width: double.infinity,
//         height: 55,
//         child: ElevatedButton(
//           onPressed: controller.isLoading.value ? null : controller.onLogin,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF1976D2),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(30),
//             ),
//             elevation: 3,
//             padding: const EdgeInsets.symmetric(vertical: 15),
//           ),
//           child: controller.isLoading.value
//               ? const SizedBox(
//             width: 24,
//             height: 24,
//             child: CircularProgressIndicator(
//               color: Colors.white,
//               strokeWidth: 3,
//             ),
//           )
//               : const Text(
//             'LOG IN',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               letterSpacing: 1,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
// }


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shazomgps/app/modules/login_screen_module/login_screen_controller.dart';

class LoginScreenPage extends GetView<LoginScreenController> {
  const LoginScreenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LogoSection(),
                  const SizedBox(height: 40),
                  _LoginForm(),
                  const SizedBox(height: 30),
                  _LoginButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo Widget
class _LogoSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    return Center(
      child: Image.asset(
        "assets/images/logo_loginpage.png",
        height: height * 0.2,
        width: width * 0.7,
      ),
    );
  }
}

/// Login Form Widget
class _LoginForm extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 5,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Login',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 30),
          _UsernameField(),
          const SizedBox(height: 25),
          _PasswordField(),
          const SizedBox(height: 25),
          _ForgotPasswordButton(),
        ],
      ),
    );
  }
}

/// Username Field
class _UsernameField extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller.usernameController,
      decoration: InputDecoration(
        labelText: 'Username',
        hintText: 'Enter your username',
        prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      ),
      style: const TextStyle(fontSize: 16),
      keyboardType: TextInputType.emailAddress,
    );
  }
}

/// Password Field
class _PasswordField extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return TextFormField(
        controller: controller.passwordController,
        obscureText: !controller.isPasswordVisible.value,
        decoration: InputDecoration(
          labelText: 'Password',
          hintText: 'Enter your password',
          prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
          suffixIcon: IconButton(
            icon: Icon(
              controller.isPasswordVisible.value ? Icons.visibility : Icons.visibility_off,
              color: Colors.grey,
            ),
            onPressed: controller.togglePasswordVisibility,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
        ),
        style: const TextStyle(fontSize: 16),
      );
    });
  }
}

/// Forgot Password Button
class _ForgotPasswordButton extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: controller.onForgotPassword,
        child: const Text(
          'Forgot Your Password?',
          style: TextStyle(
            color: Color(0xFF1976D2),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Login Button
class _LoginButton extends GetView<LoginScreenController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.onLogin,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1976D2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            elevation: 3,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          child: controller.isLoading.value
              ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
          )
              : const Text(
            'LOG IN',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1),
          ),
        ),
      );
    });
  }
}

