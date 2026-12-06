// Lógica del CRUD. No sabe nada de HTTP ni de dónde se guardan los datos:
// recibe un "almacén" con dos funciones, leer() y guardar(estado).

export class ErrorApi extends Error {
  constructor(estado, mensaje) {
    super(mensaje);
    this.estado = estado;
  }
}

/** Productos con los que empieza la API la primera vez. */
export function estadoInicial() {
  return {
    siguienteId: 4,
    productos: [
      { id: 1, nombre: 'Laptop', descripcion: 'Laptop de 15 pulgadas, 16 GB de RAM', precio: 3500, stock: 10 },
      { id: 2, nombre: 'Mouse', descripcion: 'Mouse inalámbrico ergonómico', precio: 50, stock: 25 },
      { id: 3, nombre: 'Teclado', descripcion: 'Teclado mecánico en español', precio: 120, stock: 15 },
    ],
  };
}

/** Revisa lo que manda el cliente y devuelve el producto limpio, o lanza 400. */
export function validar(cuerpo) {
  if (cuerpo === null || typeof cuerpo !== 'object' || Array.isArray(cuerpo)) {
    throw new ErrorApi(400, 'El cuerpo debe ser un objeto JSON');
  }
  const nombre = typeof cuerpo.nombre === 'string' ? cuerpo.nombre.trim() : '';
  if (nombre === '' || nombre.length > 80) {
    throw new ErrorApi(400, 'El nombre es obligatorio (máximo 80 caracteres)');
  }
  const descripcion = cuerpo.descripcion === undefined || cuerpo.descripcion === null ? '' : cuerpo.descripcion;
  if (typeof descripcion !== 'string' || descripcion.length > 300) {
    throw new ErrorApi(400, 'La descripción debe ser texto (máximo 300 caracteres)');
  }
  const precio = cuerpo.precio;
  if (typeof precio !== 'number' || !Number.isFinite(precio) || precio <= 0) {
    throw new ErrorApi(400, 'El precio debe ser un número mayor que 0');
  }
  const stock = cuerpo.stock;
  if (!Number.isInteger(stock) || stock < 0 || stock > 999999) {
    throw new ErrorApi(400, 'El stock debe ser un entero entre 0 y 999999');
  }
  return { nombre, descripcion: descripcion.trim(), precio, stock };
}

function entenderId(texto) {
  const id = Number(texto);
  if (!Number.isInteger(id) || id <= 0) throw new ErrorApi(400, 'El id debe ser un entero positivo');
  return id;
}

export function crearServicio(almacen) {
  return {
    /** R: lista (los más nuevos primero). Con "buscar" filtra por nombre. */
    async listar(buscar = '') {
      const { productos } = await almacen.leer();
      const texto = String(buscar).trim().toLowerCase();
      return productos
        .filter((p) => p.nombre.toLowerCase().includes(texto))
        .sort((a, b) => b.id - a.id);
    },

    /** R: un solo producto. */
    async obtener(idTexto) {
      const id = entenderId(idTexto);
      const { productos } = await almacen.leer();
      const producto = productos.find((p) => p.id === id);
      if (!producto) throw new ErrorApi(404, 'Producto no encontrado');
      return producto;
    },

    /** C: crea un producto y le asigna el id. */
    async crear(cuerpo) {
      const datos = validar(cuerpo);
      const estado = await almacen.leer();
      const producto = { id: estado.siguienteId, ...datos };
      estado.productos.push(producto);
      estado.siguienteId += 1;
      await almacen.guardar(estado);
      return producto;
    },

    /** U: reemplaza los datos de un producto. */
    async actualizar(idTexto, cuerpo) {
      const id = entenderId(idTexto);
      const datos = validar(cuerpo);
      const estado = await almacen.leer();
      const posicion = estado.productos.findIndex((p) => p.id === id);
      if (posicion === -1) throw new ErrorApi(404, 'Producto no encontrado');
      estado.productos[posicion] = { id, ...datos };
      await almacen.guardar(estado);
      return estado.productos[posicion];
    },

    /** D: borra un producto. */
    async eliminar(idTexto) {
      const id = entenderId(idTexto);
      const estado = await almacen.leer();
      const antes = estado.productos.length;
      estado.productos = estado.productos.filter((p) => p.id !== id);
      if (estado.productos.length === antes) throw new ErrorApi(404, 'Producto no encontrado');
      await almacen.guardar(estado);
    },
  };
}
