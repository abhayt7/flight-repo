import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',
    setupFiles: './src/test/setup.js',
    coverage: {
      provider: 'v8',
      reporter: ['text', 'lcov'],
      reportsDirectory: './coverage',
      include: [
        'src/Components/Footer.jsx',
        'src/Components/Authenticate.jsx',
        'src/Redux-config/UserSlice.js',
      ],
      exclude: ['src/**/*.test.{js,jsx}', 'src/test/**'],
    },
  },
})
