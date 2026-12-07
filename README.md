# Mira Local

**Descubre. Conoce. Elige.**

Aplicación móvil Android para descubrir emprendimientos locales. Conecta a clientes con emprendedores de su zona: el cliente explora negocios y productos, y el emprendedor administra su negocio desde la misma app. El contacto es directo, sin pedidos ni entregas dentro de la app.

## Funciones principales

**Cliente**
- Explorar emprendimientos por categoría sin necesidad de iniciar sesión (modo invitado).
- Ver el perfil de un negocio con galería, productos, horarios y detalle de cada producto.
- Calificar un emprendimiento de 1 a 5 estrellas (requiere sesión).
- Escanear el código QR de un negocio para llegar directo a su perfil.

**Emprendedor**
- Registrarse y dar de alta su emprendimiento con datos de contacto, horarios y fotografías.
- Administrar productos, su disponibilidad y la especificación de cada uno.
- Generar el código QR de su negocio y ver cuántas veces se escaneó.
- Solicitar la reactivación de un negocio suspendido.

**Administrador**
- Revisar y aprobar emprendimientos nuevos, y suspenderlos con un motivo.
- Administrar categorías y moderar calificaciones.
- Recibir avisos de negocios por aprobar y de solicitudes de reactivación.
- Consultar estadísticas.

## Tecnologías
Flutter y Dart · Provider (estado) · Firebase Authentication · Cloud Firestore · fl_chart · mobile_scanner · qr_flutter · image_picker

## Requisitos
- Flutter SDK 3.x (Dart ^3.5.0)
- Android 7.0 (API 24) o superior
- Un proyecto de Firebase con Authentication (correo y contraseña) y Firestore

**Instalar el APK:** descárgalo desde [itch.io](https://paola-barco.itch.io/mira-local) y permite la instalación de orígenes desconocidos en tu celular.

**Ejecutar el código:**
1. `git clone https://github.com/1225100289pgbs-eng/mira_local.git`
2. `cd mira_local`
3. `flutter pub get`
4. `flutter run`

Para compilar un APK de release hace falta un keystore propio y un archivo `android/key.properties` local, que no se sube al repositorio.

## Estructura del proyecto
- `lib/models` · modelos de datos
- `lib/state` · estado de la app (Provider)
- `lib/screens` · pantallas por rol (auth, client, entrepreneur, admin)
- `lib/widgets` · componentes reutilizables
- `lib/theme` · tema visual
- `test` · pruebas

## Integrantes
- Paola Guadalupe Barco Silviano
- Emily Leilani Guerra Molina






