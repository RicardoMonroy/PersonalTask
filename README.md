# Personal Task - Time Tracker

![Personal Task Logo](assets/icons/logo.png)

**Personal Task** es una aplicación de seguimiento de tiempo diseñada para ayudarte a entender mejor en qué inviertes tu tiempo. Organiza tus actividades por categorías (Pillars), registra el tiempo dedicado a cada tarea y obtén reportes detallados de tu productividad.

## 🎯 Características Principales

### ✅ Gestión de Categorías (Pillars)
- Crea categorías personalizadas para organizar tus actividades
- Asigna colores e íconos únicos a cada categoría
- Edita y elimina categorías según tus necesidades

### ⏱️ Timer Inteligente
- Inicia, pausa y detén el timer para cualquier tarea
- Visualización en tiempo real del tiempo transcurrido
- Modo Focus con interfaz minimalista para concentración máxima

### 📊 Reportes y Analytics
- **Enfoque Diario**: Visualiza tus horas trabajadas por día
- **Distribución por Categoría**: Gráfico de pastel mostrando dónde inviertes tu tiempo
- **Detalle por Track**: Lista detallada de tiempo por tarea y categoría
- **Filtros de Tiempo**: Semana, Mes o Año

### 📝 Gestión de Tareas
- Crea tareas asociadas a categorías
- Sistema de subtareas (checklist) para proyectos complejos
- Historial de tareas recientes para acceso rápido

### 💾 Almacenamiento Local
- Todos tus datos se guardan localmente en tu dispositivo
- **Privacidad total**: Tus datos nunca salen de tu computadora
- Base de datos SQLite para rendimiento óptimo

## 🖥️ Plataformas Soportadas

- ✅ **Windows** (7, 10, 11)
- ✅ **Linux** (Ubuntu, Fedora, Arch, etc.)
- ✅ **macOS** (10.14+)
- ⚠️ **Web** (Funcionalidad limitada - sin persistencia de datos)

## 📥 Descarga

Descarga la última versión desde [GitHub Releases](https://github.com/RicardoMonroy/PersonalTask/releases).

### Instalación por Plataforma

#### Windows
1. Descarga `PersonalTask-Windows.zip`
2. Extrae el archivo ZIP
3. Ejecuta `personal_task.exe`

> **Nota**: Windows SmartScreen puede mostrar una advertencia porque la aplicación no está firmada digitalmente. Haz clic en "Más información" y luego en "Ejecutar de todas formas". Soy un desarrollador independiente y la aplicación es segura.

#### macOS
1. Descarga `PersonalTask-macOS.zip`
2. Extrae el archivo ZIP
3. Arrastra `Personal Task.app` a tu carpeta Aplicaciones
4. Si macOS bloquea la app, ve a **Preferencias del Sistema > Seguridad y Privacidad** y permite la aplicación

> **Nota**: La app no está notarizada por Apple. Estoy trabajando en obtener la certificación oficial.

#### Linux

**Opción 1: Ejecución Simple**
1. Descarga `PersonalTask-Linux.tar.gz`
2. Extrae el archivo: `tar -xzf PersonalTask-Linux.tar.gz`
3. Ejecuta: `./personal_task`

**Opción 2: Instalación en el Sistema**

Para instalar la aplicación en `/opt` y hacerla accesible desde cualquier lugar:

```bash
# 1. Extrae el archivo
tar -xzf PersonalTask-Linux.tar.gz

# 2. Mueve a /opt (requiere sudo)
sudo mkdir -p /opt/personal-task
sudo mv personal_task lib data /opt/personal-task/

# 3. Crea un enlace simbólico en /usr/local/bin
sudo ln -s /opt/personal-task/personal_task /usr/local/bin/personal-task

# 4. Crea un archivo .desktop para el menú de aplicaciones
sudo tee /usr/share/applications/personal-task.desktop > /dev/null <<EOF
[Desktop Entry]
Name=Personal Task
Comment=Time Tracker Application
Exec=/opt/personal-task/personal_task
Icon=/opt/personal-task/data/flutter_assets/assets/icons/logo.png
Terminal=false
Type=Application
Categories=Utility;Office;
EOF

# 5. Actualiza la base de datos de aplicaciones
sudo update-desktop-database
```

Ahora puedes ejecutar la aplicación desde:
- Terminal: `personal-task`
- Menú de aplicaciones: Busca "Personal Task"

**Para desinstalar:**
```bash
sudo rm /usr/local/bin/personal-task
sudo rm /usr/share/applications/personal-task.desktop
sudo rm -rf /opt/personal-task
sudo update-desktop-database
```

## 🛠️ Desarrollo

### Requisitos Previos

- [Flutter](https://flutter.dev/docs/get-started/install) (3.0 o superior)
- Dart SDK (incluido con Flutter)
- Para desarrollo en desktop:
  - **Windows**: Visual Studio 2022 con "Desktop development with C++"
  - **Linux**: `sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev`
  - **macOS**: Xcode

### Configuración del Proyecto

1. **Clona el repositorio**
   ```bash
   git clone https://github.com/RicardoMonroy/PersonalTask.git
   cd PersonalTask
   ```

2. **Instala las dependencias**
   ```bash
   flutter pub get
   ```

3. **Ejecuta la aplicación**
   
   Para Linux:
   ```bash
   flutter run -d linux
   ```
   
   Para Windows:
   ```bash
   flutter run -d windows
   ```
   
   Para macOS:
   ```bash
   flutter run -d macos
   ```
   
   Para Web (funcionalidad limitada):
   ```bash
   flutter run -d chrome
   ```

### Estructura del Proyecto

```
lib/
├── core/                    # Utilidades y configuración
├── data/                    # Capa de datos
│   ├── datasources/        # Fuentes de datos (SQLite)
│   └── repositories_impl/  # Implementaciones de repositorios
├── domain/                  # Lógica de negocio
│   ├── entities/           # Entidades del dominio
│   └── repositories/       # Interfaces de repositorios
└── presentation/            # UI y estado
    ├── app/                # Configuración de la app
    ├── screens/            # Pantallas principales
    └── state/              # Gestión de estado (Riverpod)
```

### Compilar para Producción

#### Windows
```bash
flutter build windows --release
```
El ejecutable estará en: `build/windows/runner/Release/`

#### Linux
```bash
flutter build linux --release
```
El bundle estará en: `build/linux/x64/release/bundle/`

#### macOS
```bash
flutter build macos --release
```
La app estará en: `build/macos/Build/Products/Release/`

## 🧪 Testing

```bash
# Ejecutar todos los tests
flutter test

# Ejecutar con cobertura
flutter test --coverage
```

## 📦 Tecnologías Utilizadas

- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **Base de Datos**: SQLite (sqflite_common_ffi para desktop)
- **Gráficos**: fl_chart
- **Iconos**: Material Icons + Google Fonts (Inter)

## 🗺️ Roadmap

- [x] Gestión de categorías y tareas
- [x] Timer con modo Focus
- [x] Reportes y analytics
- [x] Subtareas (checklist)
- [ ] Exportar reportes (PDF, CSV)
- [ ] Temas personalizables
- [ ] Sincronización en la nube (opcional)
- [ ] Aplicaciones móviles (Android/iOS)

## 🤝 Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

**Ricardo Monroy**

- Email: [rmonroy.developer@gmail.com](mailto:rmonroy.developer@gmail.com)
- PayPal: [Invítame un café](https://paypal.me/rmonroyrodriguez)

## 💖 Apoyo

Si encuentras útil esta aplicación, considera hacer una donación para apoyar el desarrollo continuo:

[![PayPal](https://img.shields.io/badge/PayPal-Donate-blue.svg)](https://paypal.me/rmonroyrodriguez)

---

**Personal Task** es software libre y gratuito. Las donaciones son voluntarias pero muy apreciadas. ❤️
