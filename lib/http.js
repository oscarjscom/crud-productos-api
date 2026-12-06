import { ErrorApi } from './servicio.js';

/** Cabeceras CORS: dejan que también la versión web de la app llame a la API. */
export function ponerCors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET,POST,PUT,DELETE,OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
}

/**
 * Envuelve una ruta: pone CORS, responde a OPTIONS, rechaza los métodos que
 * la ruta no tiene y convierte los errores en respuestas JSON.
 * `rutas` es un objeto { GET: fn, POST: fn, ... } y cada fn recibe (req) y
 * devuelve { estado, cuerpo }.
 */
export function manejar(rutas) {
  return async function handler(req, res) {
    ponerCors(res);
    if (req.method === 'OPTIONS') {
      res.statusCode = 204;
      res.end();
      return;
    }
    const accion = rutas[req.method];
    if (!accion) {
      res.setHeader('Allow', Object.keys(rutas).join(', '));
      res.statusCode = 405;
      res.setHeader('Content-Type', 'application/json; charset=utf-8');
      res.end(JSON.stringify({ error: 'Método no permitido' }));
      return;
    }
    try {
      const { estado, cuerpo } = await accion(req);
      res.statusCode = estado;
      if (cuerpo === undefined) {
        res.end();
        return;
      }
      res.setHeader('Content-Type', 'application/json; charset=utf-8');
      res.setHeader('Cache-Control', 'no-store');
      res.end(JSON.stringify(cuerpo));
    } catch (e) {
      const conocido = e instanceof ErrorApi;
      if (!conocido) console.error(e);
      res.statusCode = conocido ? e.estado : 500;
      res.setHeader('Content-Type', 'application/json; charset=utf-8');
      res.end(JSON.stringify({ error: conocido ? e.message : 'Error interno del servidor' }));
    }
  };
}

/** Vercel ya convierte el JSON de la petición en objeto; si llega texto lo intenta. */
export function leerCuerpo(req) {
  const cuerpo = req.body;
  if (typeof cuerpo === 'string') {
    try {
      return JSON.parse(cuerpo);
    } catch {
      throw new ErrorApi(400, 'El cuerpo no es un JSON válido');
    }
  }
  return cuerpo;
}
