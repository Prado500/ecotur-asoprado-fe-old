import 'dart:async';
import 'package:flutter/material.dart';
import '../models/tourist_service_model.dart';

class DetailsScreen extends StatefulWidget {
  final TouristService service;

  const DetailsScreen({super.key, required this.service});

  @override
  _DetailsScreenState createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  int _currentIndex = 0;
  late PageController _pageController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // 1. Configuramos el controlador del carrusel para que inicie en 0
    _pageController = PageController(initialPage: _currentIndex);

    // 2. Si el paquete tiene más de 1 imagen, activamos el Auto-Play
    if (widget.service.images.length > 1) {
      _startAutoPlay();
    }
  }

  // --- LÓGICA DEL SLIDE DECK ---

  // Función que inicia el ciclo automático cada 5 segundos
  void _startAutoPlay() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      int nextIndex = _currentIndex + 1;
      // Si llegamos al final, volvemos a la foto 0 (is_primary)
      if (nextIndex >= widget.service.images.length) {
        nextIndex = 0;
      }
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  // Si el usuario toca un botón o desliza con el dedo, pausamos y reiniciamos
  void _onUserInteraction(int newIndex) {
    setState(() {
      _currentIndex = newIndex;
    });
    // Apagamos el timer actual y lo volvemos a encender
    _timer?.cancel();
    if (widget.service.images.length > 1) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); // ¡Importante! Matar el timer al salir de la pantalla
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.service.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.green[800],
        iconTheme: const IconThemeData(color: Colors.white), // Flecha de volver blanca
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- EL CONTENEDOR DEL SLIDE DECK ---
            SizedBox(
              height: 300,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // Las imágenes deslizables
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.service.images.length,
                    onPageChanged: _onUserInteraction, // Avisamos si el usuario desliza
                    itemBuilder: (context, index) {
                      return Image.network(
                        widget.service.images[index].imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      );
                    },
                  ),

                  // Los Indicadores (Puntitos)
                  if (widget.service.images.length > 1)
                    Positioned(
                      bottom: 10,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          widget.service.images.length,
                              (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentIndex == index ? 12 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentIndex == index ? Colors.green[500] : Colors.white.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ),
                    )
                ],
              ),
            ),

            // --- LA INFORMACIÓN DEL PAQUETE ---
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.service.name,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${widget.service.basePrice.toStringAsFixed(0)} COP',
                    style: TextStyle(fontSize: 24, color: Colors.green[800], fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Acerca del recorrido',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.service.description,
                    style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Botón flotante para reservar (Por ahora decorativo)
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange[700],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Reservar Ahora', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}