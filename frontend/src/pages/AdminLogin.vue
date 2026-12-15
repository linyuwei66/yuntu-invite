<script setup lang="ts">
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { adminApi } from '@/api'
import { Lock, User, LogIn, Loader2, AlertCircle, Plane } from 'lucide-vue-next'

const router = useRouter()
const route = useRoute()
const username = ref('admin')
const password = ref('')
const submitting = ref(false)
const errorMsg = ref('')

async function login() {
  if (!username.value || !password.value) {
    errorMsg.value = '请输入用户名和密码'
    return
  }
  errorMsg.value = ''
  submitting.value = true
  try {
    const data = await adminApi.login(username.value, password.value) as any
    localStorage.setItem('admin_token', data.token)
    const redirect = (route.query.redirect as string) || '/admin/dashboard'
    router.push(redirect)
  } catch (e: any) {
    errorMsg.value = e.message || '登录失败'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="min-h-screen bg-gradient-to-br from-slate-900 via-brand-900 to-slate-900 flex items-center justify-center p-5 relative overflow-hidden">
    <div class="absolute inset-0 overflow-hidden pointer-events-none">
      <div class="absolute top-10 right-10 w-80 h-80 bg-brand-500/20 rounded-full blur-3xl animate-float" />
      <div class="absolute bottom-10 left-10 w-96 h-96 bg-cyan-500/15 rounded-full blur-3xl animate-float" style="animation-delay: 2s" />
    </div>

    <div class="relative z-10 w-full max-w-md">
      <div class="text-center mb-8 animate-fade-in-up">
        <div class="w-16 h-16 rounded-2xl bg-brand-gradient flex items-center justify-center mx-auto mb-4 shadow-xl">
          <Plane class="w-8 h-8 text-white" />
        </div>
        <h1 class="text-2xl font-bold text-white mb-1">云途拉新系统</h1>
        <p class="text-white/60 text-sm">运营管理后台</p>
      </div>

      <div class="bg-white/5 backdrop-blur-xl border border-white/10 rounded-3xl p-6 animate-fade-in-up" style="animation-delay: 0.1s">
        <div class="space-y-4">
          <div>
            <label class="text-sm text-white/70 font-medium mb-1.5 block">用户名</label>
            <div class="relative">
              <User class="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-white/40" />
              <input
                v-model="username"
                type="text"
                placeholder="请输入用户名"
                class="w-full pl-10 pr-4 py-3 rounded-xl bg-white/10 border border-white/15 text-white placeholder-white/40 focus:border-brand-400 focus:bg-white/15 outline-none transition"
                @keyup.enter="login"
              />
            </div>
          </div>
          <div>
            <label class="text-sm text-white/70 font-medium mb-1.5 block">密码</label>
            <div class="relative">
              <Lock class="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-white/40" />
              <input
                v-model="password"
                type="password"
                placeholder="请输入密码"
                class="w-full pl-10 pr-4 py-3 rounded-xl bg-white/10 border border-white/15 text-white placeholder-white/40 focus:border-brand-400 focus:bg-white/15 outline-none transition"
                @keyup.enter="login"
              />
            </div>
          </div>
        </div>

        <p v-if="errorMsg" class="mt-3 text-red-400 text-xs flex items-center gap-1.5">
          <AlertCircle class="w-3.5 h-3.5" /> {{ errorMsg }}
        </p>

        <button
          @click="login"
          :disabled="submitting"
          class="w-full mt-6 py-3.5 rounded-xl bg-brand-gradient hover:opacity-90 text-white font-semibold flex items-center justify-center gap-2 disabled:opacity-60 transition shadow-lg shadow-brand-600/30"
        >
          <Loader2 v-if="submitting" class="w-5 h-5 animate-spin" />
          <LogIn v-else class="w-5 h-5" />
          {{ submitting ? '登录中...' : '登 录' }}
        </button>

        <p class="mt-5 text-center text-xs text-white/40">
          默认账号 admin / admin123 （请及时修改）
        </p>
      </div>
    </div>
  </div>
</template>
