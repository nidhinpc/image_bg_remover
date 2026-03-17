import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';

final aiServiceProvider = Provider((ref) => AIService());

class ImageEditorState {
  final Uint8List? originalImage;
  final Uint8List? processedImage;
  final bool isLoading;
  final String? errorMessage;

  ImageEditorState({
    this.originalImage,
    this.processedImage,
    this.isLoading = false,
    this.errorMessage,
  });

  ImageEditorState copyWith({
    Uint8List? originalImage,
    Uint8List? processedImage,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ImageEditorState(
      originalImage: originalImage ?? this.originalImage,
      processedImage: processedImage ?? this.processedImage,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ImageEditorNotifier extends StateNotifier<ImageEditorState> {
  final AIService _aiService;

  ImageEditorNotifier(this._aiService) : super(ImageEditorState());

  void setImage(Uint8List bytes) {
    state = state.copyWith(originalImage: bytes, processedImage: null, errorMessage: null);
  }

  Future<void> processImage() async {
    if (state.originalImage == null) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final enhanced = await _aiService.enhanceImage(state.originalImage!);
      final removedBg = await _aiService.removeBackground(enhanced);
      
      String? msg;
      if (AIService.isDemoMode) {
        msg = "Demo Mode: Actual AI removal requires a Remove.bg API Key.";
      }
      
      state = state.copyWith(processedImage: removedBg, isLoading: false, errorMessage: msg);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setProcessedImage(Uint8List bytes) {
    state = state.copyWith(processedImage: bytes, isLoading: false, errorMessage: null);
  }

  void reset() {
    state = ImageEditorState();
  }
}

final imageEditorProvider = StateNotifierProvider<ImageEditorNotifier, ImageEditorState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ImageEditorNotifier(aiService);
});
