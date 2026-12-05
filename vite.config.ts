import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
// base './' lets the built site run from a GitHub Pages sub-path (username.github.io/repo-name/)
// __APP_SHA__ / __APP_TIME__ identify the build for the Updates tab (GITHUB_SHA is set by GitHub Actions).
export default defineConfig({
  base: './',
  plugins: [react()],
  define: { __APP_SHA__: JSON.stringify(process.env.GITHUB_SHA || 'dev'), __APP_TIME__: JSON.stringify(new Date().toISOString()) },
})
