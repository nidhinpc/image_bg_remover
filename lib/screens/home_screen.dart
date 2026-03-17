import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../providers/image_provider.dart';
import 'editor_screen.dart';
import '../core/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      final bytes = await image.readAsBytes();
      ref.read(imageEditorProvider.notifier).setImage(bytes);
      
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EditorScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.backgroundBlack,
              AppTheme.backgroundBlack.withOpacity(0.8),
              AppTheme.primaryGold.withOpacity(0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Icon(
                  Icons.diamond_outlined,
                  size: 80,
                  color: AppTheme.primaryGold,
                ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),
                const Gap(24),
                Text(
                  'JEWELRY AI',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: AppTheme.primaryGold,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                Text(
                  'Premium Image Enhancement',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white70,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 400.ms),
                const Spacer(),
                _buildUploadButton(
                  'SELECT FROM GALLERY',
                  Icons.photo_library_outlined,
                  () => _pickImage(ImageSource.gallery),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.5),
                const Gap(16),
                _buildUploadButton(
                  'TAKE A PHOTO',
                  Icons.camera_alt_outlined,
                  () => _pickImage(ImageSource.camera),
                  isOutlined: true,
                ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5),
                const Gap(48),
                Text(
                  'Automatically remove background & enhance clarity',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.white38,
                  ),
                ),
                const Gap(24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadButton(String text, IconData icon, VoidCallback onPressed, {bool isOutlined = false}) {
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: AppTheme.primaryGold),
        label: Text(text),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppTheme.primaryGold, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          foregroundColor: AppTheme.primaryGold,
          textStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      );
    }
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.black),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1),
        elevation: 10,
        shadowColor: AppTheme.primaryGold.withOpacity(0.5),
      ),
    );
  }
}
