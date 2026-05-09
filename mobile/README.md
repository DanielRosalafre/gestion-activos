# Gestion Activos Mobile

Cliente movil Flutter para el sistema de gestion de activos corporativos.

## Requisitos

- Flutter SDK instalado.
- Backend Java ejecutandose en el puerto `8080`.

## Ejecutar

Desde esta carpeta:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api
```

Para iOS Simulator puedes usar:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:8080/api
```

Si esta carpeta fue creada antes de instalar Flutter, genera las carpetas nativas con:

```bash
flutter create --platforms=android,ios .
```
