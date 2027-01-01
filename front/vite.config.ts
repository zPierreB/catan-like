import react from '@vitejs/plugin-react'
import { defineConfig } from 'vitest/config'

// Sends /api/<name>/... to another container, without the /api/<name> prefix.
// The host names are the service names in compose.yaml.
function forward(prefix: string, target: string) {
  return {
    [prefix]: {
      target,
      rewrite: (path: string) => path.slice(prefix.length),
    },
  }
}

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      ...forward('/api/parties', 'http://parties-api:3000'),
      ...forward('/api/classement', 'http://classement-service:3000'),
    },
  },
  test: {
    environment: 'jsdom',
    // Lets Testing Library clean the page between two tests
    globals: true,
  },
})
