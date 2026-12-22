import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../food_asset.dart';
import '../food_models_provider.dart';

/// Visualiseur 3D d'un aliment : modèle .glb interactif (rotation automatique,
/// rotation et zoom au doigt) ou, à défaut, illustration animée.
class Food3DView extends ConsumerWidget {
  const Food3DView({super.key, required this.asset});

  final FoodAsset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasModel = switch (ref.watch(foodModelPathsProvider)) {
      AsyncData(:final value) => value.contains(asset.modelPath),
      _ => false,
    };

    return hasModel
        ? _InteractiveModel(key: ValueKey(asset), asset: asset)
        : _FloatingIllustration(asset: asset);
  }
}

class _InteractiveModel extends StatefulWidget {
  const _InteractiveModel({super.key, required this.asset});

  final FoodAsset asset;

  @override
  State<_InteractiveModel> createState() => _InteractiveModelState();
}

class _InteractiveModelState extends State<_InteractiveModel> {
  static const _rotationSpeed = 25; // degrés par seconde

  final _controller = Flutter3DController();
  bool _loaded = false;
  bool _rotating = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.onModelLoaded.addListener(_onModelLoaded);
  }

  @override
  void dispose() {
    _controller.onModelLoaded.removeListener(_onModelLoaded);
    super.dispose();
  }

  void _onModelLoaded() {
    if (!_controller.onModelLoaded.value || !mounted) return;
    setState(() {
      _loaded = true;
      _rotating = true;
    });
    _controller.startRotation(rotationSpeed: _rotationSpeed);
  }

  void _toggleRotation() {
    if (_rotating) {
      _controller.pauseRotation();
    } else {
      _controller.startRotation(rotationSpeed: _rotationSpeed);
    }
    setState(() => _rotating = !_rotating);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return _FloatingIllustration(asset: widget.asset);

    return Stack(
      children: [
        Positioned.fill(
          child: Flutter3DViewer(
            controller: _controller,
            src: widget.asset.modelPath,
            progressBarColor: Colors.transparent,
            enableTouch: true,
            onError: (_) {
              if (mounted) setState(() => _failed = true);
            },
          ),
        ),
        if (!_loaded) const Center(child: CircularProgressIndicator()),
        if (_loaded) ...[
          const Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Text(
              '👆 Fais-le tourner avec ton doigt',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7C85)),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 12,
            child: IconButton.filledTonal(
              tooltip: 'Recentrer',
              onPressed: _controller.resetCameraOrbit,
              icon: const Icon(Icons.center_focus_strong_rounded),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: IconButton.filledTonal(
              tooltip: _rotating ? 'Arrêter la rotation' : 'Faire tourner',
              onPressed: _toggleRotation,
              icon: Icon(
                _rotating ? Icons.pause_rounded : Icons.threesixty_rounded,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Illustration qui flotte doucement, quand aucun modèle 3D n'est disponible.
class _FloatingIllustration extends StatelessWidget {
  const _FloatingIllustration({required this.asset});

  final FoodAsset asset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(asset.path, width: 180, height: 180)
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(begin: -8, end: 8, duration: 1600.ms, curve: Curves.easeInOut)
          .rotate(begin: -0.02, end: 0.02, duration: 1600.ms),
    );
  }
}