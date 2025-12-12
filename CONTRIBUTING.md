# Contribuir a Personal Task

¡Gracias por tu interés en contribuir a Personal Task! 🎉

## Código de Conducta

Este proyecto se adhiere a un código de conducta. Al participar, se espera que mantengas este código. Por favor reporta comportamientos inaceptables a rmonroy.developer@gmail.com.

## ¿Cómo puedo contribuir?

### Reportar Bugs

Si encuentras un bug, por favor crea un issue con:

- **Título descriptivo**
- **Pasos para reproducir** el problema
- **Comportamiento esperado** vs **comportamiento actual**
- **Screenshots** si aplica
- **Información del sistema** (OS, versión de la app)

### Sugerir Mejoras

Las sugerencias de nuevas características son bienvenidas. Crea un issue con:

- **Descripción clara** de la funcionalidad
- **Casos de uso** específicos
- **Mockups o ejemplos** si es posible

### Pull Requests

1. **Fork** el repositorio
2. **Crea una rama** desde `main`:
   ```bash
   git checkout -b feature/mi-nueva-caracteristica
   ```
3. **Haz tus cambios** siguiendo las guías de estilo
4. **Escribe tests** si aplica
5. **Commit** con mensajes descriptivos:
   ```bash
   git commit -m "feat: añade exportación de reportes a PDF"
   ```
6. **Push** a tu fork:
   ```bash
   git push origin feature/mi-nueva-caracteristica
   ```
7. **Abre un Pull Request** en GitHub

## Guías de Estilo

### Código Dart/Flutter

- Usa `flutter analyze` antes de hacer commit
- Sigue las [Effective Dart Guidelines](https://dart.dev/guides/language/effective-dart)
- Usa nombres descriptivos para variables y funciones
- Comenta código complejo

### Mensajes de Commit

Usa [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` Nueva característica
- `fix:` Corrección de bug
- `docs:` Cambios en documentación
- `style:` Formato, punto y coma faltantes, etc.
- `refactor:` Refactorización de código
- `test:` Añadir tests
- `chore:` Mantenimiento

Ejemplo:
```
feat: añade modo oscuro personalizable

- Implementa selector de tema en configuración
- Guarda preferencia en base de datos local
- Actualiza todos los widgets para soportar tema oscuro
```

## Configuración de Desarrollo

Ver [README.md](README.md#desarrollo) para instrucciones de configuración.

## Preguntas

Si tienes preguntas, puedes:

- Abrir un issue con la etiqueta `question`
- Enviar un email a rmonroy.developer@gmail.com

¡Gracias por contribuir! 🚀
