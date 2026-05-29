import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hogar_ya/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = AuthService();

  bool _obscureText = true;
  bool isLoading = false;

  /// 🔥 RATE LIMIT
  int failedAttempts = 0;
  DateTime? blockedUntil;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFFF4D5A),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.07,
              20,
              screenWidth * 0.07,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              children: [

                SizedBox(height: size.height * 0.03),

                /// 🔵 ICONO
                Container(
                  width: screenWidth * 0.25,
                  height: screenWidth * 0.25,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.home,
                    size: screenWidth * 0.12,
                    color: const Color(0xFFFF4D5A),
                  ),
                ),

                SizedBox(height: size.height * 0.025),

                /// 📝 TITULO
                Text(
                  "Welcome To HogarYa",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: size.height * 0.04),

                /// 📧 EMAIL
                _label("Correo electrónico"),
                const SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _input("Email"),
                ),

                const SizedBox(height: 15),

                /// 🔒 PASSWORD
                _label("Contraseña"),
                const SizedBox(height: 8),
                TextField(
                  controller: passwordController,
                  obscureText: _obscureText,
                  style: const TextStyle(color: Colors.white),
                  decoration: _input("Contraseña").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white70,
                      ),
                      onPressed: () {
                        setState(() => _obscureText = !_obscureText);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// 🔗 LINKS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextButton(
                        onPressed: () => context.push("/register"),
                        child: const Text(
                          "No tienes cuenta? Regístrate",
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.push("/forgot-password"),
                      child: const Text(
                        "Olvidé contraseña",
                        style: TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: size.height * 0.03),

                /// 🔘 BOTÓN LOGIN
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {

                            /// 🔥 BLOQUEO
                            if (blockedUntil != null &&
                                DateTime.now().isBefore(blockedUntil!)) {
                              final seconds = blockedUntil!
                                  .difference(DateTime.now())
                                  .inSeconds;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      "Demasiados intentos. Intenta en $seconds s"),
                                ),
                              );
                              return;
                            }

                            setState(() => isLoading = true);

                            try {
                              final res = await auth.signIn(
  email: emailController.text.trim(),
  password: passwordController.text.trim(),
);

                              failedAttempts = 0;

                              if (res.user != null) {
                                if (res.user!.emailConfirmedAt == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          "Debes confirmar tu correo"),
                                    ),
                                  );
                                  return;
                                }

                                context.go('/home');
                              }

                            } on AuthException {
                              failedAttempts++;

                              if (failedAttempts >= 5) {
                                blockedUntil = DateTime.now()
                                    .add(const Duration(seconds: 30));
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text("Correo o contraseña incorrectos"),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Error inesperado"),
                                ),
                              );
                            }

                            setState(() => isLoading = false);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "Iniciar sesión",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  InputDecoration _input(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.25),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }
}