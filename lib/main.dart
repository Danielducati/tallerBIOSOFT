import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ColorBoxes(),
    );
  }
}

class ColorBoxes extends StatefulWidget {
  const ColorBoxes({super.key});

  @override
  State<ColorBoxes> createState() => _ColorBoxesState();
}

class _ColorBoxesState extends State<ColorBoxes> {
  // Controla qué imagen se muestra en cada cuadro pequeño
  final List<bool> _isFirstImage = [true, true, true];

  // Imagen seleccionada para el cuadro grande
  String _selectedImage = 'assets/images/BMWM4.jpeg';

  // Controla la animación de desplazamiento
  bool _isAnimating = false;
  String? _movingImage;
  double _scale = 1.0;
  double _bottomPosition = 90;
  double _blur = 0.0;
  double _shadowOpacity = 0.0;

  void _toggleImage(int index) async {
    if (_isAnimating) return; // evita clics múltiples durante la animación

    setState(() {
      _isFirstImage[index] = !_isFirstImage[index];
      _movingImage =
          _isFirstImage[index]
              ? 'assets/images/${_getFirstImage(index)}'
              : 'assets/images/${_getSecondImage(index)}';
      _isAnimating = true;
      _scale = 1.0;
      _bottomPosition = 90; // posición inicial
      _blur = 0.0;
      _shadowOpacity = 0.0;
    });

    // Iniciar animación con pequeño retraso
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() {
      _bottomPosition = 250; // se eleva hasta el cuadro grande
      _scale = 3.0; // hace zoom
      _blur = 6.0; // agrega desenfoque
      _shadowOpacity = 0.5; // activa la sombra
    });

    // Esperar a que la animación termine
    await Future.delayed(const Duration(milliseconds: 1200));

    setState(() {
      _selectedImage = _movingImage!;
      _isAnimating = false;
      _movingImage = null;
      _scale = 1.0;
      _blur = 0.0;
      _shadowOpacity = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🖼️ Cuadro grande (imagen principal)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 800),
                  transitionBuilder: (
                    Widget child,
                    Animation<double> animation,
                  ) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: ClipRRect(
                    key: ValueKey(_selectedImage),
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      _selectedImage,
                      width: 300,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // 📸 Fila de imágenes pequeñas
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final imgPath =
                        _isFirstImage[index]
                            ? 'assets/images/${_getFirstImage(index)}'
                            : 'assets/images/${_getSecondImage(index)}';

                    return GestureDetector(
                      onTap: () => _toggleImage(index),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (
                            Widget child,
                            Animation<double> animation,
                          ) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          child: Image.asset(
                            imgPath,
                            key: ValueKey(imgPath),
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),

            // 🚀 Imagen animada que sube con zoom, blur y sombra
            if (_movingImage != null)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeInOutCubic,
                bottom: _bottomPosition,
                child: AnimatedScale(
                  scale: _scale,
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeInOutCubic,
                  child: Opacity(
                    opacity: _isAnimating ? 1.0 : 0.0,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 🌫️ Sombra difusa debajo de la imagen
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 400),
                          opacity: _shadowOpacity,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 30,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 🌬️ Imagen con desenfoque mientras se mueve
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: _blur,
                              sigmaY: _blur,
                            ),
                            child: Image.asset(
                              _movingImage!,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Define las imágenes pequeñas
  String _getFirstImage(int index) {
    switch (index) {
      case 0:
        return 'BMWM4.jpeg';
      case 1:
        return 'mazda3.jpeg';
      case 2:
        return 'YEISON.jpeg';
      default:
        return 'mazda2015.jpeg';
    }
  }

  String _getSecondImage(int index) {
    switch (index) {
      case 0:
        return 'YEISON.jpeg';
      case 1:
        return 'BMWM4.jpeg';
      case 2:
        return 'mazda3.jpeg';
      default:
        return 'mazda2015.jpeg';
    }
  }
}
