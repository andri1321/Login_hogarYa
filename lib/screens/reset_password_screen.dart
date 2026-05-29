import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscure1 = true;
  bool obscure2 = true;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFF4D5A),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              25,
              20,
              25,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              children: [

                /// 🔒 ICONO
                Container(
                  width: size.width * 0.22,
                  height: size.width * 0.22,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock,
                    size: size.width * 0.12,
                    color: const Color(0xFFFF4D5A),
                  ),
                ),

                SizedBox(height: size.height * 0.03),

                Text(
                  "Nueva Contraseña",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size.width * 0.055,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: size.height * 0.04),

                /// PASSWORD
                buildInput(
                  controller: passwordController,
                  hint: "Nueva contraseña",
                  obscure: obscure1,
                  toggle: () => setState(() => obscure1 = !obscure1),
                ),

                const SizedBox(height: 15),

                /// CONFIRM PASSWORD
                buildInput(
                  controller: confirmPasswordController,
                  hint: "Confirmar contraseña",
                  obscure: obscure2,
                  toggle: () => setState(() => obscure2 = !obscure2),
                ),

                SizedBox(height: size.height * 0.04),

                /// BOTÓN
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () async {

                      final pass = passwordController.text.trim();
                      final confirm = confirmPasswordController.text.trim();

                      if (pass.isEmpty || confirm.isEmpty) {
                        showMsg("Completa todos los campos");
                        return;
                      }

                      if (pass.length < 6) {
                        showMsg("Mínimo 6 caracteres");
                        return;
                      }

                      if (pass != confirm) {
                        showMsg("Las contraseñas no coinciden");
                        return;
                      }

                      setState(() => isLoading = true);

                      try {
                        await Supabase.instance.client.auth.updateUser(
                          UserAttributes(password: pass),
                        );

                        showMsg("Contraseña actualizada");

                        Navigator.pop(context);

                      } catch (e) {
                        showMsg("Error al actualizar contraseña");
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
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Guardar contraseña"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildInput({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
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
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            color: Colors.white70,
          ),
          onPressed: toggle,
        ),
      ),
    );
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
}