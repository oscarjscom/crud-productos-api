import { crearServicio } from './servicio.js';
import { leerCuerpo, manejar } from './http.js';

/** Arma las dos rutas (/productos y /productos/:id) sobre un almacén. */
export function crearRutas(almacen) {
  const servicio = crearServicio(almacen);

  const coleccion = manejar({
    GET: async (req) => ({ estado: 200, cuerpo: await servicio.listar(req.query?.buscar ?? '') }),
    POST: async (req) => ({ estado: 201, cuerpo: await servicio.crear(leerCuerpo(req)) }),
  });

  const elemento = manejar({
    GET: async (req) => ({ estado: 200, cuerpo: await servicio.obtener(req.query?.id) }),
    PUT: async (req) => ({ estado: 200, cuerpo: await servicio.actualizar(req.query?.id, leerCuerpo(req)) }),
    DELETE: async (req) => {
      await servicio.eliminar(req.query?.id);
      return { estado: 204 };
    },
  });

  return { coleccion, elemento };
}
