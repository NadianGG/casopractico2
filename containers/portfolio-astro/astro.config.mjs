// astro.config.mjs
import { defineConfig } from 'astro/config';

export default defineConfig({
  // Salida completamente estática (necesaria para servir con Nginx)
  output: 'static',

  // Base URL (dejar '/' para servir desde la raíz del dominio)
  base: '/',

  // Directorio de salida (por defecto es 'dist', no hace falta cambiarlo)
  outDir: './dist',
});
