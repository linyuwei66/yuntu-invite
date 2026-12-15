import { createRouter, createWebHistory } from 'vue-router'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/',
      name: 'ad',
      component: () => import('@/pages/AdLanding.vue'),
      meta: { title: '云途 · 邀你同行' }
    },
    {
      path: '/r/:code',
      name: 'redirect',
      component: () => import('@/pages/RedirectPage.vue'),
      meta: { title: '云途 · 立即下载' }
    },
    {
      path: '/inviter',
      name: 'inviter',
      component: () => import('@/pages/InviterCenter.vue'),
      meta: { title: '我的邀请中心' }
    },
    {
      path: '/admin',
      name: 'admin',
      component: () => import('@/pages/AdminLogin.vue'),
      meta: { title: '管理后台' }
    },
    {
      path: '/admin/dashboard',
      name: 'admin-dashboard',
      component: () => import('@/pages/AdminDashboard.vue'),
      meta: { title: '运营看板', requiresAdmin: true }
    }
  ],
  scrollBehavior() {
    return { top: 0 }
  }
})

router.afterEach((to) => {
  if (to.meta.title) document.title = to.meta.title as string
})

router.beforeEach((to, from, next) => {
  if (to.meta.requiresAdmin) {
    const token = localStorage.getItem('admin_token')
    if (!token) {
      next({ path: '/admin', query: { redirect: to.fullPath } })
      return
    }
  }
  next()
})

export default router
