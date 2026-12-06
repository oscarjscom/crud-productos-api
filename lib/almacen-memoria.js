import { estadoInicial } from './servicio.js';

/** Almacén en memoria: sirve para las pruebas y para correr la API en la PC. */
export function almacenMemoria() {
  let estado = estadoInicial();
  return {
    async leer() {
      return structuredClone(estado);
    },
    async guardar(nuevo) {
      estado = structuredClone(nuevo);
    },
  };
}
