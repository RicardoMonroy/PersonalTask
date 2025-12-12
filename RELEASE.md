# Guía de Lanzamiento MVP

Esta guía te ayudará a crear tu primera versión (release) usando GitHub Actions.

## Prerrequisitos

1. **Repositorio en GitHub**: Asegúrate de que tu código esté en un repositorio de GitHub
2. **Permisos**: El repositorio debe tener habilitadas las GitHub Actions (por defecto está habilitado)

## Pasos para Crear un Release

### 1. Asegúrate de que todo esté commiteado

```bash
git status  # Verifica que no haya cambios sin commitear
git add .
git commit -m "Preparando release v1.0.0"
git push origin main
```

### 2. Crea y sube un tag

El workflow se activa automáticamente cuando subes un tag que empiece con `v`:

```bash
# Crea el tag localmente
git tag v1.0.0

# Sube el tag a GitHub
git push origin v1.0.0
```

### 3. Monitorea el proceso

1. Ve a tu repositorio en GitHub
2. Haz clic en la pestaña **Actions**
3. Verás el workflow "Build and Release" ejecutándose
4. Espera a que todos los jobs (Windows, macOS, Linux) terminen (puede tomar 15-30 minutos)

### 4. Descarga los binarios

Una vez completado:

1. Ve a la pestaña **Releases** en GitHub
2. Verás tu release `v1.0.0` con los archivos:
   - `PersonalTask-Windows.zip`
   - `PersonalTask-macOS.zip`
   - `PersonalTask-Linux.tar.gz`

## Versionado Semántico

Usa [Semantic Versioning](https://semver.org/):

- `v1.0.0` - Primera versión estable
- `v1.0.1` - Corrección de bugs
- `v1.1.0` - Nuevas características (sin romper compatibilidad)
- `v2.0.0` - Cambios que rompen compatibilidad

## Actualizar la Versión en el Código

Antes de crear un nuevo tag, actualiza la versión en `pubspec.yaml`:

```yaml
version: 1.0.0+1  # Cambia esto según tu nueva versión
```

El formato es: `MAJOR.MINOR.PATCH+BUILD_NUMBER`

## Troubleshooting

### El workflow falla

1. Ve a **Actions** y haz clic en el workflow fallido
2. Revisa los logs para ver qué salió mal
3. Corrige el error, haz commit y push
4. Borra el tag y créalo de nuevo:
   ```bash
   git tag -d v1.0.0
   git push origin :refs/tags/v1.0.0
   git tag v1.0.0
   git push origin v1.0.0
   ```

### Quiero probar sin crear un release público

Puedes modificar temporalmente el workflow para que se ejecute en push a main:

```yaml
on:
  push:
    branches:
      - main  # Añade esto temporalmente
```

Luego revierte el cambio antes del release final.

## Próximos Pasos

### Cuando tengas presupuesto:

1. **Apple Developer Account** ($99/año):
   - Firma y notariza la app de macOS
   - Elimina la advertencia de Gatekeeper

2. **Code Signing Certificate** para Windows ($80-400/año):
   - Firma el ejecutable de Windows
   - Elimina la advertencia de SmartScreen

### Mejoras al Workflow:

1. **AppImage para Linux**: Crea un ejecutable único
2. **Instaladores**: Usa Inno Setup (Windows) o create-dmg (macOS)
3. **Auto-update**: Implementa actualizaciones automáticas

## Recursos

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Flutter Build Documentation](https://docs.flutter.dev/deployment/linux)
- [Code Signing for Windows](https://docs.microsoft.com/en-us/windows/win32/seccrypto/cryptography-tools)
- [Notarizing macOS Apps](https://developer.apple.com/documentation/security/notarizing_macos_software_before_distribution)
