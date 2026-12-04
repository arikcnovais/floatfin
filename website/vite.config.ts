import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import tailwindcss from '@tailwindcss/vite'

// GitHub Pages serves a project site under /<repository>/, so the base has to
// match. Set BASE_PATH when the site moves to a custom domain, where it is '/'.
const base = process.env.BASE_PATH ?? '/floatblue/'

export default defineConfig({
  base,
  plugins: [vue(), tailwindcss()],
  build: {
    outDir: 'dist',
    emptyOutDir: true,
  },
})
