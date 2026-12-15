<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { publicApi } from '@/api'
import { Plane, Download, Smartphone, CheckCircle, AlertCircle, Gift, Loader2, ArrowLeft } from 'lucide-vue-next'

const route = useRoute()
const router = useRouter()
const inviteCode = computed(() => route.params.code as string)

const loading = ref(true)
const codeValid = ref(false)
const nickname = ref('')
const avatarUrl = ref('')
const preRegistered = ref(false)
const preRegPhone = ref('')
const phoneInput = ref('')
const submitting = ref(false)
const submitted = ref(false)
const errorMsg = ref('')

// UA 检测
const device = computed(() => {
  const ua = navigator.userAgent.toLowerCase()
  if (/iphone|ipad|ipod/.test(ua)) return 'ios'
  if (/android/.test(ua)) return 'android'
  return 'other'
})

const iosStoreUrl = 'https://apps.apple.com/app/idXXXXXX' // TODO: 替换实际链接
const androidStoreUrl = 'https://play.google.com/store/apps/details?id=com.yuntu.app' // TODO: 替换实际链接
const androidAltUrl = 'https://yuntu.com/download.apk' // 备用下载

async function loadInviteInfo() {
  try {
    const info = await publicApi.inviteCodeInfo(inviteCode.value) as any
    codeValid.value = info.valid
    nickname.value = info.nickname || '云途旅人'
    avatarUrl.value = info.avatarUrl || ''
  } catch {
    codeValid.value = false
  } finally {
    loading.value = false
  }
}

onMounted(loadInviteInfo)

function openAppStore() {
  if (device.value === 'ios') {
    window.location.href = iosStoreUrl
  } else if (device.value === 'android') {
    // 优先跳转应用商店，失败则跳转 APK
    const storeTimer = setTimeout(() => {
      window.location.href = androidAltUrl
    }, 2500)
    window.location.href = androidStoreUrl
    // 用户回来后取消
    window.addEventListener('pagehide', () => clearTimeout(storeTimer), { once: true })
  } else {
    // PC 端：展示二维码
    alert('请使用手机扫描二维码或在手机上打开本链接下载云途 APP')
  }
}

async function submitPreRegister() {
  if (!/^1[3-9]\d{9}$/.test(phoneInput.value)) {
    errorMsg.value = '请输入正确的手机号'
    return
  }
  errorMsg.value = ''
  submitting.value = true
  try {
    await publicApi.preRegister(inviteCode.value, phoneInput.value)
    preRegPhone.value = phoneInput.value
    submitted.value = true
    setTimeout(openAppStore, 1500)
  } catch (e: any) {
    errorMsg.value = e.message || '提交失败，请重试'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="min-h-screen bg-gradient-to-b from-brand-600 via-brand-700 to-brand-900 text-white relative overflow-hidden">
    <!-- 背景装饰 -->
    <div class="absolute inset-0 overflow-hidden pointer-events-none">
      <div class="absolute top-0 -right-20 w-80 h-80 bg-cyan-400/20 rounded-full blur-3xl animate-float" />
      <div class="absolute bottom-0 -left-20 w-96 h-96 bg-brand-400/20 rounded-full blur-3xl animate-float" style="animation-delay: 2s" />
    </div>

    <!-- 返回按钮 -->
    <button @click="router.push('/')" class="relative z-10 absolute top-5 left-5 w-10 h-10 rounded-full bg-white/15 backdrop-blur flex items-center justify-center hover:bg-white/25 transition">
      <ArrowLeft class="w-5 h-5" />
    </button>

    <div class="relative z-10 max-w-md mx-auto px-5 pt-20 pb-12 min-h-screen flex flex-col">
      <!-- 加载中 -->
      <div v-if="loading" class="flex-1 flex flex-col items-center justify-center">
        <Loader2 class="w-10 h-10 animate-spin text-white/80" />
        <p class="mt-4 text-white/70">正在加载邀请信息...</p>
      </div>

      <!-- 邀请码无效 -->
      <div v-else-if="!codeValid" class="flex-1 flex flex-col items-center justify-center text-center">
        <AlertCircle class="w-20 h-20 text-white/40 mb-6" />
        <h1 class="text-2xl font-bold mb-2">邀请链接无效</h1>
        <p class="text-white/70 mb-8">该邀请码已失效，请让朋友重新发送</p>
        <button @click="router.push('/')" class="btn-primary bg-white !text-brand-700">
          返回首页
        </button>
      </div>

      <!-- 正常流程 -->
      <div v-else-if="!submitted" class="flex-1 flex flex-col">
        <!-- 邀请人卡片 -->
        <div class="text-center mb-8 animate-fade-in-up">
          <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-white/15 backdrop-blur text-sm mb-6">
            <Gift class="w-4 h-4" /> 来自好友的邀请
          </div>
          <div class="w-20 h-20 rounded-full bg-white/20 backdrop-blur border-2 border-white/30 mx-auto mb-4 flex items-center justify-center overflow-hidden">
            <img v-if="avatarUrl" :src="avatarUrl" class="w-full h-full object-cover" />
            <Plane v-else class="w-10 h-10 text-white/80" />
          </div>
          <h1 class="text-2xl font-bold mb-2">{{ nickname }} 邀你同行</h1>
          <p class="text-white/70">下载云途 APP，开启你的旅行新世界</p>
        </div>

        <!-- 激励金展示 -->
        <div class="glass rounded-2xl p-5 mb-6 animate-fade-in-up" style="animation-delay: 0.1s">
          <div class="flex items-center justify-between">
            <div>
              <div class="text-white/70 text-sm">成功注册后</div>
              <div class="text-white text-3xl font-black">各得 <span class="text-brand-200">¥20</span></div>
            </div>
            <div class="w-14 h-14 rounded-2xl bg-reward-500/80 flex items-center justify-center">
              <Gift class="w-7 h-7 text-white" />
            </div>
          </div>
          <div class="mt-3 pt-3 border-t border-white/20 flex items-center gap-2 text-xs text-white/70">
            <CheckCircle class="w-3.5 h-3.5 text-green-400" /> 每周自动结算 · 准时到账
          </div>
        </div>

        <!-- 预注册表单 -->
        <div class="glass rounded-2xl p-5 mb-6 animate-fade-in-up" style="animation-delay: 0.2s">
          <div class="flex items-center gap-2 mb-4">
            <Smartphone class="w-4 h-4 text-brand-200" />
            <span class="text-sm font-semibold">输入手机号 · 邀请关系自动绑定</span>
          </div>
          <div class="relative">
            <input
              v-model="phoneInput"
              type="tel"
              maxlength="11"
              placeholder="请输入你的手机号"
              class="w-full px-4 py-3 pr-28 rounded-xl bg-white text-slate-900 placeholder-slate-400 focus:ring-2 focus:ring-brand-300 outline-none"
              @keyup.enter="submitPreRegister"
            />
            <button
              @click="submitPreRegister"
              :disabled="submitting"
              class="absolute right-1.5 top-1.5 bottom-1.5 px-4 rounded-lg bg-brand-600 hover:bg-brand-700 disabled:opacity-60 text-white font-semibold text-sm flex items-center gap-1 transition"
            >
              <Loader2 v-if="submitting" class="w-4 h-4 animate-spin" />
              <span>{{ submitting ? '提交中' : '立即绑定' }}</span>
            </button>
          </div>
          <p v-if="errorMsg" class="text-red-300 text-xs mt-2 flex items-center gap-1">
            <AlertCircle class="w-3 h-3" /> {{ errorMsg }}
          </p>
          <p class="text-white/60 text-xs mt-3 leading-relaxed">
            * 手机号仅用于关联邀请关系，下载云途 APP 完成注册后邀请成功即算生效
          </p>
        </div>

        <!-- 直接下载按钮 -->
        <button
          @click="openAppStore"
          class="btn-primary bg-white !text-brand-700 w-full py-4 text-base animate-fade-in-up"
          style="animation-delay: 0.3s"
        >
          <Download class="w-5 h-5" />
          直接下载云途 APP
        </button>
      </div>

      <!-- 提交成功 -->
      <div v-else class="flex-1 flex flex-col items-center justify-center text-center">
        <div class="w-20 h-20 rounded-full bg-green-500 flex items-center justify-center mb-6 animate-count-up">
          <CheckCircle class="w-10 h-10 text-white" />
        </div>
        <h1 class="text-2xl font-bold mb-2">绑定成功！</h1>
        <p class="text-white/80 mb-2">手机号 {{ preRegPhone }}</p>
        <p class="text-white/70 mb-8">现在去下载云途 APP 完成注册吧</p>
        <button
          @click="openAppStore"
          class="btn-primary bg-white !text-brand-700 w-full py-4 text-base"
        >
          <Download class="w-5 h-5" />
          {{ device === 'ios' ? '前往 App Store' : device === 'android' ? '前往应用商店' : '下载云途 APP' }}
        </button>
        <p class="text-white/60 text-xs mt-4">1.5 秒后自动跳转...</p>
      </div>
    </div>
  </div>
</template>
