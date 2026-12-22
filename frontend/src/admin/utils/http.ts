import axios, { type AxiosInstance } from 'axios'
import router from '@admin/router'
import storage from '@admin/utils/storage'

const http: AxiosInstance = axios.create({
  timeout: 1000 * 86400,
  withCredentials: true,
  baseURL: '/onlineEducation',
  headers: {
    'Content-Type': 'application/json; charset=utf-8'
  }
})

// 请求拦截：带上 Token
http.interceptors.request.use(
  (config) => {
    config.headers['Token'] = storage.get('Token')
    return config
  },
  (error) => Promise.reject(error)
)

// 响应拦截：401 跳登录
http.interceptors.response.use(
  (response) => {
    if (response.data && response.data.code === 401) {
      router.push({ name: 'login' })
    }
    return response
  },
  (error) => Promise.reject(error)
)

export default http
