import axios from 'axios'

// 直接调后端公网 API (Sealos 跨集群反代会被防火墙挡)
// 后端已配 CORS: allowedOriginPatterns("*") + allowCredentials(true)
// TODO: 以后后端重建域名会变，这里更新一下即可
const api = axios.create({
  baseURL: 'https://yzeljhzsyfvz.sealoshzh.site/api',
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
