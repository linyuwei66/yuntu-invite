<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { adminApi } from '@/api'
import {
  BarChart3, Users, UserPlus, Coins, Clock, CheckCircle,
  DollarSign, ArrowUpRight, LogOut, RefreshCw, Download,
  PlayCircle, Search, Phone, Calendar, TrendingUp, Award
} from 'lucide-vue-next'

const router = useRouter()

const loading = ref(false)
const dashboard = ref<any>({})
const settlements = ref<any[]>([])
const settlementDetail = ref<any>(null)
const detailLoading = ref(false)

async function loadData() {
  loading.value = true
  try {
    [dashboard.value, settlements.value] = await Promise.all([
      adminApi.dashboard(),
      adminApi.settlements()
    ])
  } catch (e: any) {
    if (e.message?.includes('登录')) {
      localStorage.removeItem('admin_token')
      router.push('/admin')
    }
  } finally {
    loading.value = false
  }
}

onMounted(loadData)

function logout() {
  localStorage.removeItem('admin_token')
  router.push('/admin')
}

async function viewDetail(id: number) {
  detailLoading.value = true
  settlementDetail.value = null
  try {
    settlementDetail.value = await adminApi.settlementDetail(id) as any
  } finally {
    detailLoading.value = false
  }
}

async function markPaid(id: number) {
  const operator = prompt('请输入发放操作人姓名：', 'admin')
  if (!operator) return
  try {
    await adminApi.markPaid(id, operator)
    alert('发放状态已更新！')
    await loadData()
    if (settlementDetail.value?.settlement?.id === id) {
      await viewDetail(id)
    }
  } catch (e: any) {
    alert(e.message || '操作失败')
  }
}

async function executeSettlement() {
  if (!confirm('确认立即执行本周结算？')) return
  try {
    await adminApi.executeSettlement()
    alert('结算完成！')
    await loadData()
  } catch (e: any) {
    alert(e.message || '结算失败')
  }
}

function statusBadge(status: number) {
  const map: Record<number, { text: string; cls: string }> = {
    0: { text: '处理中', cls: 'bg-blue-100 text-blue-700' },
    1: { text: '待发放', cls: 'bg-amber-100 text-amber-700' },
    2: { text: '已发放', cls: 'bg-green-100 text-green-700' },
    3: { text: '发放失败', cls: 'bg-red-100 text-red-700' }
  }
  return map[status] || { text: '未知', cls: 'bg-slate-100 text-slate-700' }
}

const statCards = computed(() => [
  { label: '累计邀请人数', value: dashboard.value.totalInvitees || 0, icon: UserPlus, color: 'from-blue-500 to-indigo-600' },
  { label: '累计成功匹配', value: dashboard.value.totalMatched || 0, icon: CheckCircle, color: 'from-green-500 to-emerald-600' },
  { label: '本周新增', value: dashboard.value.weekMatched || 0, icon: TrendingUp, color: 'from-purple-500 to-pink-600' },
  { label: '活跃邀请人', value: dashboard.value.activeInviters || 0, icon: Users, color: 'from-cyan-500 to-teal-600' },
])
</script>

<template>
  <div class="min-h-screen bg-slate-100">
    <!-- 侧边栏 -->
    <div class="fixed left-0 top-0 bottom-0 w-64 bg-slate-900 text-white hidden lg:flex flex-col">
      <div class="h-16 flex items-center gap-2 px-5 border-b border-slate-800">
        <div class="w-8 h-8 rounded-lg bg-brand-gradient flex items-center justify-center">
          <BarChart3 class="w-4 h-4" />
        </div>
        <div>
          <div class="font-bold">云途拉新</div>
          <div class="text-xs text-white/50">运营后台</div>
        </div>
      </div>
      <nav class="flex-1 py-4 px-3 space-y-1">
        <button class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg bg-brand-600 text-white">
          <BarChart3 class="w-4 h-4" /> 数据看板
        </button>
        <button @click="router.push('/inviter')" class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg text-white/70 hover:bg-white/5 transition">
          <UserPlus class="w-4 h-4" /> 邀请人端
        </button>
        <button @click="router.push('/')" class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg text-white/70 hover:bg-white/5 transition">
          <Download class="w-4 h-4" /> 广告落地页
        </button>
      </nav>
      <button @click="logout" class="flex items-center gap-2 px-5 py-4 border-t border-slate-800 text-white/60 hover:text-white transition">
        <LogOut class="w-4 h-4" /> 退出登录
      </button>
    </div>

    <!-- 主内容 -->
    <div class="lg:ml-64">
      <!-- 顶部栏 -->
      <div class="bg-white border-b border-slate-200 px-6 py-4 flex items-center justify-between sticky top-0 z-20">
        <div>
          <h1 class="text-xl font-bold text-slate-900">数据看板</h1>
          <p class="text-xs text-slate-500 mt-0.5">实时运营数据概览</p>
        </div>
        <div class="flex items-center gap-3">
          <button @click="loadData" class="flex items-center gap-2 px-3 py-2 rounded-lg border border-slate-200 hover:bg-slate-50 text-sm transition">
            <RefreshCw :class="['w-4 h-4', loading && 'animate-spin']" /> 刷新
          </button>
          <button @click="executeSettlement" class="flex items-center gap-2 px-3 py-2 rounded-lg bg-brand-600 hover:bg-brand-700 text-white text-sm font-medium transition">
            <PlayCircle class="w-4 h-4" /> 手动结算
          </button>
        </div>
      </div>

      <div class="p-6">
        <!-- 统计卡 -->
        <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
          <div v-for="(s, i) in statCards" :key="i" class="bg-white rounded-2xl p-5 border border-slate-100 shadow-sm hover:shadow-md transition">
            <div class="flex items-start justify-between mb-3">
              <div :class="['w-10 h-10 rounded-xl bg-gradient-to-br flex items-center justify-center', s.color]">
                <component :is="s.icon" class="w-5 h-5 text-white" />
              </div>
              <ArrowUpRight class="w-4 h-4 text-green-500" />
            </div>
            <div class="text-3xl font-black text-slate-900">{{ s.value }}</div>
            <div class="text-sm text-slate-500 mt-1">{{ s.label }}</div>
          </div>
        </div>

        <!-- 激励金概览 -->
        <div class="grid lg:grid-cols-2 gap-4 mb-6">
          <div class="bg-white rounded-2xl p-6 border border-slate-100 shadow-sm">
            <div class="flex items-center gap-2 mb-4">
              <div class="w-8 h-8 rounded-lg bg-green-100 flex items-center justify-center">
                <Coins class="w-4 h-4 text-green-600" />
              </div>
              <div class="font-bold text-slate-900">累计激励金</div>
            </div>
            <div class="text-4xl font-black text-slate-900">¥{{ Number(dashboard.totalReward || 0).toLocaleString() }}</div>
            <div class="text-sm text-slate-500 mt-1">所有已发放 + 待发放批次总额</div>
          </div>
          <div class="bg-white rounded-2xl p-6 border border-slate-100 shadow-sm">
            <div class="flex items-center gap-2 mb-4">
              <div class="w-8 h-8 rounded-lg bg-amber-100 flex items-center justify-center">
                <Clock class="w-4 h-4 text-amber-600" />
              </div>
              <div class="font-bold text-slate-900">待发放激励金</div>
            </div>
            <div class="text-4xl font-black text-amber-600">¥{{ Number(dashboard.pendingReward || 0).toLocaleString() }}</div>
            <div class="text-sm text-slate-500 mt-1">已匹配成功但尚未结算发放</div>
          </div>
        </div>

        <!-- 结算批次列表 -->
        <div class="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
          <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
            <div>
              <div class="font-bold text-slate-900">结算批次</div>
              <div class="text-xs text-slate-500 mt-0.5">每周日 23:30 自动生成</div>
            </div>
          </div>

          <div v-if="settlements.length === 0" class="p-12 text-center text-slate-400">
            <Calendar class="w-12 h-12 mx-auto mb-3 opacity-50" />
            <div class="text-sm">暂无结算批次</div>
            <button @click="executeSettlement" class="mt-3 text-brand-600 text-sm font-semibold">立即手动结算 →</button>
          </div>

          <div v-else class="divide-y divide-slate-100">
            <div v-for="s in settlements" :key="s.id" class="px-6 py-4 flex items-center gap-4 hover:bg-slate-50 transition cursor-pointer" @click="viewDetail(s.id)">
              <div class="w-12 h-12 rounded-xl bg-brand-50 flex items-center justify-center shrink-0">
                <DollarSign class="w-5 h-5 text-brand-600" />
              </div>
              <div class="flex-1 min-w-0">
                <div class="flex items-center gap-2">
                  <div class="font-semibold text-slate-900">{{ s.batchNo }}</div>
                  <span :class="['text-xs px-2 py-0.5 rounded-full font-medium', statusBadge(s.status).cls]">
                    {{ statusBadge(s.status).text }}
                  </span>
                </div>
                <div class="text-xs text-slate-500 mt-1">
                  {{ s.periodStart }} ~ {{ s.periodEnd }} · {{ s.totalPeople }} 人 · {{ s.totalRecords }} 条记录
                </div>
              </div>
              <div class="text-right shrink-0">
                <div class="font-bold text-slate-900 text-lg">¥{{ Number(s.totalAmount).toLocaleString() }}</div>
                <div class="text-xs text-slate-500">{{ s.paidAt ? '已发 ' + new Date(s.paidAt).toLocaleDateString() : '待发放' }}</div>
              </div>
            </div>
          </div>
        </div>

        <!-- 结算详情弹窗 -->
        <div v-if="settlementDetail" class="fixed inset-0 bg-black/50 z-50 flex items-center justify-center p-4" @click.self="settlementDetail = null">
          <div class="bg-white rounded-2xl max-w-3xl w-full max-h-[85vh] overflow-hidden flex flex-col shadow-2xl">
            <div class="px-6 py-4 border-b border-slate-100 flex items-center justify-between">
              <div>
                <div class="font-bold text-slate-900">{{ settlementDetail.settlement?.batchNo }}</div>
                <div class="text-xs text-slate-500 mt-0.5">
                  {{ settlementDetail.settlement?.periodStart }} ~ {{ settlementDetail.settlement?.periodEnd }}
                </div>
              </div>
              <div class="flex items-center gap-2">
                <button
                  v-if="settlementDetail.settlement?.status === 1"
                  @click="markPaid(settlementDetail.settlement.id)"
                  class="px-4 py-2 rounded-lg bg-green-600 hover:bg-green-700 text-white text-sm font-semibold transition"
                >
                  标记已发放
                </button>
                <button @click="settlementDetail = null" class="w-9 h-9 rounded-lg hover:bg-slate-100 flex items-center justify-center transition text-slate-500">✕</button>
              </div>
            </div>

            <div class="flex-1 overflow-auto">
              <div class="grid grid-cols-3 gap-4 p-6 bg-slate-50">
                <div>
                  <div class="text-xs text-slate-500 mb-1">总金额</div>
                  <div class="text-2xl font-black text-slate-900">¥{{ Number(settlementDetail.settlement?.totalAmount || 0).toLocaleString() }}</div>
                </div>
                <div>
                  <div class="text-xs text-slate-500 mb-1">涉及邀请人</div>
                  <div class="text-2xl font-black text-slate-900">{{ settlementDetail.settlement?.totalPeople }}</div>
                </div>
                <div>
                  <div class="text-xs text-slate-500 mb-1">有效记录</div>
                  <div class="text-2xl font-black text-slate-900">{{ settlementDetail.settlement?.totalRecords }}</div>
                </div>
              </div>

              <div v-if="detailLoading" class="p-10 text-center text-slate-400">加载中...</div>
              <div v-else class="divide-y divide-slate-100">
                <div v-for="(d, i) in settlementDetail.details" :key="d.id" class="px-6 py-4 flex items-center gap-4">
                  <div class="w-8 h-8 rounded-lg bg-brand-50 text-brand-600 font-bold text-sm flex items-center justify-center shrink-0">{{ i + 1 }}</div>
                  <div class="flex-1">
                    <div class="font-semibold text-slate-900">{{ d.inviterNick || d.inviterPhone }}</div>
                    <div class="text-xs text-slate-500 mt-0.5 flex items-center gap-1">
                      <Phone class="w-3 h-3" /> {{ d.inviterPhone }} · {{ d.inviteCount }} 人
                    </div>
                  </div>
                  <div class="text-right">
                    <div class="font-bold text-green-600">¥{{ Number(d.rewardAmount).toLocaleString() }}</div>
                    <div class="text-xs text-slate-400">
                      {{ d.status === 1 ? '已发放' : '待发放' }}
                    </div>
                  </div>
                </div>
                <div v-if="!settlementDetail.details?.length" class="p-10 text-center text-slate-400">
                  本批次暂无明细
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
