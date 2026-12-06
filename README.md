# CRUD de productos con API REST (Flutter)

Laboratorio S15-S16. App para **Android** hecha con Flutter que registra, lista, edita y elimina productos **a través de una API REST propia**, publicada en Vercel. Los datos no se guardan en el celular: viven en la nube y la app los pide por internet.

El repositorio tiene dos partes:

| Carpeta | Qué es |
|---|---|
| [`api/`](api) y [`lib/`](lib) | La API REST (Node.js en funciones de Vercel) |
| [`app/`](app) | La app Flutter que la consume |

API publicada: <https://crud-productos-api.vercel.app/api/productos>

## Capturas

Capturas de la app llamando a la API publicada: lista, formulario con validación, crear, editar, eliminar y buscar.

| Lista | Nuevo | Validación | Formulario lleno | Creado |
|:---:|:---:|:---:|:---:|:---:|
| <img src="capturas/01_lista.png" width="150" alt="Lista"> | <img src="capturas/02_nuevo.png" width="150" alt="Nuevo"> | <img src="capturas/03_validacion.png" width="150" alt="Validación"> | <img src="capturas/04_formulario_lleno.png" width="150" alt="Formulario lleno"> | <img src="capturas/05_creado.png" width="150" alt="Producto creado"> |

| Editar | Actualizado | Eliminar | Eliminado | Buscar |
|:---:|:---:|:---:|:---:|:---:|
| <img src="capturas/06_editar.png" width="150" alt="Editar"> | <img src="capturas/07_actualizado.png" width="150" alt="Actualizado"> | <img src="capturas/08_eliminar.png" width="150" alt="Confirmar eliminar"> | <img src="capturas/09_eliminado.png" width="150" alt="Eliminado"> | <img src="capturas/10_buscar.png" width="150" alt="Buscar"> |

## Cómo funciona

```
App Flutter  ──HTTP + JSON──▶  API en Vercel  ──▶  archivo JSON en Vercel Blob
(app/lib/datos/api_productos.dart)   (api/productos/*)      (lib/almacen-blob.js)
```

## Operaciones del CRUD

| Operación | Método HTTP | Ruta | Respuesta |
|---|---|---|---|
| **Create** | `POST` | `/api/productos` | `201` con el producto y su id |
| **Read** (lista) | `GET` | `/api/productos?buscar=texto` | `200` con la lista (más nuevos primero) |
| **Read** (uno) | `GET` | `/api/productos/{id}` | `200` con el producto, o `404` |
| **Update** | `PUT` | `/api/productos/{id}` | `200` con el producto actualizado, o `404` |
| **Delete** | `DELETE` | `/api/productos/{id}` | `204` sin cuerpo, o `404` |

Los datos inválidos responden `400` con `{"error": "mensaje"}`.

Ejemplo de producto (el mismo JSON se envía y se recibe):

```json
{ "id": 1, "nombre": "Laptop", "descripcion": "Laptop de 15 pulgadas, 16 GB de RAM", "precio": 3500, "stock": 10 }
```

Reglas de validación (`lib/servicio.js`): nombre obligatorio (máx. 80), precio mayor que 0, stock entero entre 0 y 999999, descripción de hasta 300 caracteres.

Probar la API desde la terminal:

```bash
curl https://crud-productos-api.vercel.app/api/productos
curl -X POST https://crud-productos-api.vercel.app/api/productos \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Monitor","descripcion":"24 pulgadas","precio":800,"stock":8}'
curl -X PUT https://crud-productos-api.vercel.app/api/productos/4 \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Monitor","descripcion":"27 pulgadas","precio":950,"stock":8}'
curl -X DELETE https://crud-productos-api.vercel.app/api/productos/4
```

## Cómo se guardan los datos

Vercel apaga las funciones cuando nadie las usa, por eso no se puede guardar nada en memoria. Los productos se guardan como un archivo JSON en **Vercel Blob**. Cada cambio crea un archivo nuevo (`estado/<hora>.json`) y borra el anterior: si se sobrescribiera el mismo archivo, la caché de Blob devolvería la lista vieja durante un minuto.

## La app

- Pantalla de lista con resumen del inventario, buscador y etiqueta de stock.
- Formulario con validación para crear y editar.
- Confirmación antes de eliminar.
- Si no hay internet muestra el error con un botón **Reintentar**.
- Diseño con tarjetas de vidrio, tipografía Poppins e ícono propio.

La dirección de la API está en `app/lib/datos/api_productos.dart` y se puede cambiar al compilar:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
```

## Cómo ejecutarlo

### App (celular Android o emulador, con internet)

```bash
cd app
flutter pub get
flutter run
```

Para generar el instalador:

```bash
flutter build apk --release
```

El archivo queda en `app/build/app/outputs/flutter-apk/app-release.apk`.

### API (publicarla en Vercel)

```bash
npm install
vercel link
vercel blob create-store productos-datos --access public
vercel deploy --prod
```

## Pruebas

```bash
npm test            # API: 11 pruebas (rutas, validación y códigos HTTP)
cd app && flutter test   # App: 15 pruebas (cliente HTTP y pantallas)
```

## Estructura

```
.
├── api/
│   ├── index.js                  # GET /api (indica que la API está viva)
│   └── productos/
│       ├── index.js              # GET lista y POST crear
│       └── [id].js               # GET uno, PUT actualizar y DELETE eliminar
├── lib/
│   ├── servicio.js               # Lógica del CRUD y validaciones
│   ├── rutas.js                  # Une cada ruta con el servicio
│   ├── http.js                   # CORS, errores y métodos no permitidos
│   ├── almacen-blob.js           # Guarda los datos en Vercel Blob
│   └── almacen-memoria.js        # Almacén en memoria para las pruebas
├── test/api.test.js
└── app/
    ├── lib/
    │   ├── main.dart             # App, tema y rutas
    │   ├── modelos/producto.dart # Producto <-> JSON
    │   ├── datos/api_productos.dart  # Cliente HTTP: las 4 operaciones
    │   ├── pantallas/            # Lista y formulario
    │   ├── widgets/              # Encabezado, fondo, vidrio, tarjeta y botón
    │   └── tema/ y utils/
    ├── assets/                   # Imágenes y fuente Poppins
    └── test/widget_test.dart
```

## Créditos

- Tipografía [Poppins](https://fonts.google.com/specimen/Poppins), bajo la licencia SIL Open Font License.
