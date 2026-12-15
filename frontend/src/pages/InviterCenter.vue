<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { inviterApi } from '@/api'
import { useInviterStore } from '@/stores/inviter'
import {
  Gift, Users, Clock, Copy, Share2, ArrowRight, Plane,
  CheckCircle, Loader2, LogOut, Coins, Calendar, ChevronRight
} from 'lucide-vue-next'

const router = useRouter()
const store = useInviterStore()

const phoneInput = ref(store.phone || '')
const loggedIn = ref(!!store.phone)
const loading = ref(false)
const submitting = ref(false)
const errorMsg = ref('')

const centerData = ref<any>(null)
const records = ref<any[]>([])
const copied = ref(false)
const activeTab = ref<'progress' | 'records'>('progress')

const rewardPerPerson = computed(() => centerData.value?.rewardPerPerson || 20)
const inviteLink = computed(() => centerData.value?.inviteLink || '')

async function login() {
  if (!/^1[3-9]\d{9}$/.test(phoneInput.value)) {
    errorMsg.value = '请输入正确的手机号'
    return
  }
  errorMsg.value = ''
  submitting.value = true
  try {
    await inviterApi.login(phoneInput.value)
    store.setPhone(phoneInput.value)
    loggedIn.value = true
    await loadCenter()
  } catch (e: any) {
    errorMsg.value = e.message || '进入失败'
  } finally {
    submitting.value = false
  }
}

async function loadCenter() {
  if (!store.phone) return
  loading.value = true
  try {
    centerData.value = await inviterApi.center(store.phone) as any
    records.value = await inviterApi.records(store.phone) as any[]
  } catch (e) {
    console.error(e)
  } finally {
    loading.value = false
  }
}

onMounted(loadCenter)

async function copyLink() {
  if (!inviteLink.value) return
  try {
    await navigator.clipboard.writeText(inviteLink.value)
    copied.value = true
    setTimeout(() => copied.value = false, 2000)
  } catch {
    // fallback
    const ta = document.createElement('textarea')
    ta.value = inviteLink.value
    document.body.appendChild(ta)
    ta.select()
    document.execCommand('copy')
    document.body.removeChild(ta)
    copied.value = true
    setTimeout(() => copied.value = false, 2000)
  }
}

function logout() {
  store.clear()
  loggedIn.value = false
  centerData.value = null
  records.value = []
}

function formatPhone(p: string) {
  if (!p) return ''
  return p.replace(/(\d{3})\d{4}(\d{4})/, '$1****$2')
}

</script>

<template>
  <div v-if="!loggedIn" class="min-h-screen bg-gradient-to-br from-brand-600 via-brand-700 to-brand-900 flex items-center justify-center p-5 relative overflow-hidden">
    <div class="absolute inset-0 overflow-hidden pointer-events-none">
      <div class="absolute top-10 -right-10 w-80 h-80 bg-cyan-400/20 rounded-full blur-3xl animate-float" />
      <div class="absolute bottom-10 -left-10 w-96 h-96 bg-brand-400/20 rounded-full blur-3xl animate-float" style="animation-delay: 2s" />
    </div>
    <div class="relative z-10 w-full max-w-md">
      <div class="text-center mb-10 animate-fade-in-up">
        <div class="w-20 h-20 rounded-3xl bg-white/15 backdrop-blur border border-white/20 flex items-center justify-center mx-auto mb-5">
          <Gift class="w-10 h-10 text-white" />
        </div>
        <h1 class="text-3xl font-black text-white mb-3">我的邀请中心</h1>
        <p class="text-white/70">邀请好友注册云途，每周现金到账</p>
      </div>

      <div class="glass rounded-3xl p-6 animate-fade-in-up" style="animation-delay: 0.1s">
        <div class="space-y-1 mb-5">
          <label class="text-sm font-semibold text-slate-800">输入手机号进入</label>
          <p class="text-xs text-slate-500">无需验证码，首次输入即自动创建身份</p>
        </div>
        <input
          v-model="phoneInput"
          type="tel"
          maxlength="11"
          placeholder="请输入你的手机号"
          class="input text-base text-center"
          @keyup.enter="login"
        />
        <p v-if="errorMsg" class="text-red-500 text-xs mt-2 text-center">{{ errorMsg }}</p>
        <button
          @click="login"
          :disabled="submitting"
          class="btn-primary w-full mt-5 py-4 disabled:opacity-60"
        >
          <Loader2 v-if="submitting" class="w-5 h-5 animate-spin" />
          <span>{{ submitting ? '进入中' : '进入邀请中心' }}</span>
        </button>

        <div class="mt-6 pt-6 border-t border-slate-200">
          <div class="grid grid-cols-3 gap-3 text-center">
            <div>
              <div class="text-2xl font-black text-brand-600">¥20</div>
              <div class="text-xs text-slate-500 mt-0.5">每邀请一人</div>
            </div>
            <div>
              <div class="text-2xl font-black text-brand-600">每周</div>
              <div class="text-xs text-slate-500 mt-0.5">自动结算</div>
            </div>
            <div>
              <div class="text-2xl font-black text-brand-600">无上限</div>
              <div class="text-xs text-slate-500 mt-0.5">多邀多得</div>
            </div>
          </div>
        </div>
      </div>

      <button @click="router.push('/')" class="mt-6 text-white/70 hover:text-white text-sm w-full text-center">
        ← 返回云途首页
      </button>
    </div>
  </div>

  <!-- 已登录：邀请中心 -->
  <div v-else class="min-h-screen bg-slate-50">
    <!-- 顶部 Hero -->
    <div class="bg-brand-gradient text-white relative overflow-hidden">
      <div class="absolute inset-0 overflow-hidden pointer-events-none">
        <div class="absolute top-0 right-0 w-64 h-64 bg-cyan-400/20 rounded-full blur-3xl" />
        <div class="absolute bottom-0 left-0 w-56 h-56 bg-brand-400/20 rounded-full blur-3xl" />
      </div>

      <div class="relative max-w-xl mx-auto px-5 pt-8 pb-12">
        <div class="flex items-center justify-between mb-6">
          <div class="flex items-center gap-3">
            <div class="w-10 h-10 rounded-full bg-white/20 flex items-center justify-center">
              <Plane class="w-5 h-5" />
            </div>
            <div>
              <div class="text-white/70 text-xs">邀请人</div>
              <div class="font-semibold">{{ formatPhone(store.phone) }}</div>
            </div>
          </div>
          <button @click="logout" class="w-9 h-9 rounded-full bg-white/15 hover:bg-white/25 flex items-center justify-center transition">
            <LogOut class="w-4 h-4" />
          </button>
        </div>

        <!-- 待结算金额 -->
        <div class="text-center mb-6">
          <div class="text-white/70 text-sm mb-1">待结算激励金</div>
          <div class="text-6xl font-black animate-count-up">
            <span class="text-brand-200 text-3xl mr-1">¥</span>{{ (centerData?.pendingReward ?? 0).toFixed(2) }}
          </div>
          <div class="mt-2 inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-white/15 backdrop-blur text-xs">
            <Clock class="w-3 h-3" /> 距离下次结算还有 {{ centerData?.daysToSettlement ?? 0 }} 天
          </div>
        </div>

        <!-- 本周 & 累计 -->
        <div class="grid grid-cols-3 gap-3">
          <div class="bg-white/15 backdrop-blur rounded-2xl p-3 text-center border border-white/20">
            <div class="text-2xl font-black">{{ centerData?.currentWeekMatched ?? 0 }}</div>
            <div class="text-xs text-white/70 mt-1">本周邀请</div>
          </div>
          <div class="bg-white/15 backdrop-blur rounded-2xl p-3 text-center border border-white/20">
            <div class="text-2xl font-black">{{ centerData?.inviter?.totalInvites ?? 0 }}</div>
            <div class="text-xs text-white/70 mt-1">累计邀请</div>
          </div>
          <div class="bg-white/15 backdrop-blur rounded-2xl p-3 text-center border border-white/20">
            <div class="text-2xl font-black">¥{{ (centerData?.inviter?.totalReward ?? 0).toFixed(0) }}</div>
            <div class="text-xs text-white/70 mt-1">累计已得</div>
          </div>
        </div>
      </div>
    </div>

    <div class="max-w-xl mx-auto px-5 -mt-6 pb-12 relative z-10">
      <!-- 我的邀请链接卡片 -->
      <div class="card rounded-3xl p-6 mb-6 shadow-xl">
        <div class="flex items-center gap-2 mb-4">
          <div class="w-9 h-9 rounded-xl bg-brand-100 flex items-center justify-center">
            <Gift class="w-5 h-5 text-brand-600" />
          </div>
          <div>
            <div class="font-bold text-slate-900">我的邀请链接</div>
            <div class="text-xs text-slate-500">复制分享给好友，一步到位</div>
          </div>
        </div>

        <div class="flex items-center gap-2 bg-slate-50 rounded-xl p-3 mb-4">
          <div class="flex-1 text-sm text-slate-600 font-mono truncate">{{ inviteLink }}</div>
          <button
            @click="copyLink"
            class="shrink-0 px-4 py-1.5 rounded-lg bg-brand-600 hover:bg-brand-700 text-white text-sm font-semibold flex items-center gap-1 transition"
          >
            <CheckCircle v-if="copied" class="w-4 h-4" />
            <Copy v-else class="w-4 h-4" />
            {{ copied ? '已复制' : '复制' }}
          </button>
        </div>

        <button @click="copyLink(); router.push('/')" class="w-full btn-primary py-3">
          <Share2 class="w-5 h-5" /> 立即分享
        </button>

        <div class="mt-4 p-3 rounded-xl bg-reward-400/10 border border-reward-400/30 flex items-start gap-2">
          <Coins class="w-4 h-4 text-reward-500 shrink-0 mt-0.5" />
          <div class="text-xs text-slate-600 leading-relaxed">
            每成功邀请一位好友完成云途 APP 注册，你将获得
            <span class="font-bold text-reward-600"> ¥{{ rewardPerPerson }} </span>激励金，每周日晚自动结算。
          </div>
        </div>
      </div>

      <!-- Tabs -->
      <div class="flex gap-2 mb-4">
        <button
          @click="activeTab = 'progress'"
          :class="[
            'flex-1 py-2.5 rounded-xl font-semibold text-sm transition',
            activeTab === 'progress' ? 'bg-brand-600 text-white shadow-lg shadow-brand-600/30' : 'bg-white text-slate-600 border border-slate-200'
          ]"
        >
          邀请进度
        </button>
        <button
          @click="activeTab = 'records'"
          :class="[
            'flex-1 py-2.5 rounded-xl font-semibold text-sm transition',
            activeTab === 'records' ? 'bg-brand-600 text-white shadow-lg shadow-brand-600/30' : 'bg-white text-slate-600 border border-slate-200'
          ]"
        >
          历史明细
        </button>
      </div>

      <!-- 进度 Tab -->
      <div v-if="activeTab === 'progress'" class="card rounded-3xl overflow-hidden">
        <div class="p-6 border-b border-slate-100">
          <div class="flex items-center justify-between">
            <div class="font-bold text-slate-900">邀请进度追踪</div>
            <button @click="loadCenter" class="text-xs text-brand-600 hover:text-brand-700">
              {{ loading ? '刷新中...' : '刷新' }}
            </button>
          </div>
        </div>
        <div class="divide-y divide-slate-100">
          <div v-for="r in records.filter(x => x.status !== 2).slice(0, 10)" :key="r.id" class="p-5">
            <div class="flex items-center justify-between mb-3">
              <div class="font-semibold text-slate-900">{{ formatPhone(r.inviteePhone) }}</div>
              <div :class="[
                'text-xs px-2.5 py-1 rounded-full font-medium',
                r.status === 1 ? 'bg-green-100 text-green-700' : 'bg-amber-100 text-amber-700'
              ]">
                {{ r.status === 1 ? '✓ 已匹配·待结算' : '⏳ 等待APP注册' }}
              </div>
            </div>
            <div class="flex items-center gap-4 text-xs text-slate-500">
              <span>预注册：{{ new Date(r.preRegisterAt).toLocaleDateString() }}</span>
              <span v-if="r.appRegisterAt">APP注册：{{ new Date(r.appRegisterAt).toLocaleDateString() }}</span>
            </div>
            <div v-if="r.rewardAmount" class="mt-2 text-sm font-bold text-reward-600">
              +¥{{ r.rewardAmount.toFixed(2) }}
            </div>
          </div>
          <div v-if="records.filter(x => x.status !== 2).length === 0" class="p-10 text-center text-slate-400">
            <Users class="w-12 h-12 mx-auto mb-3 opacity-50" />
            <div class="text-sm">还没有邀请记录哦</div>
            <button @click="copyLink" class="mt-3 text-brand-600 text-sm font-semibold flex items-center gap-1 mx-auto">
              去分享我的邀请链接 <ArrowRight class="w-4 h-4" />
            </button>
          </div>
        </div>
      </div>

      <!-- 历史 Tab -->
      <div v-else class="card rounded-3xl overflow-hidden">
        <div class="p-6 border-b border-slate-100">
          <div class="font-bold text-slate-900">已结算历史</div>
        </div>
        <div class="divide-y divide-slate-100">
          <div v-for="r in records.filter(x => x.status === 2)" :key="r.id" class="p-5 flex items-center justify-between">
            <div>
              <div class="font-semibold text-slate-900">{{ formatPhone(r.inviteePhone) }}</div>
              <div class="text-xs text-slate-500 mt-1">
                <Calendar class="w-3 h-3 inline mr-1" />
                结算于 {{ r.appRegisterAt ? new Date(r.appRegisterAt).toLocaleDateString() : '-' }}
              </div>
            </div>
            <div class="text-right">
              <div class="font-bold text-green-600">+¥{{ (r.rewardAmount || rewardPerPerson).toFixed(2) }}</div>
              <div class="text-xs text-slate-400">已到账</div>
            </div>
          </div>
          <div v-if="records.filter(x => x.status === 2).length === 0" class="p-10 text-center text-slate-400">
            <Coins class="w-12 h-12 mx-auto mb-3 opacity-50" />
            <div class="text-sm">暂无已结算记录</div>
            <div class="text-xs mt-1">完成首次邀请后每周日晚自动结算</div>
          </div>
        </div>
      </div>

      <!-- 底部规则说明 -->
      <div class="mt-6 text-xs text-slate-400 text-center leading-relaxed px-4">
        <p>· 邀请链接包含你的专属邀请码，好友通过链接提交手机号即完成预注册</p>
        <p>· 好友下载云途 APP 并完成手机号注册后，邀请关系自动确认</p>
        <p>· 每周日 23:30 系统自动结算本周成功邀请的激励金</p>
      </div>
    </div>
  </div>
</template>
