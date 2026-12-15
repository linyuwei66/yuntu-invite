import axios from 'axios'

// ===== 运行时读取后端 API 地址 =====
// 由 Docker entrypoint.sh 启动时生成 /config.js → 挂到 window.__API_BASE_URL__
// Sealos 前端应用设环境变量 API_BASE_URL, 后端换域名 Redeploy 即可
// 开发模式 (npm run dev) 没有 config.js, fallback 到空字符串 (走 vite proxy)
declare global { interface Window { __API_BASE_URL__?: string } }
const API_BASE_URL = (window.__API_BASE_URL__ || '').replace(/\/$/, '')

const api = axios.create({
  baseURL: API_BASE_URL || '/api',  // 生产用 config.js 的值, 开发用 vite proxy
  timeout: 15000
})

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('admin_token')
  if (token) {
    config.headers['Authorization'] = `Bearer ${token}`
  }
  return config
})

api.interceptors.response.use(
  (res) => {
    const data = res.data
    if (data.code === 200) return data.data
    if (data.code === 401) {
      localStorage.removeItem('admin_token')
      if (window.location.pathname.startsWith('/admin')) {
        window.location.href = '/admin'
      }
    }
    return Promise.reject(new Error(data.msg || '请求失败'))
  },
  (err) => Promise.reject(err)
)

async function req(method: string, url: string, config?: any): Promise<any> {
  return (api as any).request({ method, url, ...config })
}

// ============ 邀请人端 ============
export const inviterApi = {
  login: (phone: string): Promise<any> => req('post', '/inviter/login', { data: { phone } }),
  center: (phone: string): Promise<any> => req('get', '/inviter/center', { params: { phone } }),
  records: (phone: string): Promise<any> => req('get', '/inviter/records', { params: { phone } })
}

// ============ 公开接口 ============
export const publicApi = {
  preRegister: (inviteCode: string, inviteePhone: string): Promise<any> =>
    req('post', '/public/pre-register', { data: { inviteCode, inviteePhone } }),
  inviteCodeInfo: (code: string): Promise<any> => req('get', `/public/invite-code/${code}`)
}

// ============ 管理端 ============
export const adminApi = {
  login: (username: string, password: string): Promise<any> =>
    req('post', '/admin/auth/login', { data: { username, password } }),
  dashboard: (): Promise<any> => req('get', '/admin/dashboard'),
  records: (params: any): Promise<any> => req('get', '/admin/records', { params }),
  inviters: (params: any): Promise<any> => req('get', '/admin/inviters', { params }),
  settlements: (): Promise<any> => req('get', '/admin/settlements'),
  settlementDetail: (id: number): Promise<any> => req('get', `/admin/settlements/${id}`),
  executeSettlement: (): Promise<any> => req('post', '/admin/settlements/execute'),
  markPaid: (id: number, operator: string): Promise<any> =>
    req('post', `/admin/settlements/${id}/mark-paid`, { data: { operator } })
}
