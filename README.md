# 🎄 Invitación Navideña - Novena de Aguinaldos

Una invitación interactiva y animada para la Novena de Aguinaldos, desarrollada con Flutter Web. Incluye animaciones navideñas, videos sin sonido (para que solo se escuche el villancico "El Tamborilero"), y un diseño totalmente responsivo para móviles.

## ✨ Características

- **Tarjeta inicial animada** con efecto "Ábreme" - toque para abrir
- **Villancico "El Tamborilero"** en bucle infinito de fondo
- **Videos reproducidos en silencio** (solo video, sin audio) - se alternan automáticamente
- **Mensaje de invitación completo** con diseño navideño
- **Copos de nieve animados** y luces navideñas en el fondo
- **Diseño 100% responsivo** para móviles (portrait y landscape)
- **PWA ready** - instalable como app en el celular
- **Optimizado para Vercel** con caché inteligente

## 📁 Estructura del Proyecto

```
invitacion_novena/
├── lib/
│   └── main.dart              # Código principal de la app
├── web/
│   ├── index.html             # HTML de entrada optimizado
│   ├── manifest.json          # PWA Manifest
│   └── favicon.svg            # Favicon navideño
├── assets/
│   ├── audio/
│   │   └── el_tamborilero.mp3 # Villancico (AGREGAR TU ARCHIVO)
│   └── images/                # Imágenes e iconos
├── videos/
│   ├── video_1.mp4            # Video 1 (SIN SONIDO)
│   └── video_2.mp4            # Video 2 (SIN SONIDO)
├── pubspec.yaml               # Dependencias Flutter
├── vercel.json                # Configuración Vercel
└── README.md                  # Este archivo
```

## 🚀 Configuración Rápida

### 1. Requisitos Previos

- **Flutter SDK** ≥ 3.16.0
- **Dart** ≥ 3.2.0
- **Git** para despliegue
- Cuenta en **Vercel** (gratis)

```bash
# Verificar instalación
flutter --version
dart --version
```

### 2. Agregar tus Archivos Multimedia

**IMPORTANTE:** Coloca tus archivos en las carpetas correspondientes:

```bash
# Audio - El villancico "El Tamborilero"
# Debe llamarse exactamente: el_tamborilero.mp3
cp tu_cancion.mp3 assets/audio/el_tamborilero.mp3

# Videos - Ya tienes video_1.mp4 y video_2.mp4 en la carpeta videos/
# La app los reproduce SIN SONIDO automáticamente
```

### 3. Instalar Dependencias y Probar Localmente

```bash
# Obtener dependencias
flutter pub get

# Ejecutar en Chrome (modo desarrollo)
flutter run -d chrome --web-port 3000

# O compilar para producción
flutter build web --release
```

### 4. Probar Build de Producción Localmente

```bash
# Servir el build localmente
cd build/web
python3 -m http.server 8080
# Abre http://localhost:8080
```

## 🌐 Despliegue en Vercel

### Opción A: Vercel CLI (Recomendado)

```bash
# Instalar Vercel CLI
npm i -g vercel

# Login
vercel login

# Desplegar desde la raíz del proyecto
vercel --prod
```

### Opción B: GitHub + Vercel Dashboard

1. **Sube a GitHub:**
   ```bash
   git init
   git add .
   git commit -m "Initial commit: Novena invitación navideña"
   git branch -M main
   git remote add origin https://github.com/DeividJulian/novena_invitacion.git
   git push -u origin main
   ```

2. **En Vercel Dashboard:**
   - Ve a [vercel.com/new](https://vercel.com/new)
   - Importa tu repositorio `DeividJulian/novena_invitacion`
   - Vercel detectará automáticamente que es Flutter Web
   - Click **Deploy**

### Opción C: GitHub Actions (CI/CD Automático)

El archivo `.github/workflows/deploy.yml` se encarga de todo automáticamente en cada push a `main`.

## 🎵 Notas Importantes sobre Audio/Video

### Audio (El Tamborilero)
- Formato: **MP3** (recomendado) u OGG
- Nombre exacto: `el_tamborilero.mp3`
- Ubicación: `assets/audio/el_tamborilero.mp3`
- Se reproduce en **bucle infinito** hasta que el usuario cierre la app
- Botón de mute/unmute en la esquina superior derecha

### Videos
- Formato: **MP4** (H.264)
- Ubicación: `videos/video_1.mp4`, `videos/video_2.mp4`, etc.
- **Se reproducen SIN SONIDO** (volume = 0.0)
- Se alternan con botón "Siguiente Video"
- Loop infinito cada video

## 📱 Optimización Móvil

La app está diseñada **mobile-first**:

- Touch-friendly (botones grandes, 48px mínimo)
- Viewport optimizado (no zoom, no scroll horizontal)
- Orientación portrait y landscape soportada
- PWA installable (botón "Instalar" en Chrome/Edge)
- Service Worker para cache offline
- Preload de assets críticos

## 🎨 Personalización

### Cambiar Colores Navideños
En `lib/main.dart`, busca `ColorScheme.fromSeed`:
```dart
seedColor: const Color(0xFFC62828), // Rojo navideño principal
```

### Agregar Más Videos
1. Agrega `video_3.mp4` a la carpeta `videos/`
2. En `main.dart`, añade al `_inicializarVideos()`:
```dart
_videoController3 = VideoPlayerController.asset('videos/video_3.mp4')
  ..initialize().then((_) {
    _videoController3.setLooping(true);
    _videoController3.setVolume(0.0);
  });
_videoControllers = [_videoController1, _videoController2, _videoController3];
```

### Cambiar Mensaje
Edita el método `_buildContenidoMensaje()` en `main.dart`

## 🐛 Solución de Problemas

| Problema | Solución |
|----------|----------|
| Audio no suena en móvil | Requiere interacción del usuario (tap en tarjeta inicial) |
| Videos no cargan | Verifica que estén en `videos/` y declarados en `pubspec.yaml` |
| Build falla en Vercel | Revisa logs: `vercel logs <deployment-url>` |
| Fuentes no cargan | `flutter clean && flutter pub get` |

## 📄 Licencia

Proyecto familiar para la Novena de Aguinaldos 2024. Libre uso personal.

## 👨‍👩‍👧‍👦 Créditos

Desarrollado con ❤️ por **Deivid** para la familia
- Nallely, Deivid y Norvey (anfitriones)
- Abuelita Marina (casa anfitriona)

---

**¡Que la Navidad los llene de alegría y unión familiar! 🎄❤️**