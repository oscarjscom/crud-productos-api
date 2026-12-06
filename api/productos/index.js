import { almacenBlob } from '../../lib/almacen-blob.js';
import { crearRutas } from '../../lib/rutas.js';

// GET  /api/productos?buscar=texto  -> lista
// POST /api/productos               -> crea
export default crearRutas(almacenBlob()).coleccion;
