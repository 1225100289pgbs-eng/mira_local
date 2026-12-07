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

## Instalación y uso
**Instalar el APK:** descárgalo desde ENLACE_DE_ITCH_IO y permite la instalación de orígenes desconocidos en tu celular.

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
- (agrega aquí a los demás integrantes del equipo)

## Capturas de pantalla




























































□ Dashboard Usuario 2 (ej. emprendedor).
<img width="383" height="1223" alt="image" src="https://github.com/user-attachments/assets/cf49a6c6-7179-4f60-987e-8ccf44a3e2ad" />

















































































































































□ Dashboard Usuario 3 (ej. cliente).
<img width="738" height="1600" alt="image" src="https://github.com/user-attachments/assets/a78a1ddc-4f3b-4513-b064-f5a090938926" />




























□ Dashboard Usuario 4 (ej. Operador/Invitado).
<img width="738" height="1600" alt="image" src="https://github.com/user-attachments/assets/fc073f77-2794-4e36-b1fa-ab3c736552e0" />














4. Listas (2 capturas)
□ Lista principal con datos dinámicos.
<img width="738" height="1600" alt="image" src="https://github.com/user-attachments/assets/713bf054-385e-41c9-ae6a-c8179c16610f" />















□ Lista secundaria o de detalle.
<img width="293" height="1126" alt="image" src="https://github.com/user-attachments/assets/6754acb9-0028-4ef9-812c-34ec5eb8cd0e" />














































□ (Recomendado) Captura de estado vacío ("No hay elementos").
<img width="827" height="1600" alt="image" src="https://github.com/user-attachments/assets/fd49bd21-88da-4820-8062-b8ea6613acbb" />

















5. Formularios específicos del dominio (1–3 capturas según tu app)
□ Al menos un formulario por rol que use el usuario correspondiente.
Formulario de registro de cuenta y selección de rol.
<img width="1153" height="2086" alt="image" src="https://github.com/user-attachments/assets/ed610826-05d2-4841-a315-ada1af1c4f69" />
























Formulario de registro de emprendimiento: información general y datos de contacto, horarios de atención y fotografías
<img width="306" height="1012" alt="image" src="https://github.com/user-attachments/assets/45a73dbe-9ab8-4329-96cd-a79399550ab7" />
































Formulario para agregar productos y configurar su disponibilidad.
<img width="998" height="2270" alt="image" src="https://github.com/user-attachments/assets/1353abcf-70aa-44e9-8c63-9b01256ee23a" />


























Formulario de calificación de un emprendimiento.
<img width="1080" height="955" alt="image" src="https://github.com/user-attachments/assets/eab75895-5260-4015-aabb-1671f4149c7e" />






















Formulario de suspensión de emprendimiento con validación de campo obligatorio.
<img width="693" height="1600" alt="image" src="https://github.com/user-attachments/assets/b6dc430c-82b2-4357-8c4e-f6c2bc08c8fc" />









6. Evidencia funcional (2 capturas)
□ Foto del equipo/dispositivo con la app corriendo.
<img width="877" height="1610" alt="image" src="https://github.com/user-attachments/assets/412dcb36-a8a4-4a01-b3ab-8185f3518b60" />


























□ Captura de navegación (flujo login → dashboard → lista → formulario).

Inicio de sesión (Login).

<img width="812" height="1600" alt="image" src="https://github.com/user-attachments/assets/b8380376-0080-437c-885a-8e3e1b3fb888" />









Pantalla principal de Mira Local.

<img width="738" height="1600" alt="image" src="https://github.com/user-attachments/assets/bc2a5858-f5b3-4aa0-8222-c9f1a2ca2640" />










Lista de emprendimientos o detalle de un negocio.
<img width="293" height="1128" alt="image" src="https://github.com/user-attachments/assets/06967037-4225-4a9d-827b-014b8c856188" />














Formulario para calificar un emprendimiento.

<img width="1080" height="955" alt="image" src="https://github.com/user-attachments/assets/377a9912-03c4-48cf-ad39-db7a8203f050" />
