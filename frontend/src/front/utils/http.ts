import axios, { type AxiosRequestConfig } from 'axios'

const instance = axios.create({
  baseURL: '/onlineEducation',
  timeout: 30000
})

instance.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('frontToken')
    if (token) config.headers['Token'] = token
    return config
  },
  (error) => Promise.reject(error)
)

let expiredNotified = false

instance.interceptors.response.use(
  (response) => {
    const data = response.data
    if (data && (data.code === 401 || data.code === 403)) {
      // 登录态失效：只清理凭证类字段，其余本地信息保留，
      // 由页面决定是否跳转，避免公开页面（首页推荐、课程列表等）被强制跳走
      const hadToken = !!localStorage.getItem('frontToken')
      localStorage.removeItem('frontToken')
      localStorage.removeItem('frontUserid')
      localStorage.removeItem('frontSessionTable')
      localStorage.removeItem('frontRole')
      localStorage.removeItem('frontHeadportrait')
      if (hadToken && !expiredNotified) {
        expiredNotified = true
        window.dispatchEvent(new CustomEvent('front:token-expired'))
        setTimeout(() => {
          expiredNotified = false
        }, 3000)
      }
    }
    return response
  },
  (error) => Promise.reject(error)
)

/**
 * 统一请求实例
 * 必须导出 axios 实例本身：页面里全部使用 http.get / http.post
 */
export default instance

export type { AxiosRequestConfig }
