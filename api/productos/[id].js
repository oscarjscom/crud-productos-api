import { almacenBlob } from '../../lib/almacen-blob.js';
import { crearRutas } from '../../lib/rutas.js';

// GET    /api/productos/:id -> un producto
// PUT    /api/productos/:id -> actualiza
// DELETE /api/productos/:id -> elimina
export default crearRutas(almacenBlob()).elemento;
