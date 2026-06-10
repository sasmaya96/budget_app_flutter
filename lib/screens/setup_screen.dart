import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../theme/app_theme.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cherry,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                const Icon(Icons.account_balance_wallet_rounded, 
                  color: AppColors.butter, size: 80),
                const SizedBox(height: 24),
                const Text(
                  'Halo! Mari Mulai.',
                  style: TextStyle(
                    color: AppColors.butter,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Lengkapi profilmu untuk laporan keuangan yang lebih personal.',
                  style: TextStyle(color: AppColors.oat, fontSize: 16),
                ),
                const SizedBox(height: 40),
                
                // INPUT NAMA
                const Text('NAMA PANGGILAN', 
                  style: TextStyle(color: AppColors.butter, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: AppColors.cherry, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    fillColor: AppColors.butter,
                    filled: true,
                    hintText: 'Misal: Budi',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                  validator: (v) => v!.isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 24),

                // INPUT EMAIL
                const Text('EMAIL TUJUAN LAPORAN', 
                  style: TextStyle(color: AppColors.butter, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(color: AppColors.cherry, fontWeight: FontWeight.bold),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    fillColor: AppColors.butter,
                    filled: true,
                    hintText: 'nama@email.com',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                  validator: (v) => !v!.contains('@') ? 'Masukkan email yang valid' : null,
                ),
                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.butter,
                      foregroundColor: AppColors.cherry,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        context.read<BudgetProvider>().saveProfile(
                          _nameController.text.trim(),
                          _emailController.text.trim(),
                        );
                      }
                    },
                    child: const Text('Simpan & Mulai', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
