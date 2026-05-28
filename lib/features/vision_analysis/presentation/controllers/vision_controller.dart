import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../../domain/usecases/analyze_image_usecase.dart';
import '../../domain/usecases/ask_about_image_usecase.dart';

class VisionState {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;
  final String? error;

  const VisionState({
    this.analysis,
    this.isAnalyzing = false,
    this.error,
  });

  VisionState copyWith({
    CraftAnalysisEntity? analysis,
    bool? isAnalyzing,
    String? error,
  }) {
    return VisionState(
      analysis: analysis ?? this.analysis,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      error: error,
    );
  }
}

class VisionNotifier extends StateNotifier<VisionState> {
  final AnalyzeImageUseCase _analyze;
  final AskAboutImageUseCase _ask;
  final Uuid _uuid = const Uuid();

  VisionNotifier(
    this._analyze,
    this._ask,
  ) : super(const VisionState());

  Future<Uint8List> _readImageBytes(String imagePath) async {
    return File(imagePath).readAsBytes();
  }

  Future<void> analyzeImage({
    required String imagePath,
    required AnalysisMode mode,
    String? productContext,
  }) async {
    state = state.copyWith(
      isAnalyzing: true,
      error: null,
    );

    try {
      final bytes = await _readImageBytes(imagePath);

      var analysis = CraftAnalysisEntity(
        id: _uuid.v4(),
        imagePath: imagePath,
        analysisText: '',
        mode: mode,
        analyzedAt: DateTime.now(),
        isStreaming: true,
      );

      state = state.copyWith(analysis: analysis);

      var accumulated = '';

      final params = AnalyzeImageParams(
        imageBytes: bytes,
        mode: mode,
        productContext: productContext,
      );

      await for (final chunk in _analyze(params)) {
        chunk.fold(
          (failure) {
            analysis = analysis.copyWith(
              analysisText: 'Error: ${failure.message}',
              isStreaming: false,
            );

            state = state.copyWith(
              analysis: analysis,
              isAnalyzing: false,
              error: failure.message,
            );
          },
          (token) {
            accumulated += token;

            analysis = analysis.copyWith(
              analysisText: accumulated,
            );

            state = state.copyWith(
              analysis: analysis,
              error: null,
            );
          },
        );
      }

      analysis = analysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      );

      state = state.copyWith(
        analysis: analysis,
        isAnalyzing: false,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> askAboutImage({
    required String imagePath,
    required String question,
  }) async {
    if (question.trim().isEmpty) return;

    state = state.copyWith(
      isAnalyzing: true,
      error: null,
    );

    try {
      final bytes = await _readImageBytes(imagePath);

      var analysis = CraftAnalysisEntity(
        id: _uuid.v4(),
        imagePath: imagePath,
        analysisText: '',
        mode: AnalysisMode.custom,
        analyzedAt: DateTime.now(),
        isStreaming: true,
        customQuestion: question.trim(),
      );

      state = state.copyWith(analysis: analysis);

      var accumulated = '';

      final params = AskAboutImageParams(
        imageBytes: bytes,
        question: question.trim(),
      );

      await for (final chunk in _ask(params)) {
        chunk.fold(
          (failure) {
            analysis = analysis.copyWith(
              analysisText: 'Error: ${failure.message}',
              isStreaming: false,
            );

            state = state.copyWith(
              analysis: analysis,
              isAnalyzing: false,
              error: failure.message,
            );
          },
          (token) {
            accumulated += token;

            analysis = analysis.copyWith(
              analysisText: accumulated,
            );

            state = state.copyWith(
              analysis: analysis,
              error: null,
            );
          },
        );
      }

      analysis = analysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      );

      state = state.copyWith(
        analysis: analysis,
        isAnalyzing: false,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = const VisionState();
  }
}

final visionProvider =
    StateNotifierProvider.autoDispose<VisionNotifier, VisionState>(
  (ref) {
    return VisionNotifier(
      sl<AnalyzeImageUseCase>(),
      sl<AskAboutImageUseCase>(),
    );
  },
);