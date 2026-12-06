import { del, list, put } from '@vercel/blob';
import { estadoInicial } from './servicio.js';

const CARPETA = 'estado/';

/**
 * Guarda los productos como archivos JSON en Vercel Blob.
 * Vercel apaga las funciones cuando no hay visitas, así que no se puede
 * guardar nada en memoria: los archivos son lo que mantiene los datos.
 *
 * Cada vez que se guarda se crea un archivo NUEVO (estado/<hora>.json) y se
 * borran los anteriores. Así nunca se lee una copia vieja: la CDN de Blob
 * guarda cada dirección en caché y si se sobrescribiera el mismo archivo,
 * después de crear un producto la lista tardaría hasta un minuto en cambiar.
 */
export function almacenBlob() {
  async function archivos() {
    const { blobs } = await list({ prefix: CARPETA, limit: 1000 });
    return blobs.sort((a, b) => (a.pathname < b.pathname ? 1 : -1)); // el más nuevo primero
  }

  return {
    async leer() {
      const [ultimo] = await archivos();
      if (!ultimo) {
        const inicial = estadoInicial();
        await this.guardar(inicial);
        return inicial;
      }
      const respuesta = await fetch(ultimo.url);
      if (!respuesta.ok) throw new Error(`No se pudo leer el archivo (${respuesta.status})`);
      return respuesta.json();
    },

    async guardar(estado) {
      const nombre = `${CARPETA}${String(Date.now()).padStart(15, '0')}.json`;
      await put(nombre, JSON.stringify(estado), {
        access: 'public',
        addRandomSuffix: false,
        contentType: 'application/json',
      });
      const viejos = (await archivos()).filter((b) => b.pathname !== nombre);
      if (viejos.length > 0) await del(viejos.map((b) => b.url));
    },
  };
}
