import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NovenaInvitacionApp());
}

class NovenaInvitacionApp extends StatelessWidget {
  const NovenaInvitacionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invitación Novena de Aguinaldos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828), // Rojo navideño
          brightness: Brightness.light,
        ),
        fontFamily: 'Georgia',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Georgia',
      ),
      themeMode: ThemeMode.system,
      home: const InvitacionScreen(),
    );
  }
}

class InvitacionScreen extends StatefulWidget {
  const InvitacionScreen({super.key});

  @override
  State<InvitacionScreen> createState() => _InvitacionScreenState();
}

class _InvitacionScreenState extends State<InvitacionScreen>
    with TickerProviderStateMixin {
  // Estados de la app
  bool _mostrarTarjetaInicial = true;
  bool _mostrarInvitacion = false;
  bool _videosInicializados = false;

  // Controladores de video
  late VideoPlayerController _videoController1;
  late VideoPlayerController _videoController2;
  int _videoActual = 0;
  late List<VideoPlayerController> _videoControllers;

  // Audio
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _audioIniciado = false;

  // Animaciones
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _inicializarAnimaciones();
    _inicializarVideos();
    _iniciarAudioNavideno();
  }

  void _inicializarAnimaciones() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  Future<void> _inicializarVideos() async {
    _videoController1 = VideoPlayerController.asset('videos/video_1.mp4')
      ..initialize().then((_) {
        _videoController1.setLooping(true);
        _videoController1.setVolume(0.0); // Sin sonido
        _videoController1.play();
      });

    _videoController2 = VideoPlayerController.asset('videos/video_2.mp4')
      ..initialize().then((_) {
        _videoController2.setLooping(true);
        _videoController2.setVolume(0.0); // Sin sonido
      });

    _videoControllers = [_videoController1, _videoController2];

    setState(() {
      _videosInicializados = true;
    });
  }

  Future<void> _iniciarAudioNavideno() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('audio/el_tamborilero.mp3'));
      _audioIniciado = true;
    } catch (e) {
      debugPrint('Error al cargar audio: $e');
    }
  }

  void _abrirTarjeta() {
    setState(() {
      _mostrarTarjetaInicial = false;
    });
    // Pequeño delay para la transición
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _mostrarInvitacion = true;
        });
      }
    });
  }

  void _siguienteVideo() {
    if (_videoControllers.length > 1) {
      setState(() {
        _videoControllers[_videoActual].pause();
        _videoActual = (_videoActual + 1) % _videoControllers.length;
        _videoControllers[_videoActual].play();
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    _shakeController.dispose();
    _videoController1.dispose();
    _videoController2.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo navideño animado
          _buildFondoNavideno(size),

          // Contenido principal
          if (_mostrarTarjetaInicial)
            _buildTarjetaInicial(size, isLandscape)
          else if (_mostrarInvitacion)
            _buildInvitacionCompleta(size, isLandscape),

          // Botón de mute/unmute para el audio
          _buildBotonAudio(),
        ],
      ),
    );
  }

  Widget _buildFondoNavideno(Size size) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1B5E20), // Verde oscuro navideño
            Color(0xFF2E7D32),
            Color(0xFF388E3C),
            Color(0xFF1B5E20),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Copos de nieve animados
          ...List.generate(20, (index) => _CoposDeNieve(index: index)),
          // Luces navideñas en la parte superior
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _LucesNavidenas(),
          ),
        ],
      ),
    );
  }

  Widget _buildTarjetaInicial(Size size, bool isLandscape) {
    final tarjetaWidth = isLandscape ? size.width * 0.6 : size.width * 0.9;
    final tarjetaHeight = isLandscape ? size.height * 0.8 : size.height * 0.6;

    return Center(
      child: GestureDetector(
        onTap: _abrirTarjeta,
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulseController, _floatController]),
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatController.value * 15 - 7.5),
              child: Transform.scale(
                scale: 0.95 + _pulseController.value * 0.05,
                child: Container(
                  width: tarjetaWidth,
                  height: tarjetaHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFFF5F5F5),
                        Color(0xFFFFEBEE),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.green.withOpacity(0.2),
                        blurRadius: 40,
                        spreadRadius: 10,
                        offset: const Offset(0, 20),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFFC62828).withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        // Patrón decorativo de fondo
                        _buildPatronNavideno(),
                        // Contenido de la tarjeta
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Estrella animada
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, child) {
                                  return Transform.rotate(
                                    angle: _pulseController.value * 0.1,
                                    child: const Icon(
                                      Icons.star_rounded,
                                      size: 80,
                                      color: Color(0xFFC62828),
                                    ),
                                  ).animate().shimmer(duration: 2000.ms);
                                },
                              ),
                              const SizedBox(height: 24),
                              // Texto "Ábreme"
                              Text(
                                'Ábreme',
                                style: TextStyle(
                                  fontSize: isLandscape ? 36 : 42,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFC62828),
                                  fontFamily: 'Georgia',
                                  shadows: [
                                    Shadow(
                                      color: Colors.red.withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3),
                              const SizedBox(height: 12),
                              // Texto decorativo
                              Text(
                                '🎄 Novena de Aguinaldos 🎄',
                                style: TextStyle(
                                  fontSize: isLandscape ? 18 : 22,
                                  color: const Color(0xFF2E7D32),
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Georgia',
                                ),
                              ).animate().fadeIn(duration: 1000.ms, delay: 200.ms),
                              const SizedBox(height: 24),
                              // Indicador de toque
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, child) {
                                  return Opacity(
                                    opacity: 0.5 + _pulseController.value * 0.5,
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.touch_app_rounded,
                                          size: 32,
                                          color: const Color(0xFFC62828),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Toca para abrir',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.grey[600],
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        // Cinta decorativa superior
                        Positioned(
                          top: -20,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC62828),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Text(
                                '🎁 INVITACIÓN ESPECIAL 🎁',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPatronNavideno() {
    return CustomPaint(
      painter: _NavidadPatternPainter(),
      size: Size.infinite,
    );
  }

  Widget _buildInvitacionCompleta(Size size, bool isLandscape) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Header con título
            _buildHeaderNavideno(isLandscape),

            // Video actual
            if (_videosInicializados) _buildVideoSection(size, isLandscape),

            // Mensaje de invitación (placeholder - se actualizará)
            _buildMensajeInvitacion(isLandscape),

            // Botón para cambiar video
            if (_videoControllers.length > 1) _buildBotonCambiarVideo(),

            // Footer decorativo
            _buildFooterNavideno(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderNavideno(bool isLandscape) {
    return Container(
      padding: EdgeInsets.all(isLandscape ? 16 : 24),
      child: Column(
        children: [
          // Estrella giratoria
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _floatController.value * 0.05,
                child: const Icon(
                  Icons.star_rounded,
                  size: 50,
                  color: Colors.amber,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Novena de Aguinaldos',
            style: TextStyle(
              fontSize: isLandscape ? 28 : 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Georgia',
              shadows: [
                Shadow(
                  color: Colors.red.withOpacity(0.5),
                  blurRadius: 15,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.3),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFC62828).withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber, width: 2),
            ),
            child: const Text(
              '🎄 Celebramos Juntos 🎄',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ).animate().fadeIn(duration: 1000.ms, delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildVideoSection(Size size, bool isLandscape) {
    final videoHeight = isLandscape ? size.height * 0.35 : size.height * 0.3;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: isLandscape ? 24 : 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.amber.withOpacity(0.5), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            alignment: Alignment.center,
            children: [
              VideoPlayer(_videoControllers[_videoActual]),
              // Indicador de video actual
              Positioned(
                bottom: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Video ${_videoActual + 1} de ${_videoControllers.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2);
  }

  Widget _buildMensajeInvitacion(bool isLandscape) {
    return Container(
      margin: EdgeInsets.all(isLandscape ? 24 : 16),
      padding: EdgeInsets.all(isLandscape ? 24 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC62828).withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
        border: Border.all(
          color: const Color(0xFFC62828).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Icono decorativo superior
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFC62828).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_note_rounded,
              size: 40,
              color: Color(0xFFC62828),
            ),
          ).animate().scale(duration: 600.ms, delay: 400.ms),
          const SizedBox(height: 20),

          // Título del mensaje
          Text(
            '¡Estás Invitado! 🎅',
            style: TextStyle(
              fontSize: isLandscape ? 24 : 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1B5E20),
              fontFamily: 'Georgia',
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 600.ms, delay: 500.ms).slideY(begin: 0.2),

          const SizedBox(height: 16),

          // Divider decorativo
          Row(
            children: [
              Expanded(child: Divider(color: Colors.red[200], thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.ac_unit, color: Colors.red[300], size: 20),
              ),
              Expanded(child: Divider(color: Colors.red[200], thickness: 1)),
            ],
          ),

          const SizedBox(height: 20),

          // CONTENIDO DEL MENSAJE - AQUÍ PONDRÉ TU MENSAJE CUANDO ME LO DES
          _buildContenidoMensaje(isLandscape),

          const SizedBox(height: 20),

          // Divider inferior
          Row(
            children: [
              Expanded(child: Divider(color: Colors.red[200], thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.star, color: Colors.amber[300], size: 20),
              ),
              Expanded(child: Divider(color: Colors.red[200], thickness: 1)),
            ],
          ),

          const SizedBox(height: 16),

          // Fecha y detalles
          _buildDetallesEvento(isLandscape),
        ],
      ),
    );
  }

  Widget _buildContenidoMensaje(bool isLandscape) {
    return Column(
      children: [
        // Encabezado decorativo
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFC62828), Color(0xFFEF5350)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC62828).withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'QUERIDA FAMILIA',
                style: TextStyle(
                  fontSize: isLandscape ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Georgia',
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.favorite, color: Colors.white, size: 20),
            ],
          ),
        ).animate().fadeIn(duration: 600.ms, delay: 600.ms).slideY(begin: 0.2),
        
        const SizedBox(height: 20),

        // Mensaje principal
        _buildParrafo(
          'Reciban un abrazo lleno de cariño.',
          isLandscape,
          delay: 700,
          centrado: true,
          especial: true,
        ),
        
        const SizedBox(height: 16),

        _buildParrafo(
          'Con mucha alegría, queremos invitarlos a compartir con nosotros la celebración de la Novena de Navidad, día 8, que tendremos el día de mañana, 23 de diciembre.',
          isLandscape,
          delay: 800,
        ),

        const SizedBox(height: 16),

        _buildParrafo(
          'De parte de Nallely, Deivid y Norvey, queremos prepararles una noche muy bonita, especial y llena de alegría, donde podamos reunirnos como familia, compartir, orar, cantar y disfrutar juntos de esta hermosa tradición navideña. 🥰🙏',
          isLandscape,
          delay: 900,
        ),

        const SizedBox(height: 16),

        // Caja destacada para sorpresas
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber[300]!, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.card_giftcard_rounded, color: Colors.amber, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '🎁 Tendremos muchas sorpresas, premios y concursos para que todos podamos participar y pasar un momento inolvidable.',
                  style: TextStyle(
                    fontSize: isLandscape ? 15 : 16,
                    color: Colors.grey[850],
                    height: 1.5,
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 800.ms, delay: 1000.ms).slideX(begin: 0.2),

        const SizedBox(height: 16),

        _buildParrafo(
          'Lo más importante es contar con la presencia de cada uno de ustedes, porque la Navidad es mucho más bonita cuando la compartimos en familia.',
          isLandscape,
          delay: 1100,
          centrado: true,
          negrita: true,
        ),

        const SizedBox(height: 16),

        _buildParrafo(
          'Los esperamos con los brazos abiertos y el corazón dispuesto para vivir una noche maravillosa ❤️',
          isLandscape,
          delay: 1200,
          centrado: true,
        ),

        const SizedBox(height: 20),

        // Frase decorativa final
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1B5E20).withOpacity(0.1),
                const Color(0xFF2E7D32).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFC62828).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFFC62828), size: 22),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  '🎄 Una familia unida es el mejor regalo de Navidad 🎄',
                  style: TextStyle(
                    fontSize: isLandscape ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1B5E20),
                    fontFamily: 'Georgia',
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.star_rounded, color: Color(0xFFC62828), size: 22),
            ],
          ),
        ).animate().fadeIn(duration: 800.ms, delay: 1300.ms).scale(begin: const Offset(0.9, 0.9)),

        const SizedBox(height: 24),

        // Firmas
        _buildFirmas(isLandscape),

        const SizedBox(height: 16),

        // Detalles del evento en tarjetas
        _buildInfoEvento(isLandscape),
      ],
    );
  }

  Widget _buildParrafo(
    String texto,
    bool isLandscape, {
    int delay = 0,
    bool centrado = false,
    bool negrita = false,
    bool especial = false,
  }) {
    return Text(
      texto,
      style: TextStyle(
        fontSize: isLandscape ? 15 : 17,
        color: especial ? const Color(0xFFC62828) : (negrita ? Colors.grey[900] : Colors.grey[800]),
        height: 1.6,
        fontFamily: 'Georgia',
        fontWeight: negrita ? FontWeight.w600 : FontWeight.normal,
        fontStyle: especial ? FontStyle.italic : FontStyle.normal,
      ),
      textAlign: centrado ? TextAlign.center : TextAlign.justify,
    ).animate().fadeIn(duration: 700.ms, delay: Duration(milliseconds: delay)).slideY(begin: 0.2);
  }

  Widget _buildFirmas(bool isLandscape) {
    return Column(
      children: [
        // Divider decorativo
        Row(
          children: [
            Expanded(child: Divider(color: Colors.red[200]!, thickness: 1, endIndent: 16)),
            Icon(Icons.favorite, color: Colors.red[300], size: 24),
            Expanded(child: Divider(color: Colors.red[200]!, thickness: 1, indent: 16)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Con mucho cariño,',
          style: TextStyle(
            fontSize: isLandscape ? 15 : 16,
            color: Colors.grey[700],
            fontFamily: 'Georgia',
            fontStyle: FontStyle.italic,
          ),
        ).animate().fadeIn(duration: 600.ms, delay: 1400.ms),
        const SizedBox(height: 8),
        Text(
          'Invita\nNallely, Deivid y Norvey',
          style: TextStyle(
            fontSize: isLandscape ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFC62828),
            fontFamily: 'Georgia',
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(duration: 600.ms, delay: 1500.ms).slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildInfoEvento(bool isLandscape) {
    return Column(
      children: [
        // Divider decorativo
        Row(
          children: [
            Expanded(child: Divider(color: Colors.green[200]!, thickness: 1, endIndent: 16)),
            Icon(Icons.event_rounded, color: Colors.green[300], size: 24),
            Expanded(child: Divider(color: Colors.green[200]!, thickness: 1, indent: 16)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '📍 DETALLES DEL ENCUENTRO',
          style: TextStyle(
            fontSize: isLandscape ? 14 : 15,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1B5E20),
            fontFamily: 'Georgia',
            letterSpacing: 1.2,
          ),
        ).animate().fadeIn(duration: 600.ms, delay: 1600.ms),
        const SizedBox(height: 16),
        
        _buildInfoCard(
          icon: Icons.calendar_today_rounded,
          iconColor: Colors.red,
          titulo: 'Día',
          valor: 'Mañana Miércoles 23 de Diciembre',
          isLandscape: isLandscape,
          delay: 1700,
        ),
        _buildInfoCard(
          icon: Icons.location_on_rounded,
          iconColor: Colors.blue,
          titulo: 'Lugar',
          valor: 'Casa de Abuelita Marina',
          isLandscape: isLandscape,
          delay: 1800,
        ),
        _buildInfoCard(
          icon: Icons.access_time_rounded,
          iconColor: Colors.orange,
          titulo: 'Hora',
          valor: '7:30 PM',
          isLandscape: isLandscape,
          delay: 1900,
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String titulo,
    required String valor,
    required bool isLandscape,
    required int delay,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: iconColor.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: iconColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: isLandscape ? 12 : 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Georgia',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: isLandscape ? 15 : 16,
                    color: Colors.grey[900],
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Georgia',
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: iconColor.withOpacity(0.5), size: 24),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: Duration(milliseconds: delay)).slideX(begin: -0.2);
  }

  Widget _buildDetallesEvento(bool isLandscape) {
    return Column(
      children: [
        _buildDetalleItem(Icons.calendar_today_rounded, 'Día', 'Miércoles 23 de Diciembre', isLandscape),
        _buildDetalleItem(Icons.access_time_rounded, 'Hora', '7:30 PM', isLandscape),
        _buildDetalleItem(Icons.location_on_rounded, 'Lugar', 'Casa de Abuelita Marina', isLandscape),
        _buildDetalleItem(Icons.celebration_rounded, 'Vestimenta', 'Ropa navideña 🎄', isLandscape),
      ],
    );
  }

  Widget _buildDetalleItem(IconData icon, String titulo, String valor, bool isLandscape) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFC62828).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFC62828), size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: TextStyle(
                  fontSize: isLandscape ? 13 : 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                valor,
                style: TextStyle(
                  fontSize: isLandscape ? 15 : 16,
                  color: Colors.grey[850],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2);
  }

  Widget _buildBotonCambiarVideo() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ElevatedButton.icon(
        onPressed: _siguienteVideo,
        icon: const Icon(Icons.skip_next_rounded, size: 24),
        label: const Text(
          'Siguiente Video',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC62828),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 8,
          shadowColor: Colors.red.withOpacity(0.4),
        ),
      ).animate().scale(duration: 600.ms, delay: 1000.ms),
    );
  }

  Widget _buildFooterNavideno() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            '🎵 Sonando: El Tamborilero 🎵',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFooterIcon(Icons.music_note, Colors.amber),
              const SizedBox(width: 16),
              _buildFooterIcon(Icons.christmas_tree, Colors.green[300]!),
              const SizedBox(width: 16),
              _buildFooterIcon(Icons.favorite, Colors.red[300]!),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Hecho con ❤️ para la familia',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterIcon(IconData icon, Color color) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + _floatController.value * 0.1,
          child: Icon(icon, color: color, size: 24),
        );
      },
    );
  }

  Widget _buildBotonAudio() {
    return Positioned(
      top: 50,
      right: 16,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return IconButton(
            onPressed: () async {
              if (_audioIniciado) {
                await _audioPlayer.pause();
                _audioIniciado = false;
              } else {
                await _audioPlayer.resume();
                _audioIniciado = true;
              }
              setState(() {});
            },
            icon: Icon(
              _audioIniciado ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: Colors.white,
              size: 28,
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.red.withOpacity(0.8),
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(12),
            ),
          ).animate().scale(duration: 600.ms);
        },
      ),
    );
  }
}

// ============================================
// WIDGETS AUXILIARES PARA EFECTOS NAVIDEÑOS
// ============================================

class _CoposDeNieve extends StatefulWidget {
  final int index;
  const _CoposDeNieve({required this.index});

  @override
  State<_CoposDeNieve> createState() => _CoposDeNieveState();
}

class _CoposDeNieveState extends State<_CoposDeNieve>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late double _startX;
  late double _startY;
  late double _size;
  late double _speed;
  late double _opacity;

  @override
  void initState() {
    super.initState();
    final random = DateTime.now().millisecondsSinceEpoch + widget.index * 1000;
    _startX = (random % 100) / 100.0;
    _startY = -0.1;
    _size = 8 + (random % 15);
    _speed = 15 + (random % 20);
    _opacity = 0.3 + (random % 7) / 10.0;

    _controller = AnimationController(
      duration: Duration(seconds: _speed.toInt()),
      vsync: this,
    )..repeat();

    // Posición inicial aleatoria
    Future.delayed(Duration(milliseconds: random % 3000), () {
      if (mounted) _controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * _startX,
          top: MediaQuery.of(context).size.height * (_startY + _controller.value * 1.1),
          child: Opacity(
            opacity: _opacity * (1 - _controller.value * 0.5),
            child: Transform.rotate(
              angle: _controller.value * 2 * 3.14159,
              child: Icon(
                Icons.ac_unit,
                size: _size,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LucesNavidenas extends StatefulWidget {
  @override
  State<_LucesNavidenas> createState() => _LucesNavidenasState();
}

class _LucesNavidenasState extends State<_LucesNavidenas>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          height: 60,
          child: CustomPaint(
            painter: _LucesPainter(animation: _controller.value),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _LucesPainter extends CustomPainter {
  final double animation;
  _LucesPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeWidth = 3;
    final cablePaint = Paint()
      ..color = Colors.green[800]!
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Cable principal
    final path = Path();
    path.moveTo(0, size.height * 0.3);
    for (double x = 0; x <= size.width; x += 20) {
      path.lineTo(x, size.height * 0.3 + sin(x * 0.02 + animation * 6) * 3);
    }
    canvas.drawPath(path, cablePaint);

    // Luces
    const colors = [
      Colors.red,
      Colors.yellow,
      Colors.blue,
      Colors.green,
      Colors.pink,
      Colors.orange,
    ];

    for (int i = 0; i < size.width / 40; i++) {
      final x = i * 40 + 20;
      final y = size.height * 0.3 + sin(x * 0.02 + animation * 6) * 3;
      final colorIndex = (i + animation * 3).floor() % colors.length;

      paint.color = colors[colorIndex].withOpacity(0.8 + animation * 0.2);
      canvas.drawCircle(Offset(x, y), 6, paint);

      // Brillo
      paint.color = colors[colorIndex].withOpacity(0.4);
      canvas.drawCircle(Offset(x, y), 12, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _NavidadPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red.withOpacity(0.03)
      ..style = PaintingStyle.fill;

    final paintGreen = Paint()
      ..color = Colors.green.withOpacity(0.02)
      ..style = PaintingStyle.fill;

    // Patrón de copos de nieve sutiles
    for (double y = -50; y < size.height + 50; y += 100) {
      for (double x = -50; x < size.width + 50; x += 100) {
        _drawSnowflake(canvas, x, y, 15, paint);
        _drawSnowflake(canvas, x + 50, y + 50, 10, paintGreen);
      }
    }
  }

  void _drawSnowflake(Canvas canvas, double x, double y, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * 3.14159 / 4;
      final x1 = x + cos(angle) * size * 0.3;
      final y1 = y + sin(angle) * size * 0.3;
      final x2 = x + cos(angle) * size;
      final y2 = y + sin(angle) * size;
      path.moveTo(x1, y1);
      path.lineTo(x2, y2);
    }
    canvas.drawPath(path, paint..strokeWidth = 1..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}