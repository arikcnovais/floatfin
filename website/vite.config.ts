import { copyFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { defineConfig, type Plugin } from 'vite'
import vue from '@vitejs/plugin-vue'
import tailwindcss from '@tailwindcss/vite'

// GitHub Pages serves a project site under /<repository>/, so the base has to
// match. Set BASE_PATH when the site moves to a custom domain, where it is '/'.
// The dev server always runs at '/', so a preview is http://127.0.0.1:5173/.
const base = process.env.BASE_PATH ?? '/floatblue/'

// Pages has no rewrite rule: a request for /floatblue/docs would 404
// before the app loads. Serving index.html as 404.html hands the URL to the
// router instead, which is what makes real paths work on a static host.
function spaFallback(): Plugin {
  const outDir = fileURLToPath(new URL('./dist', import.meta.url))
  return {
    name: 'floatblue-spa-fallback',
    apply: 'build',
    closeBundle() {
      copyFileSync(`${outDir}/index.html`, `${outDir}/404.html`)
    },
  }
}

export default defineConfig(({ command }) => ({
  base: command === 'serve' ? '/' : base,
  plugins: [vue(), tailwindcss(), spaFallback()],
  build: {
    outDir: 'dist',
    emptyOutDir: true,
  },
}))
