import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:gap/gap.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../providers/image_provider.dart';
import '../core/app_theme.dart';

// Conditionally import dart:html for web
import 'dart:html' as html if (dart.library.html) 'dart:html';

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  Color _backgroundColor = Colors.transparent;
  String? _backgroundAsset;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(imageEditorProvider.notifier).processImage());
  }

  Future<void> _openManualEditor(Uint8List bytes) async {
    final editedImage = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageEditor(
          image: bytes,
        ),
      ),
    );

    if (editedImage != null && editedImage is Uint8List) {
      ref.read(imageEditorProvider.notifier).setProcessedImage(editedImage);
    }
  }

  void _downloadImage() async {
    final image = await _screenshotController.capture();
    if (image != null) {
      try {
        if (kIsWeb) {
          // Reliable web download using AnchorElement
          final blob = html.Blob([image], 'image/png');
          final url = html.Url.createObjectUrlFromBlob(blob);
          final anchor = html.AnchorElement(href: url)
            ..setAttribute('download', 'jewelry_design_${DateTime.now().millisecondsSinceEpoch}.png')
            ..click();
          html.Url.revokeObjectUrl(url);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Design downloaded successfully!')),
          );
        } else {
          // Mobile placeholder (requires specialized plugin for real gallery saving)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saving to Gallery... (Simulated)')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(imageEditorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('EDIT DESIGN'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: state.processedImage != null ? _downloadImage : null,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Center(
                  child: state.isLoading
                      ? _buildLoadingState()
                      : _buildPreviewState(state.processedImage ?? state.originalImage!),
                ),
                if (state.errorMessage != null && !state.isLoading)
                  Positioned(
                    top: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primaryGold),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: AppTheme.primaryGold),
                          const Gap(12),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: GoogleFonts.inter(fontSize: 12, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _buildControls(state.processedImage ?? state.originalImage!),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SpinKitCubeGrid(color: AppTheme.primaryGold, size: 50.0),
        const Gap(24),
        Text(
          'AI IS ENHANCING...',
          style: GoogleFonts.outfit(
            color: AppTheme.primaryGold,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    final state = ref.watch(imageEditorProvider);
    final isDemo = error.contains("Demo Mode");
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(isDemo ? Icons.info_outline : Icons.error_outline, 
             color: isDemo ? AppTheme.primaryGold : Colors.red, size: 60),
        const Gap(16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(error, textAlign: TextAlign.center, 
            style: GoogleFonts.inter(color: isDemo ? Colors.white : Colors.red)),
        ),
        const Gap(24),
        if (state.processedImage != null)
           ElevatedButton(
            onPressed: () => ref.read(imageEditorProvider.notifier).reset(),
            child: const Text('UPLOAD ANOTHER'),
          )
        else
          ElevatedButton(
            onPressed: () => ref.read(imageEditorProvider.notifier).processImage(),
            child: const Text('RETRY'),
          ),
      ],
    );
  }

  Widget _buildPreviewState(Uint8List imageBytes) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Screenshot(
        controller: _screenshotController,
        child: Container(
          decoration: BoxDecoration(
            color: _backgroundColor,
            image: _backgroundAsset != null
                ? DecorationImage(
                    image: NetworkImage(_backgroundAsset!),
                    fit: BoxFit.cover,
                  )
                : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              imageBytes,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(Uint8List imageBytes) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceBlack,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BACKGROUND SETTINGS',
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGold,
              letterSpacing: 1,
            ),
          ),
          const Gap(16),
          _buildBackgroundSelector(),
          const Gap(24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openManualEditor(imageBytes),
                  icon: const Icon(Icons.tune),
                  label: const Text('MANUAL FINISH'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundSelector() {
    final colors = [
      Colors.transparent,
      Colors.white,
      Colors.black,
      const Color(0xFFF3F4F6),
    ];

    final networkImages = [
      'https://images.unsplash.com/photo-1620121692029-d088224efc74?q=80&w=400', // Luxury gradient
      'https://images.unsplash.com/photo-1614850523296-e8c041de239b?q=80&w=400', // Silk texture
      'https://images.unsplash.com/photo-1557683316-973673baf926?q=80&w=400', // Premium dark
    ];

    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...colors.map((color) => _buildSelectionTile(
                child: color == Colors.transparent
                    ? const Icon(Icons.block, size: 20, color: Colors.white24)
                    : null,
                color: color,
                isSelected: _backgroundColor == color && _backgroundAsset == null,
                onTap: () => setState(() {
                  _backgroundColor = color;
                  _backgroundAsset = null;
                }),
              )),
          ...networkImages.map((url) => _buildSelectionTile(
                child: ClipOval(
                  child: Image.network(url, fit: BoxFit.cover, width: 50, height: 50),
                ),
                isSelected: _backgroundAsset == url,
                onTap: () => setState(() {
                  _backgroundAsset = url;
                }),
              )),
        ],
      ),
    );
  }

  Widget _buildSelectionTile({
    Widget? child,
    Color? color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppTheme.primaryGold : Colors.white24,
            width: 2,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppTheme.primaryGold.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}
