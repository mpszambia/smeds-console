import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import path from 'node:path';

// The console runs at the server root on WildFly 39 (http://localhost).
// The React pages are served from /app/ inside smeds-console.war.
const WILDFLY = process.env.SMEDS_WILDFLY_URL ?? 'http://localhost';

export default defineConfig({
  base: '/app/',
  plugins: [react()],
  resolve: {
    alias: { '@': path.resolve(import.meta.dirname, 'src') },
  },
  server: {
    port: 5173,
    // Same host as WildFly, so the console's sign-in cookie is shared in development.
    // Everything outside /app/ goes to WildFly: the console API, legacy pages and their
    // scripts, styles and images (/dhtmlx, /javascript, /css, /images, ...).
    proxy: {
      '^/(?!app(/|$)).*': { target: WILDFLY, changeOrigin: false },
    },
  },
  build: {
    outDir: 'dist',
    emptyOutDir: true,
    sourcemap: true,
    chunkSizeWarningLimit: 1200,
  },
});
