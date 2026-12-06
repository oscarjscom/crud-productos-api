import assert from 'node:assert/strict';
import { beforeEach, describe, test } from 'node:test';

import { almacenMemoria } from '../lib/almacen-memoria.js';
import { crearRutas } from '../lib/rutas.js';

/** Simula lo que Vercel le entrega a la función y devuelve la respuesta. */
async function llamar(handler, { method = 'GET', query = {}, body } = {}) {
  const cabeceras = {};
  const res = {
    statusCode: 200,
    texto: '',
    setHeader: (k, v) => (cabeceras[k] = v),
    end(t = '') {
      this.texto = t;
    },
  };
  await handler({ method, query, body }, res);
  return {
    estado: res.statusCode,
    cabeceras,
    json: res.texto ? JSON.parse(res.texto) : undefined,
  };
}

const nuevo = { nombre: 'Audífonos', descripcion: 'Con cancelación de ruido', precio: 199.9, stock: 7 };

describe('API de productos', () => {
  let coleccion;
  let elemento;

  beforeEach(() => {
    ({ coleccion, elemento } = crearRutas(almacenMemoria()));
  });

  test('GET lista los 3 productos de ejemplo, los más nuevos primero', async () => {
    const r = await llamar(coleccion);
    assert.equal(r.estado, 200);
    assert.deepEqual(r.json.map((p) => p.nombre), ['Teclado', 'Mouse', 'Laptop']);
  });

  test('GET ?buscar= filtra por nombre sin importar mayúsculas', async () => {
    const r = await llamar(coleccion, { query: { buscar: 'LAP' } });
    assert.deepEqual(r.json.map((p) => p.nombre), ['Laptop']);
  });

  test('POST crea el producto, responde 201 y le asigna un id nuevo', async () => {
    const r = await llamar(coleccion, { method: 'POST', body: nuevo });
    assert.equal(r.estado, 201);
    assert.equal(r.json.id, 4);
    assert.equal(r.json.nombre, 'Audífonos');
    const lista = await llamar(coleccion);
    assert.equal(lista.json.length, 4);
    assert.equal(lista.json[0].id, 4);
  });

  test('POST con datos inválidos responde 400 y no guarda nada', async () => {
    for (const malo of [
      {},
      { ...nuevo, nombre: '   ' },
      { ...nuevo, precio: 0 },
      { ...nuevo, precio: '10' },
      { ...nuevo, stock: -1 },
      { ...nuevo, stock: 1.5 },
      'texto',
    ]) {
      const r = await llamar(coleccion, { method: 'POST', body: malo });
      assert.equal(r.estado, 400, JSON.stringify(malo));
      assert.ok(r.json.error);
    }
    assert.equal((await llamar(coleccion)).json.length, 3);
  });

  test('POST con un JSON roto en texto responde 400', async () => {
    const r = await llamar(coleccion, { method: 'POST', body: '{roto' });
    assert.equal(r.estado, 400);
  });

  test('GET /:id devuelve un producto y 404 si no existe', async () => {
    const ok = await llamar(elemento, { query: { id: '2' } });
    assert.equal(ok.json.nombre, 'Mouse');
    const no = await llamar(elemento, { query: { id: '99' } });
    assert.equal(no.estado, 404);
    const mal = await llamar(elemento, { query: { id: 'abc' } });
    assert.equal(mal.estado, 400);
  });

  test('PUT cambia solo ese producto', async () => {
    const r = await llamar(elemento, { method: 'PUT', query: { id: '2' }, body: { ...nuevo, nombre: 'Mouse gamer' } });
    assert.equal(r.estado, 200);
    assert.equal(r.json.id, 2);
    const lista = (await llamar(coleccion)).json;
    assert.equal(lista.find((p) => p.id === 2).nombre, 'Mouse gamer');
    assert.equal(lista.find((p) => p.id === 1).nombre, 'Laptop');
  });

  test('PUT a un id que no existe responde 404', async () => {
    const r = await llamar(elemento, { method: 'PUT', query: { id: '99' }, body: nuevo });
    assert.equal(r.estado, 404);
  });

  test('DELETE borra el producto (204) y después da 404', async () => {
    const r = await llamar(elemento, { method: 'DELETE', query: { id: '1' } });
    assert.equal(r.estado, 204);
    assert.equal((await llamar(coleccion)).json.length, 2);
    const otra = await llamar(elemento, { method: 'DELETE', query: { id: '1' } });
    assert.equal(otra.estado, 404);
  });

  test('un id borrado no se vuelve a usar', async () => {
    await llamar(elemento, { method: 'DELETE', query: { id: '3' } });
    const r = await llamar(coleccion, { method: 'POST', body: nuevo });
    assert.equal(r.json.id, 4);
  });

  test('métodos que la ruta no tiene responden 405 y OPTIONS responde 204 con CORS', async () => {
    const r = await llamar(coleccion, { method: 'DELETE' });
    assert.equal(r.estado, 405);
    const o = await llamar(coleccion, { method: 'OPTIONS' });
    assert.equal(o.estado, 204);
    assert.equal(o.cabeceras['Access-Control-Allow-Origin'], '*');
  });
});
