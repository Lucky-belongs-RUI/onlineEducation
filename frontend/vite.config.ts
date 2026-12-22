import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { createSvgIconsPlugin } from 'vite-plugin-svg-icons'
import path from 'path'

const resolve = (p: string) => path.resolve(__dirname, p)

export default defineConfig({
  plugins: [
    vue(),
    createSvgIconsPlugin({
      iconDirs: [resolve('src/admin/icons')],
      symbolId: 'icon-[name]'
    })
  ],
  resolve: {
    alias: {
      '@front': resolve('src/front'),
      '@admin': resolve('src/admin')
    }
  },
  server: {
    host: '0.0.0.0',
    port: 8082,
    open: false,
    proxy: {
      '/onlineEducation': {
        target: 'http://localhost:8080',
        changeOrigin: true,
        secure: false
      },
      // 购课智能体（FastAPI，默认 8001），前端统一走 /agent-api 前缀，避免跨域
      '/agent-api': {
        target: 'http://127.0.0.1:8001',
        changeOrigin: true,
        secure: false,
        rewrite: (path) => path.replace(/^\/agent-api/, '')
      }
    }
  },
  build: {
    rollupOptions: {
      input: {
        front: resolve('index.html'),
        admin: resolve('admin.html')
      }
    }
  }
})
