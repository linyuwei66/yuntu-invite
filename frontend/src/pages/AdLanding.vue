<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import {
  Plane, MessageCircle, FileCheck, Sparkles, ArrowRight,
  Globe, Shield, Clock, Award, Users, Gift, ChevronDown
} from 'lucide-vue-next'
import gsap from 'gsap'

const router = useRouter()
const scrolled = ref(false)
const heroReady = ref(false)

function scrollToFeatures() {
  document.getElementById('features')?.scrollIntoView({ behavior: 'smooth' })
}

onMounted(() => {
  heroReady.value = true

  // GSAP 英雄区动效
  const tl = gsap.timeline({ defaults: { ease: 'power3.out' } })
  tl.from('.hero-badge', { opacity: 0, y: -20, duration: 0.8 })
    .from('.hero-title span', { opacity: 0, y: 40, stagger: 0.08, duration: 0.8 }, '-=0.4')
    .from('.hero-subtitle', { opacity: 0, y: 20, duration: 0.8 }, '-=0.4')
    .from('.hero-cta', { opacity: 0, y: 30, duration: 0.8 }, '-=0.3')
    .from('.hero-visual', { opacity: 0, scale: 0.8, duration: 1 }, '-=0.6')

  // 滚动监听
  window.addEventListener('scroll', () => {
    scrolled.value = window.scrollY > 60
  }, { passive: true })

  // 滚动渐入动画
  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          gsap.fromTo(entry.target as HTMLElement,
            { opacity: 0, y: 40 },
            { opacity: 1, y: 0, duration: 0.8, ease: 'power2.out' })
          observer.unobserve(entry.target)
        }
      })
    },
    { threshold: 0.15 }
  )
  document.querySelectorAll('.reveal').forEach(el => observer.observe(el))
})

const features = [
  {
    icon: FileCheck,
    title: '一键签证',
    desc: '覆盖 30+ 国家电子签，AI 智能审核材料，最快 1 分钟出签确认',
    color: 'from-brand-500 to-brand-700',
    img: 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Elegant%20passport%20with%20digital%20visa%20stamps%20scattered%20around%2C%20minimalist%20flat%20design%2C%20deep%20blue%20and%20gold%20color%20scheme%2C%20tech%20modern%20aesthetic&image_size=square_hd'
  },
  {
    icon: Plane,
    title: '专属陪飞',
    desc: '真人旅行顾问全程陪飞，从值机到抵达，24 小时实时响应',
    color: 'from-indigo-500 to-purple-600',
    img: 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Airplane%20window%20view%20of%20clouds%20and%20mountain%20peaks%2C%20warm%20golden%20hour%20light%2C%20photorealistic%20travel%20photography%2C%20blue%20sky%20gradient&image_size=square_hd'
  },
  {
    icon: MessageCircle,
    title: 'AI 旅行助手',
    desc: '智能规划行程、实时翻译、当地攻略随身问，像有个本地朋友',
    color: 'from-cyan-500 to-teal-600',
    img: 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Futuristic%20AI%20chat%20interface%20with%20travel%20destination%20cards%20floating%20around%2C%20glowing%20blue%20holographic%20elements%2C%20dark%20tech%20background%2C%203D%20render&image_size=square_hd'
  }
]

const stats = [
  { num: '500K+', label: '服务用户' },
  { num: '30+', label: '覆盖国家' },
  { num: '98%', label: '好评率' },
  { num: '24h', label: '全天在线' }
]

const testimonials = [
  {
    name: '小雨',
    from: '上海',
    text: '第一次带爸妈出境，云途的陪飞服务帮了大忙，顾问全程帮忙沟通，太省心了！',
    avatar: 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Cute%20smiling%20young%20asian%20woman%20portrait%2C%20soft%20natural%20light%2C%20round%20avatar%20style%2C%20clean%20background&image_size=square'
  },
  {
    name: 'Leo',
    from: '深圳',
    text: '签证真的太快了！自己办日本签要一周，云途两天就搞定，材料一次过。',
    avatar: 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Handsome%20young%20asian%20man%20portrait%2C%20confident%20smile%2C%20warm%20studio%20lighting%2C%20round%20avatar%20style&image_size=square'
  },
  {
    name: 'Amy',
    from: '北京',
    text: 'AI 助手超好用！在巴厘岛用它实时翻译印尼语，还推荐了好多本地好吃的。',
    avatar: 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Cheerful%20young%20asian%20woman%20portrait%2C%20traveler%20vibe%2C%20sunny%20outdoor%20background%2C%20round%20avatar%20style&image_size=square'
  }
]

const scenes = [
  'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Breathtaking%20Santorini%20sunset%20over%20white%20dome%20rooftops%20and%20blue%20Aegean%20Sea%2C%20professional%20travel%20photography%2C%20vibrant%20colors%2C%20cinematic&image_size=portrait_4_3',
  'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Tokyo%20Shibuya%20crossing%20at%20night%2C%20neon%20lights%20reflecting%20on%20wet%20streets%2C%20cyberpunk%20aesthetic%2C%20aerial%20view%2C%20vibrant&image_size=portrait_4_3',
  'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Swiss%20Alps%20mountain%20lake%20reflection%2C%20crystal%20clear%20water%2C%20pine%20forests%2C%20majestic%20peaks%2C%20blue%20sky%2C%20ultra%20HD%20landscape&image_size=portrait_4_3',
  'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Kyoto%20bamboo%20grove%20path%20with%20sunlight%20streaming%20through%2C%20tranquil%20zen%20atmosphere%2C%20green%20and%20gold%20color%20palette%2C%20travel%20photography&image_size=portrait_4_3',
  'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Maldives%20overwater%20villa%20at%20twilight%2C%20turquoise%20lagoon%2C%20starry%20sky%2C%20luxury%20vacation%20vibe%2C%20drone%20view&image_size=portrait_4_3',
  'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=Moroccan%20Marrakech%20colorful%20market%20stalls%20with%20spices%20and%20textiles%2C%20vibrant%20reds%20and%20oranges%2C%20busy%20atmosphere%2C%20travel%20photography&image_size=portrait_4_3'
]
</script>

<template>
  <div class="min-h-screen bg-white overflow-x-hidden">
    <!-- 顶部导航 -->
    <nav
      :class="[
        'fixed top-0 left-0 right-0 z-50 transition-all duration-300',
        scrolled ? 'bg-white/90 backdrop-blur-lg shadow-sm' : 'bg-transparent'
      ]"
    >
      <div class="max-w-7xl mx-auto px-5 lg:px-8 h-16 flex items-center justify-between">
        <div class="flex items-center gap-2">
          <div class="w-9 h-9 rounded-xl bg-brand-gradient flex items-center justify-center shadow-lg shadow-brand-600/30">
            <Plane class="w-5 h-5 text-white" />
          </div>
          <span :class="['font-bold text-xl', scrolled ? 'text-brand-700' : 'text-white']">云途</span>
        </div>
        <div class="hidden md:flex items-center gap-8 text-sm font-medium" :class="scrolled ? 'text-slate-600' : 'text-white/90'">
          <a href="#features" class="hover:text-brand-500 transition">核心功能</a>
          <a href="#scenes" class="hover:text-brand-500 transition">旅行灵感</a>
          <a href="#invite" class="hover:text-brand-500 transition">邀友有礼</a>
        </div>
        <button
          @click="router.push('/inviter')"
          class="px-4 py-2 rounded-full text-sm font-semibold transition-all"
          :class="scrolled ? 'bg-brand-600 text-white hover:bg-brand-700' : 'bg-white/20 text-white hover:bg-white/30 backdrop-blur'"
        >
          邀请中心
        </button>
      </div>
    </nav>

    <!-- Hero 区 -->
    <section class="relative min-h-screen flex items-center overflow-hidden bg-brand-gradient">
      <!-- 背景装饰 -->
      <div class="absolute inset-0 overflow-hidden">
        <div class="absolute top-1/4 -left-20 w-80 h-80 bg-brand-400/30 rounded-full blur-3xl animate-float" />
        <div class="absolute bottom-1/4 -right-20 w-96 h-96 bg-cyan-400/20 rounded-full blur-3xl animate-float" style="animation-delay: 2s" />
        <div class="absolute top-0 left-0 w-full h-full opacity-[0.05]"
             style="background-image: url('data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 width=%2260%22 height=%2260%22 viewBox=%220 0 60 60%22%3E%3Cg fill=%22none%22 fill-rule=%22evenodd%22%3E%3Cg fill=%22%23fff%22 fill-opacity=%22.8%22%3E%3Cpath d=%22M36 34v-4h-2v4h-4v2h4v4h2v-4h4v-2h-4zm0-30V0h-2v4h-4v2h4v4h2V6h4V4h-4zM6 34v-4H4v4H0v2h4v4h2v-4h4v-2H6zM6 4V0H4v4H0v2h4v4h2V6h4V4H6z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E')" />
      </div>

      <div class="relative max-w-7xl mx-auto px-5 lg:px-8 py-24 w-full">
        <div class="grid lg:grid-cols-2 gap-12 items-center">
          <div v-if="heroReady">
            <div class="hero-badge inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-white/15 backdrop-blur text-white text-sm font-medium mb-6">
              <Sparkles class="w-4 h-4" />
              全新 AI 旅行体验 · 邀好友最高得 ￥20/人
            </div>
            <h1 class="hero-title text-5xl md:text-7xl font-black text-white leading-[1.1] mb-6">
              <span>去世界</span>
              <br />
              <span>每一个</span>
              <span class="block mt-2 text-brand-200">想去的地方</span>
            </h1>
            <p class="hero-subtitle text-lg md:text-xl text-white/80 mb-10 max-w-lg">
              签证办理 · 专属陪飞 · AI 旅行助手，云途让出境旅行像同城一样简单。
            </p>
            <div class="hero-cta flex flex-wrap gap-4">
              <button @click="scrollToFeatures"
                      class="btn-primary bg-white !text-brand-700 hover:!bg-brand-50 shadow-xl">
                了解更多 <ArrowRight class="w-5 h-5" />
              </button>
              <button @click="router.push('/inviter')"
                      class="btn-ghost !bg-white/15 !text-white hover:!bg-white/25 backdrop-blur border border-white/30">
                <Gift class="w-5 h-5" /> 邀请好友赚现金
              </button>
            </div>
          </div>

          <!-- Hero 视觉 -->
          <div class="hero-visual relative hidden lg:block">
            <div class="relative w-full aspect-[4/5] max-w-md mx-auto">
              <!-- 手机框 -->
              <div class="absolute inset-0 rounded-[3rem] bg-slate-900 p-3 shadow-2xl shadow-black/40 animate-float">
                <div class="w-full h-full rounded-[2.5rem] overflow-hidden bg-gradient-to-br from-brand-600 to-brand-900 relative">
                  <!-- App 模拟界面 -->
                  <div class="absolute inset-0 p-6 flex flex-col">
                    <div class="flex items-center justify-between text-white/80 text-xs">
                      <span>9:41</span>
                      <span>云途</span>
                      <span>📶</span>
                    </div>
                    <div class="mt-6">
                      <div class="text-white text-xs opacity-70 mb-1">你好，旅人 👋</div>
                      <div class="text-white font-bold text-2xl">想去哪儿？</div>
                    </div>
                    <div class="mt-4 rounded-2xl bg-white/15 backdrop-blur p-4 flex items-center gap-3 border border-white/20">
                      <Plane class="w-5 h-5 text-white" />
                      <span class="text-white/90 text-sm">搜索目的地、签证类型...</span>
                    </div>
                    <div class="mt-4 grid grid-cols-3 gap-3">
                      <div class="aspect-square rounded-xl bg-gradient-to-br from-cyan-400 to-blue-500" />
                      <div class="aspect-square rounded-xl bg-gradient-to-br from-purple-400 to-pink-500" />
                      <div class="aspect-square rounded-xl bg-gradient-to-br from-amber-400 to-orange-500" />
                    </div>
                    <div class="mt-auto rounded-2xl bg-white/20 backdrop-blur p-4 border border-white/30">
                      <div class="flex items-center gap-2 text-white text-xs font-semibold mb-2">
                        <MessageCircle class="w-3.5 h-3.5" /> AI 助手
                      </div>
                      <div class="text-white/90 text-sm">帮我规划东京 5 天自由行</div>
                    </div>
                  </div>
                </div>
              </div>

              <!-- 浮动卡片 -->
              <div class="absolute -top-4 -left-8 glass rounded-2xl p-4 shadow-xl animate-float" style="animation-delay: 1s">
                <div class="flex items-center gap-3">
                  <div class="w-10 h-10 rounded-xl bg-green-500/20 flex items-center justify-center">
                    <Shield class="w-5 h-5 text-green-600" />
                  </div>
                  <div>
                    <div class="text-slate-900 text-sm font-semibold">签证通过</div>
                    <div class="text-slate-500 text-xs">日本 · 2 天前</div>
                  </div>
                </div>
              </div>
              <div class="absolute -bottom-2 -right-4 glass rounded-2xl p-4 shadow-xl animate-float" style="animation-delay: 3s">
                <div class="flex items-center gap-3">
                  <div class="w-10 h-10 rounded-xl bg-brand-500/20 flex items-center justify-center">
                    <Clock class="w-5 h-5 text-brand-600" />
                  </div>
                  <div>
                    <div class="text-slate-900 text-sm font-semibold">陪飞中</div>
                    <div class="text-slate-500 text-xs">UA857 · 已登机</div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 滚动提示 -->
        <div class="absolute bottom-8 left-1/2 -translate-x-1/2 text-white/60 animate-bounce">
          <ChevronDown class="w-6 h-6" />
        </div>
      </div>
    </section>

    <!-- 数据统计 -->
    <section class="py-16 bg-gradient-to-b from-slate-50 to-white">
      <div class="max-w-6xl mx-auto px-5 grid grid-cols-2 md:grid-cols-4 gap-8">
        <div v-for="(s, i) in stats" :key="i" class="reveal text-center">
          <div class="text-4xl md:text-5xl font-black bg-gradient-to-br from-brand-600 to-brand-900 bg-clip-text text-transparent">{{ s.num }}</div>
          <div class="text-slate-500 text-sm mt-2 font-medium">{{ s.label }}</div>
        </div>
      </div>
    </section>

    <!-- 核心功能 -->
    <section id="features" class="py-24 bg-white">
      <div class="max-w-7xl mx-auto px-5 lg:px-8">
        <div class="text-center mb-16 reveal">
          <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-brand-50 text-brand-600 text-sm font-medium mb-4">
            <Sparkles class="w-4 h-4" /> 三大核心服务
          </div>
          <h2 class="text-4xl md:text-5xl font-black text-slate-900 mb-4">一次下载，全部搞定</h2>
          <p class="text-slate-500 text-lg max-w-2xl mx-auto">从签证到落地，云途陪你走完出境旅行的每一步</p>
        </div>

        <div class="grid lg:grid-cols-3 gap-8">
          <div v-for="(f, i) in features" :key="i" class="reveal group card overflow-hidden hover:shadow-2xl hover:shadow-brand-100 transition-all duration-500 hover:-translate-y-2">
            <div class="relative h-56 overflow-hidden">
              <img :src="f.img" :alt="f.title" class="w-full h-full object-cover group-hover:scale-110 transition-transform duration-700" loading="lazy" />
              <div class="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent" />
              <div :class="['absolute top-4 left-4 w-12 h-12 rounded-xl bg-gradient-to-br flex items-center justify-center shadow-lg', f.color]">
                <component :is="f.icon" class="w-6 h-6 text-white" />
              </div>
            </div>
            <div class="p-6">
              <h3 class="text-xl font-bold text-slate-900 mb-2">{{ f.title }}</h3>
              <p class="text-slate-500 leading-relaxed">{{ f.desc }}</p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 旅行场景 -->
    <section id="scenes" class="py-24 bg-gradient-to-b from-slate-50 to-white">
      <div class="max-w-7xl mx-auto px-5 lg:px-8">
        <div class="text-center mb-16 reveal">
          <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-brand-50 text-brand-600 text-sm font-medium mb-4">
            <Globe class="w-4 h-4" /> 世界那么大
          </div>
          <h2 class="text-4xl md:text-5xl font-black text-slate-900 mb-4">下一站，去哪里？</h2>
          <p class="text-slate-500 text-lg max-w-2xl mx-auto">从热带海岛到雪山之巅，云途带你轻松抵达</p>
        </div>

        <div class="grid grid-cols-2 md:grid-cols-3 gap-4">
          <div v-for="(img, i) in scenes" :key="i"
               class="reveal group relative overflow-hidden rounded-2xl aspect-[4/5] cursor-pointer"
               :class="[i === 0 ? 'md:row-span-2 md:aspect-auto' : '']">
            <img :src="img" class="w-full h-full object-cover group-hover:scale-110 transition-transform duration-700" loading="lazy" />
            <div class="absolute inset-0 bg-gradient-to-t from-black/60 via-transparent to-transparent opacity-0 group-hover:opacity-100 transition" />
          </div>
        </div>
      </div>
    </section>

    <!-- 用户口碑 -->
    <section class="py-24 bg-white">
      <div class="max-w-6xl mx-auto px-5">
        <div class="text-center mb-16 reveal">
          <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-brand-50 text-brand-600 text-sm font-medium mb-4">
            <Award class="w-4 h-4" /> 用户说
          </div>
          <h2 class="text-4xl md:text-5xl font-black text-slate-900">超过 50 万旅行者的选择</h2>
        </div>

        <div class="grid md:grid-cols-3 gap-6">
          <div v-for="(t, i) in testimonials" :key="i" class="reveal card p-8 hover:shadow-xl transition">
            <div class="flex text-amber-400 mb-4">★★★★★</div>
            <p class="text-slate-700 leading-relaxed mb-6">&ldquo;{{ t.text }}&rdquo;</p>
            <div class="flex items-center gap-3">
              <img :src="t.avatar" :alt="t.name" class="w-12 h-12 rounded-full object-cover border-2 border-brand-100" />
              <div>
                <div class="font-semibold text-slate-900">{{ t.name }}</div>
                <div class="text-sm text-slate-500">{{ t.from }}</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 邀友有礼 CTA -->
    <section id="invite" class="py-24 relative overflow-hidden">
      <div class="absolute inset-0 bg-brand-gradient" />
      <div class="absolute inset-0 overflow-hidden">
        <div class="absolute top-0 right-0 w-96 h-96 bg-white/10 rounded-full blur-3xl" />
        <div class="absolute bottom-0 left-0 w-80 h-80 bg-cyan-400/20 rounded-full blur-3xl animate-float" />
      </div>

      <div class="relative max-w-4xl mx-auto px-5 text-center">
        <div class="reveal">
          <Users class="w-16 h-16 text-white mx-auto mb-6" />
          <h2 class="text-4xl md:text-6xl font-black text-white mb-6">
            邀好友，一起去云途
          </h2>
          <p class="text-xl text-white/80 mb-4">每成功邀请一位好友注册云途</p>
          <div class="inline-block relative mb-10">
            <div class="text-7xl md:text-8xl font-black text-white animate-count-up">
              ¥20
            </div>
            <div class="text-white/70 text-lg mt-1">现金激励 · 每周结算</div>
          </div>
          <div class="flex flex-col sm:flex-row gap-4 justify-center">
            <button @click="router.push('/inviter')"
                    class="px-10 py-4 rounded-full font-bold text-lg bg-white text-brand-700 hover:bg-brand-50 active:scale-[0.98] transition-all shadow-2xl">
              <Gift class="inline w-5 h-5 mr-2 -mt-1" />立即开始邀请
            </button>
          </div>
        </div>
      </div>
    </section>

    <!-- 底部 -->
    <footer class="bg-slate-900 text-slate-400 py-12">
      <div class="max-w-7xl mx-auto px-5 text-center">
        <div class="flex items-center justify-center gap-2 mb-4">
          <div class="w-8 h-8 rounded-lg bg-brand-600 flex items-center justify-center">
            <Plane class="w-4 h-4 text-white" />
          </div>
          <span class="text-white font-bold text-lg">云途</span>
        </div>
        <p class="text-sm">© 2026 云途旅行. 去世界每一个想去的地方.</p>
      </div>
    </footer>
  </div>
</template>
