import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Colors.teal;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- PNG Image ---
              SizedBox(
                height: 200,
                child: Image.asset(
                  'assets/maidd.png',
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 12),
              const Text(
                'ເຈົ້າເປັນຜູ້ໃຊ້ ຫຼື ແມ່ບ້ານ?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              _roleButton(
                context,
                icon: Icons.person,
                label: 'ຜູ້ໃຊ້',
                color: Colors.blueGrey.shade700,
                onTap: () => Navigator.pushNamed(context, '/login/user'),
              ),

              const SizedBox(height: 16),

              _roleButton(
                context,
                icon: Icons.cleaning_services,
                label: 'ແມ່ບ້ານ',
                color: primary,
                onTap: () => Navigator.pushNamed(context, '/login/maid'),
              ),

              const SizedBox(height: 28),

              _textLink(
                context,
                label: 'ສະໝັກຜູ້ໃຊ້',
                route: '/register/user',
              ),
              _textLink(
                context,
                label: 'ສະໝັກແມ່ບ້ານ',
                route: '/register/maid',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------
  // Modern Button
  // -------------------------------------------------------
  Widget _roleButton(
    BuildContext ctx, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: Icon(icon, size: 30, color: Colors.white),
          label: Text(
            label,
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
          onPressed: onTap,
        ),
      ),
    );
  }

  // -------------------------------------------------------
  // Text Link
  // -------------------------------------------------------
  Widget _textLink(BuildContext ctx,
      {required String label, required String route}) {
    return TextButton(
      onPressed: () => Navigator.pushNamed(ctx, route),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.teal,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
