import { ponerCors } from '../lib/http.js';

// GET /api -> indica que la API está viva y qué rutas tiene.
export default function handler(req, res) {
  ponerCors(res);
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.end(
    JSON.stringify({
      api: 'CRUD de productos',
      rutas: [
        'GET /api/productos?buscar=texto',
        'POST /api/productos',
        'GET /api/productos/:id',
        'PUT /api/productos/:id',
        'DELETE /api/productos/:id',
      ],
    }),
  );
}
