import { defineConfig } from 'vite';
export default defineConfig({
  build: { rollupOptions: { output: { manualChunks: { moonrend: ['./web/moonrend-v1.mjs'] } } } },
  server: { fs: { strict: true } },
});
