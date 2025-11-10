import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LottieLoading extends StatelessWidget {
  final String? message;
  final double size;

  const LottieLoading({
    super.key,
    this.message,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Lottie.network(
              'https://lottie.host/4e6e23f8-9c3d-4c1d-8c3e-8b8e8b8e8b8e/8b8e8b8e8b.json',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const CircularProgressIndicator();
              },
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class LottieSuccess extends StatelessWidget {
  final String? message;
  final double size;
  final VoidCallback? onComplete;

  const LottieSuccess({
    super.key,
    this.message,
    this.size = 150,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Lottie.network(
              'https://lottie.host/647e5dca-5c7a-4c7e-8c3e-8b8e8b8e8b8e/8b8e8b8e8b.json',
              fit: BoxFit.contain,
              repeat: false,
              onLoaded: (composition) {
                if (onComplete != null) {
                  Future.delayed(composition.duration, onComplete!);
                }
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.check_circle, color: Colors.green, size: 100);
              },
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class LottieError extends StatelessWidget {
  final String? message;
  final double size;

  const LottieError({
    super.key,
    this.message,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Lottie.network(
              'https://lottie.host/8b8e8b8e-8b8e-8b8e-8b8e-8b8e8b8e8b8e/8b8e8b8e8b.json',
              fit: BoxFit.contain,
              repeat: false,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.error, color: Colors.red, size: 100);
              },
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.red,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class LottieAIThinking extends StatelessWidget {
  final String? message;
  final double size;

  const LottieAIThinking({
    super.key,
    this.message,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Lottie.network(
              'https://lottie.host/ai-thinking-animation.json',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
            ),
          ),
          if (message != null) ...[
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                message!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LottieMicrophone extends StatelessWidget {
  final bool isRecording;
  final double size;

  const LottieMicrophone({
    super.key,
    required this.isRecording,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: isRecording
          ? Lottie.network(
              'https://lottie.host/microphone-recording.json',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.mic,
                  size: size * 0.6,
                  color: Colors.red,
                );
              },
            )
          : Icon(
              Icons.mic_none,
              size: size * 0.6,
              color: Colors.grey,
            ),
    );
  }
}
