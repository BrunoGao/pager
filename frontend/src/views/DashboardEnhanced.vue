<template>
  <div class="dashboard-enhanced">
    <!-- 背景渐变层 -->
    <div class="bg-gradient">
      <div class="floating-orbs">
        <div class="orb orb-1"></div>
        <div class="orb orb-2"></div>
        <div class="orb orb-3"></div>
      </div>
    </div>

    <!-- AI助理悬浮按钮 -->
    <div class="ai-assistant-fab" @click="toggleAiAssistant">
      <div class="ai-fab-icon">🤖</div>
      <div class="ai-fab-pulse"></div>
    </div>

    <div class="dashboard-container">
      <!-- 顶部用户信息区 -->
      <header class="top-header">
        <div class="user-section">
          <div class="user-avatar">
            <div class="avatar-circle">{{ currentUser?.username?.charAt(0)?.toUpperCase() || '学' }}</div>
            <div class="avatar-level">Lv.{{ userLevel }}</div>
          </div>
          <div class="user-info">
            <h1 class="welcome-title">{{ getGreeting() }}，{{ currentUser?.username || '学习者' }}</h1>
            <p class="welcome-subtitle">🔥 连续学习 {{ learningStreak }} 天 · 保持学习热情！</p>
          </div>
        </div>
        <div class="header-actions">
          <button @click="logout" class="logout-btn">
            <span class="btn-icon">🚪</span>
            退出登录
          </button>
        </div>
      </header>

      <!-- 信息概览区 - 四板块 -->
      <div class="info-overview-grid">
        <!-- 1️⃣ 学习总览卡 -->
        <div class="overview-card today-overview">
          <div class="overview-header-compact">
            <h3 class="overview-title">🧠 今日学习总览</h3>
          </div>
          <div class="today-stats-compact">
            <div class="stat-compact">
              <span class="stat-icon-sm">⏱️</span>
              <div class="stat-data">
                <div class="stat-value-sm">{{ todayStats.studyTime }}<span class="unit-sm">分钟</span></div>
                <div class="stat-label-sm">学习时长</div>
              </div>
            </div>
            <div class="stat-compact">
              <span class="stat-icon-sm">✅</span>
              <div class="stat-data">
                <div class="stat-value-sm">{{ todayStats.completedExercises }}<span class="unit-sm">题</span></div>
                <div class="stat-label-sm">已完成</div>
              </div>
            </div>
            <div class="stat-compact">
              <span class="stat-icon-sm">🎯</span>
              <div class="stat-data">
                <div class="stat-value-sm">{{ todayStats.accuracy }}<span class="unit-sm">%</span></div>
                <div class="stat-label-sm">准确率</div>
              </div>
            </div>
          </div>
          <div class="level-badge-container">
            <div class="level-badge-mini">
              <span class="badge-icon">⭐</span>
              <span>Lv.{{ userLevel }}</span>
            </div>
            <div class="streak-badge-mini">
              <span class="badge-icon">🔥</span>
              <span>{{ learningStreak }}天</span>
            </div>
          </div>
        </div>

        <!-- 2️⃣ 课程表 + 考试倒计时 -->
        <div class="overview-card schedule-card">
          <div class="overview-header-compact">
            <h3 class="overview-title">📅 日程安排</h3>
          </div>
          <div class="upcoming-events">
            <div class="event-item" v-for="event in upcomingEvents" :key="event.id">
              <div class="event-time">{{ event.time }}</div>
              <div class="event-content">
                <div class="event-title">{{ event.title }}</div>
                <div class="event-type" :class="event.type">{{ event.typeLabel }}</div>
              </div>
            </div>
          </div>
          <div class="exam-countdown" v-if="nextExam">
            <div class="countdown-label">距离{{ nextExam.name }}还有</div>
            <div class="countdown-value">{{ nextExam.daysLeft }}<span class="countdown-unit">天</span></div>
          </div>
        </div>

        <!-- 3️⃣ 学习计划摘要 -->
        <div class="overview-card plan-card">
          <div class="overview-header-compact">
            <h3 class="overview-title">🎯 学习计划</h3>
          </div>
          <div class="plan-progress">
            <div class="plan-stat">
              <span class="plan-label">本周目标</span>
              <span class="plan-value">{{ weeklyGoal.current }}/{{ weeklyGoal.target }}题</span>
            </div>
            <div class="progress-bar-wrapper">
              <div class="progress-bar-fill" :style="{ width: getWeeklyProgress() + '%' }"></div>
            </div>
            <div class="plan-percentage">{{ getWeeklyProgress() }}%</div>
          </div>
          <div class="today-tasks">
            <div class="task-item" v-for="task in todayTasks" :key="task.id">
              <span class="task-checkbox" :class="{ completed: task.completed }">{{ task.completed ? '✓' : '' }}</span>
              <span class="task-text" :class="{ completed: task.completed }">{{ task.text }}</span>
            </div>
          </div>
        </div>

        <!-- 4️⃣ 动态通知栏 -->
        <div class="overview-card notification-card">
          <div class="overview-header-compact">
            <h3 class="overview-title">🔥 今日重点</h3>
          </div>
          <div class="notifications-list">
            <div class="notification-item" v-for="notif in aiNotifications" :key="notif.id">
              <span class="notif-icon">{{ notif.icon }}</span>
              <span class="notif-text">{{ notif.text }}</span>
            </div>
          </div>
        </div>
      </div>

      <!-- 学习效率洞察中心 -->
      <LearningInsightSection 
        :dashboard-stats="dashboardStats"
        :today-stats="todayStats"
        :today-accuracy="todayAccuracy"
        :mastered-count="masteredCount"
        :subject-data="subjectData"
        @go-to-review="goToTodayReview"
      />

      <!-- AI学习建议区 -->
      <div class="ai-suggestions-section">
        <div class="suggestions-header">
          <h2 class="suggestions-title">🤖 AI学习建议</h2>
          <button @click="refreshSuggestions" class="refresh-btn" :disabled="aiLoading">
            <span v-if="!aiLoading">🔄</span>
            <span v-else>⏳</span>
          </button>
        </div>
        <!-- 水平滚动的AI建议卡片 -->
        <div class="suggestions-carousel">
          <div class="suggestions-track">
            <div v-for="suggestion in aiSuggestions" :key="suggestion.id" class="suggestion-card" @click="applySuggestion(suggestion)">
              <div class="suggestion-icon">{{ suggestion.icon }}</div>
              <div class="suggestion-content">
                <h4 class="suggestion-title">{{ suggestion.title }}</h4>
                <p class="suggestion-description">{{ suggestion.description }}</p>
                <div class="suggestion-meta">
                  <span class="meta-item">{{ suggestion.duration }}</span>
                  <span class="meta-item">{{ suggestion.difficulty }}</span>
                </div>
              </div>
              <div class="suggestion-action">
                <span class="action-arrow">→</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- AI助理侧边栏 -->
    <transition name="slide-right">
      <div v-if="showAiAssistant" class="ai-assistant-overlay" @click="showAiAssistant = false">
        <div class="ai-assistant-sidebar" @click.stop>
          <div class="ai-sidebar-header">
            <div class="ai-avatar-large">🤖</div>
            <div class="ai-info">
              <h3>AI学习助理</h3>
              <p>你的智能学习伙伴</p>
            </div>
            <button @click="showAiAssistant = false" class="close-btn">✕</button>
          </div>

          <div class="ai-content">
            <div class="quick-actions">
              <h4>🚀 快速操作</h4>
              <div class="quick-buttons">
                <button @click="askQuestion('今天学什么？')" class="quick-btn">
                  📅 今日计划
                </button>
                <button @click="askQuestion('分析我的薄弱点')" class="quick-btn">
                  📊 薄弱分析
                </button>
                <button @click="askQuestion('推荐学习资料')" class="quick-btn">
                  📚 资料推荐
                </button>
              </div>
            </div>

            <div class="ai-chat">
              <h4>💬 智能问答</h4>
              <div class="chat-messages" ref="chatMessages">
                <div v-for="message in chatMessages" :key="message.id" class="message" :class="message.type">
                  <div class="message-avatar">{{ message.type === 'user' ? '👤' : '🤖' }}</div>
                  <div class="message-content">{{ message.content }}</div>
                </div>
              </div>
              <div class="chat-input">
                <input
                  v-model="aiInput"
                  @keyup.enter="sendAiMessage"
                  placeholder="问我任何学习问题..."
                  class="ai-input-field"
                  :disabled="aiLoading"
                />
                <button @click="sendAiMessage" class="send-btn" :disabled="aiLoading">
                  {{ aiLoading ? '⏳' : '📤' }}
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </transition>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted, nextTick, watch } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElNotification } from 'element-plus'
import * as echarts from 'echarts'
import { useAuthStore } from '../stores/auth'
import api from '../services/api'
import LearningInsightSection from '../components/LearningInsightSection.vue'

const router = useRouter()
const authStore = useAuthStore()

// 响应式数据
const loading = ref(false)
const aiLoading = ref(false)
const showAiAssistant = ref(false)
const aiInput = ref('')
const selectedPeriod = ref('week')
const chatMessages = ref([
  {
    id: 1,
    type: 'ai',
    content: '你好！我是你的AI学习助理，可以帮你制定学习计划、解答问题、分析错题。有什么可以帮助你的吗？'
  }
])

// 学习数据
const todayStats = ref({
  studyTime: 45,
  completedExercises: 12,
  accuracy: 88
})

const dashboardStats = ref({
  papers_count: 0,
  mistakes_count: 0,
  due_reviews: 0,
  subject_stats: {}
})

// 成就数据
const learningStreak = ref(7)
const userLevel = ref(5)
const weeklyStudyTime = ref(366)
const todayAccuracy = ref(88)
const masteredCount = ref(89)

// 用户进度
const userProgress = ref({
  weeklyMinutes: 366,
  rankPercent: 78
})

// 学科数据
const subjectData = ref([
  { name: '数学', icon: '📐', count: 45 },
  { name: '英语', icon: '🔤', count: 38 },
  { name: '物理', icon: '🔬', count: 28 },
  { name: '化学', icon: '⚗️', count: 22 }
])

// 新增：日程事件数据
const upcomingEvents = ref([
  { id: 1, time: '今天 14:00', title: '数学复习', type: 'study', typeLabel: '学习' },
  { id: 2, time: '今天 16:30', title: '英语单词', type: 'study', typeLabel: '学习' },
  { id: 3, time: '明天 09:00', title: '物理测试', type: 'exam', typeLabel: '考试' }
])

// 新增：考试倒计时
const nextExam = ref({
  name: '期中考试',
  daysLeft: 15
})

// 新增：学习计划数据
const weeklyGoal = ref({
  current: 68,
  target: 100
})

const todayTasks = ref([
  { id: 1, text: '完成数学函数练习', completed: true },
  { id: 2, text: '复习英语词汇20个', completed: true },
  { id: 3, text: '物理错题回顾', completed: false }
])

// 新增：AI通知数据
const aiNotifications = ref([
  { id: 1, icon: '📌', text: '今日重点回顾：二次函数图像变换' },
  { id: 2, icon: '⏰', text: '有12道错题待复习' },
  { id: 3, icon: '🎯', text: '数学准确率提升5%，继续保持！' }
])

// AI建议数据
const aiSuggestions = ref([
  {
    id: 1,
    icon: '📐',
    title: '函数单元复习',
    description: '复习二次函数和指数函数，重点练习图像变换题目',
    duration: '30分钟',
    difficulty: '中等',
    action: () => goToFunctionReview()
  },
  {
    id: 2,
    icon: '🔬',
    title: '物理错题回顾',
    description: '复习牛顿定律相关错题，重点关注受力分析',
    duration: '25分钟',
    difficulty: '较难',
    action: () => goToPhysicsReview()
  },
  {
    id: 3,
    icon: '🧮',
    title: '数学计算专项',
    description: '强化基本运算能力，提升解题准确率',
    duration: '20分钟',
    difficulty: '简单',
    action: () => goToMathPractice()
  }
])

// 计算属性
const currentUser = computed(() => {
  return authStore.user || { username: '学习者' }
})

// 问候语函数
const getGreeting = () => {
  const hour = new Date().getHours()
  if (hour < 6) return '夜深了'
  if (hour < 12) return '早上好'
  if (hour < 14) return '中午好'
  if (hour < 18) return '下午好'
  return '晚上好'
}

// 今日学习目标
const getTodayGoal = () => {
  const goals = [
    '完成数学函数专题练习，提升解题速度',
    '背诵20个英语核心词汇，掌握用法',
    '复习物理力学知识点，整理错题',
    '完成化学方程式配平练习',
    '阅读一篇英语短文，提升理解能力'
  ]
  const dayIndex = new Date().getDay()
  return goals[dayIndex] || goals[0]
}

// 目标进度
const getGoalProgress = () => {
  // 基于今日学习时长计算进度（目标60分钟）
  return Math.min(Math.round((todayStats.value.studyTime / 60) * 100), 100)
}

// 本周目标进度
const getWeeklyProgress = () => {
  return Math.min(Math.round((weeklyGoal.value.current / weeklyGoal.value.target) * 100), 100)
}

// 数字动画
const animateNumbers = () => {
  const numbers = document.querySelectorAll('.stat-number')
  numbers.forEach(number => {
    const targetValue = parseInt(number.getAttribute('data-value'))
    let currentValue = 0
    const increment = targetValue / 50
    const timer = setInterval(() => {
      currentValue += increment
      if (currentValue >= targetValue) {
        currentValue = targetValue
        clearInterval(timer)
      }
      number.textContent = Math.round(currentValue)
    }, 30)
  })
}

// 初始化趋势图
const initTrendChart = () => {
  const chartDom = document.getElementById('trend-chart')
  if (!chartDom) return

  // 销毁已存在的图表实例
  if (window.trendChartInstance) {
    window.trendChartInstance.dispose()
  }

  window.trendChartInstance = echarts.init(chartDom)

  // 生成日期标签
  const dates = []
  const today = new Date()
  for (let i = 6; i >= 0; i--) {
    const date = new Date(today)
    date.setDate(date.getDate() - i)
    dates.push(`${date.getMonth() + 1}/${date.getDate()}`)
  }

  // 学习数据
  const studyData = [45, 60, 30, 90, 75, 120, todayStats.value.studyTime]
  const accuracyData = [75, 82, 68, 88, 92, 85, todayAccuracy.value]

  const option = {
    backgroundColor: 'transparent',
    animation: true,
    animationDuration: 2000,
    animationEasing: 'cubicOut',

    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(30, 41, 59, 0.9)',
      borderColor: 'rgba(88, 197, 165, 0.3)',
      textStyle: {
        color: '#ECEFF4'
      },
      axisPointer: {
        lineStyle: {
          color: 'rgba(88, 197, 165, 0.4)'
        }
      }
    },

    grid: {
      left: '3%',
      right: '4%',
      bottom: '3%',
      top: '10%',
      containLabel: true
    },

    xAxis: {
      type: 'category',
      data: dates,
      axisLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.4)'
        }
      },
      axisLabel: {
        color: '#8892A0',
        fontSize: 12
      },
      splitLine: {
        show: false
      }
    },

    yAxis: {
      type: 'value',
      axisLine: {
        show: false
      },
      axisTick: {
        show: false
      },
      axisLabel: {
        color: '#8892A0',
        fontSize: 12
      },
      splitLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.15)',
          type: 'dashed'
        }
      }
    },

    series: [
      {
        name: '学习时长',
        type: 'line',
        data: studyData,
        smooth: true,
        lineStyle: {
          width: 3,
          color: '#58C5A5',
          shadowColor: 'rgba(88, 197, 165, 0.4)',
          shadowBlur: 8
        },
        areaStyle: {
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 0,
            y2: 1,
            colorStops: [
              {
                offset: 0,
                color: 'rgba(88, 197, 165, 0.3)'
              },
              {
                offset: 1,
                color: 'rgba(88, 197, 165, 0.05)'
              }
            ]
          }
        },
        itemStyle: {
          color: '#58C5A5',
          borderColor: '#fff',
          borderWidth: 2
        }
      }
    ]
  }

  window.trendChartInstance.setOption(option)

  // 响应式处理
  const resizeChart = () => {
    if (window.trendChartInstance) {
      window.trendChartInstance.resize()
    }
  }

  window.addEventListener('resize', resizeChart)
}

// 刷新AI建议
const refreshSuggestions = async () => {
  aiLoading.value = true
  try {
    // 模拟API调用
    await new Promise(resolve => setTimeout(resolve, 1000))
    ElNotification({
      title: '✨ AI建议已更新',
      message: '基于你的学习进度，AI助理生成了新的学习建议',
      type: 'success',
      duration: 2000
    })
  } catch (error) {
    console.error('刷新建议失败:', error)
  } finally {
    aiLoading.value = false
  }
}

// 应用AI建议
const applySuggestion = (suggestion) => {
  ElNotification({
    title: '🚀 开始学习',
    message: `正在进入${suggestion.title}...`,
    type: 'info',
    duration: 1500
  })

  setTimeout(() => {
    if (suggestion.action) {
      suggestion.action()
    }
  }, 1000)
}

// AI助理功能
const toggleAiAssistant = () => {
  showAiAssistant.value = !showAiAssistant.value
}

const askQuestion = (question) => {
  aiInput.value = question
  sendAiMessage()
}

const sendAiMessage = async () => {
  if (!aiInput.value.trim() || aiLoading.value) return

  const userMessage = {
    id: Date.now(),
    type: 'user',
    content: aiInput.value
  }

  chatMessages.value.push(userMessage)
  const question = aiInput.value
  aiInput.value = ''
  aiLoading.value = true

  // 模拟AI回复
  await new Promise(resolve => setTimeout(resolve, 1500))

  const aiReply = {
    id: Date.now() + 1,
    type: 'ai',
    content: generateAiResponse(question)
  }

  chatMessages.value.push(aiReply)
  aiLoading.value = false

  // 滚动到底部
  nextTick(() => {
    const chatContainer = document.querySelector('.chat-messages')
    if (chatContainer) {
      chatContainer.scrollTop = chatContainer.scrollHeight
    }
  })
}

const generateAiResponse = (question) => {
  const responses = {
    '今天学什么？': '根据你的学习进度，建议今天重点复习数学函数和英语词汇。你已经连续学习7天了，继续保持这个势头！',
    '分析我的薄弱点': '从你的错题数据来看，物理力学和数学函数是你的薄弱环节。建议增加这两部分的练习。',
    '推荐学习资料': '推荐你使用《五年高考三年模拟》数学分册，以及百词斩App来巩固英语词汇。'
  }

  return responses[question] || '这是一个很好的问题！让我为你分析一下学习情况并提供个性化建议。'
}

// 更新数据
const updateData = async () => {
  loading.value = true
  try {
    await fetchDashboardStats()
    initTrendChart()
  } catch (error) {
    console.error('更新数据失败:', error)
  } finally {
    loading.value = false
  }
}

// 页面跳转函数
const logout = () => {
  authStore.logout()
  router.push('/login')
}

const showDetailedStats = () => {
  ElNotification({
    title: '📊 详细分析',
    message: '正在生成你的详细学习报告...',
    type: 'info',
    duration: 1500
  })
}

const goToTodayReview = () => {
  router.push('/review')
}

const goToFunctionReview = () => {
  router.push('/subjects/math')
}

const goToPhysicsReview = () => {
  router.push('/subjects/physics')
}

const goToMathPractice = () => {
  router.push('/subjects/math')
}

// 获取仪表板数据
const fetchDashboardStats = async () => {
  try {
    const response = await api.get('/dashboard')
    dashboardStats.value = response.data

    // 更新今日统计数据
    todayStats.value = {
      studyTime: Math.floor(Math.random() * 60) + 30,
      completedExercises: Math.floor(Math.random() * 20) + 5,
      accuracy: Math.floor(Math.random() * 20) + 75
    }
    
    // 同步更新 todayAccuracy
    todayAccuracy.value = todayStats.value.accuracy
  } catch (error) {
    console.error('获取仪表板数据失败:', error)
    // 使用模拟数据作为fallback
    dashboardStats.value = {
      papers_count: 15,
      mistakes_count: 89,
      due_reviews: 12,
      subject_stats: {}
    }
    // 确保fallback数据也有效
    todayStats.value = {
      studyTime: 45,
      completedExercises: 12,
      accuracy: 88
    }
    todayAccuracy.value = 88
  }
}

// 生命周期
onMounted(async () => {
  await fetchDashboardStats()
  await nextTick()

  // 初始化图表
  setTimeout(() => {
    initTrendChart()
    animateNumbers()
  }, 500)
})

// 监听窗口大小变化
window.addEventListener('resize', () => {
  if (window.trendChartInstance) {
    window.trendChartInstance.resize()
  }
})
</script>

<style scoped>
/* 总体布局 */
.dashboard-enhanced {
  min-height: 100vh;
  position: relative;
  overflow-x: hidden;
  font-family: 'SF Pro Display', -apple-system, BlinkMacSystemFont, sans-serif;
}

/* 布局比例调整 */
.dashboard-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
  position: relative;
  z-index: 1;
}

/* 响应式优化 */
@media (max-width: 1024px) {
  .info-overview-grid {
    grid-template-columns: 1fr;
  }

  .data-cards-grid {
    grid-template-columns: 1fr;
  }

  .data-card.large {
    grid-column: span 1;
  }

  .suggestions-track {
    padding-left: 10px;
    padding-right: 60px; /* 为AI按钮留出空间 */
  }
}

@media (max-width: 768px) {
  .dashboard-container {
    padding: 16px;
  }

  .top-header {
    flex-direction: column;
    gap: 16px;
    padding: 20px;
  }

  .info-overview-grid {
    grid-template-columns: 1fr;
    gap: 16px;
  }

  .today-stats-compact {
    flex-direction: column;
    gap: 12px;
  }

  .core-stats {
    flex-direction: column;
    gap: 12px;
  }

  .stat-divider {
    width: 100%;
    height: 1px;
  }

  .overview-header {
    flex-direction: column;
    gap: 16px;
    align-items: flex-start;
  }

  .ai-assistant-fab {
    width: 50px;
    height: 50px;
    bottom: 20px;
    right: 20px;
  }

  .ai-fab-icon {
    font-size: 20px;
  }

  .suggestions-track {
    padding-left: 10px;
    padding-right: 60px;
  }
}

@media (max-width: 480px) {
  .section-header {
    flex-direction: column;
    gap: 12px;
    align-items: flex-start;
  }

  .overview-card {
    padding: 16px;
  }

  .data-card {
    padding: 16px;
  }

  .suggestion-card {
    min-width: 280px;
    padding: 16px;
  }

  .stat-compact {
    flex-direction: column;
    align-items: flex-start;
  }
}

/* 背景层 - 优化渐变 */
.bg-gradient {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg,
    #0f172a 0%,
    #1e293b 25%,
    #334155 50%,
    #1e293b 75%,
    #0f172a 100%
  );
  z-index: -2;
}

/* 玻璃拟态通用样式 */
.glass-effect {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 16px;
}

.floating-orbs {
  position: fixed;
  width: 100%;
  height: 100%;
  z-index: -1;
}

.orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(40px);
  opacity: 0.6;
  animation: float 6s ease-in-out infinite;
}

.orb-1 {
  width: 300px;
  height: 300px;
  background: radial-gradient(circle, rgba(88, 197, 165, 0.3), transparent);
  top: -150px;
  right: -100px;
  animation-delay: 0s;
}

.orb-2 {
  width: 200px;
  height: 200px;
  background: radial-gradient(circle, rgba(96, 165, 250, 0.25), transparent);
  bottom: 100px;
  left: -80px;
  animation-delay: 2s;
}

.orb-3 {
  width: 250px;
  height: 250px;
  background: radial-gradient(circle, rgba(168, 230, 207, 0.2), transparent);
  top: 50%;
  right: -125px;
  animation-delay: 4s;
}

@keyframes float {
  0%, 100% { transform: translateY(0px) rotate(0deg); }
  50% { transform: translateY(-20px) rotate(180deg); }
}

/* AI助理悬浮按钮 */
.ai-assistant-fab {
  position: fixed;
  bottom: 30px;
  right: 30px;
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, #58C5A5, #48B885);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 8px 24px rgba(88, 197, 165, 0.4);
  transition: all 0.3s ease;
  z-index: 1000;
}

.ai-assistant-fab:hover {
  transform: scale(1.1);
  box-shadow: 0 12px 32px rgba(88, 197, 165, 0.6);
}

.ai-fab-icon {
  font-size: 24px;
  color: white;
  z-index: 2;
}

.ai-fab-pulse {
  position: absolute;
  width: 100%;
  height: 100%;
  border-radius: 50%;
  background: inherit;
  animation: pulse 2s infinite;
}

@keyframes pulse {
  0% { transform: scale(1); opacity: 1; }
  50% { transform: scale(1.1); opacity: 0.7; }
  100% { transform: scale(1); opacity: 1; }
}

/* 主容器 */
.dashboard-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
  position: relative;
  z-index: 1;
}

/* 顶部用户信息区 */
.top-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 20px;
  padding: 24px 32px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
}

.user-section {
  display: flex;
  align-items: center;
  gap: 20px;
}

.user-avatar {
  position: relative;
}

.avatar-circle {
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, #58C5A5, #48B885);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  font-weight: bold;
  color: white;
  box-shadow: 0 4px 16px rgba(88, 197, 165, 0.4);
}

.avatar-level {
  position: absolute;
  bottom: -8px;
  right: -8px;
  background: rgba(255, 255, 255, 0.2);
  backdrop-filter: blur(10px);
  color: #A8E6CF;
  font-size: 12px;
  font-weight: 600;
  padding: 2px 6px;
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.user-info h1 {
  margin: 0;
  font-size: 28px;
  font-weight: 700;
  color: #ECEFF4;
  text-shadow: 0 0 20px rgba(168, 230, 207, 0.3);
}

.welcome-subtitle {
  margin: 8px 0 0 0;
  font-size: 16px;
  color: #8892A0;
  font-weight: 500;
}

.logout-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: rgba(239, 68, 68, 0.2);
  color: #f87171;
  border: 1px solid rgba(239, 68, 68, 0.3);
  padding: 12px 20px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.logout-btn:hover {
  background: rgba(239, 68, 68, 0.3);
  transform: translateY(-2px);
}

/* 信息概览区 - 四板块网格 */
.info-overview-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 20px;
  margin-bottom: 32px;
}

.overview-card {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 16px;
  padding: 20px;
  transition: all 0.3s ease;
}

.overview-card:hover {
  background: rgba(255, 255, 255, 0.12);
  transform: translateY(-2px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.2);
}

.overview-header-compact {
  margin-bottom: 16px;
}

.overview-title {
  margin: 0;
  font-size: 16px;
  font-weight: 600;
  color: #ECEFF4;
}

/* 1️⃣ 今日学习总览卡 */
.today-stats-compact {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 16px;
}

.stat-compact {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1;
}

.stat-icon-sm {
  font-size: 24px;
}

.stat-data {
  display: flex;
  flex-direction: column;
}

.stat-value-sm {
  font-size: 20px;
  font-weight: 700;
  color: #58C5A5;
  line-height: 1;
}

.unit-sm {
  font-size: 12px;
  color: #8892A0;
  font-weight: 500;
  margin-left: 2px;
}

.stat-label-sm {
  font-size: 11px;
  color: #8892A0;
  margin-top: 4px;
}

.level-badge-container {
  display: flex;
  gap: 8px;
}

.level-badge-mini,
.streak-badge-mini {
  display: flex;
  align-items: center;
  gap: 4px;
  background: rgba(255, 255, 255, 0.1);
  padding: 4px 10px;
  border-radius: 12px;
  font-size: 12px;
  color: #A8E6CF;
  font-weight: 600;
}

.badge-icon {
  font-size: 14px;
}

/* 2️⃣ 日程安排卡 */
.upcoming-events {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-bottom: 12px;
}

.event-item {
  display: flex;
  gap: 12px;
  align-items: center;
}

.event-time {
  font-size: 11px;
  color: #8892A0;
  min-width: 70px;
}

.event-content {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1;
}

.event-title {
  font-size: 13px;
  color: #ECEFF4;
}

.event-type {
  font-size: 10px;
  padding: 2px 6px;
  border-radius: 4px;
  font-weight: 500;
}

.event-type.study {
  background: rgba(88, 197, 165, 0.2);
  color: #58C5A5;
}

.event-type.exam {
  background: rgba(239, 68, 68, 0.2);
  color: #f87171;
}

.exam-countdown {
  background: rgba(239, 68, 68, 0.1);
  border: 1px solid rgba(239, 68, 68, 0.2);
  border-radius: 12px;
  padding: 12px;
  text-align: center;
}

.countdown-label {
  font-size: 11px;
  color: #8892A0;
  margin-bottom: 4px;
}

.countdown-value {
  font-size: 24px;
  font-weight: 700;
  color: #f87171;
  line-height: 1;
}

.countdown-unit {
  font-size: 14px;
  margin-left: 4px;
}

/* 3️⃣ 学习计划卡 */
.plan-progress {
  margin-bottom: 16px;
}

.plan-stat {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.plan-label {
  font-size: 12px;
  color: #8892A0;
}

.plan-value {
  font-size: 14px;
  color: #58C5A5;
  font-weight: 600;
}

.progress-bar-wrapper {
  height: 6px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 3px;
  overflow: hidden;
  margin-bottom: 6px;
}

.progress-bar-fill {
  height: 100%;
  background: linear-gradient(90deg, #58C5A5, #48B885);
  border-radius: 3px;
  transition: width 1s ease;
}

.plan-percentage {
  font-size: 11px;
  color: #58C5A5;
  font-weight: 600;
  text-align: right;
}

.today-tasks {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.task-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
}

.task-checkbox {
  width: 16px;
  height: 16px;
  border: 2px solid rgba(255, 255, 255, 0.2);
  border-radius: 4px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 10px;
  color: white;
  flex-shrink: 0;
}

.task-checkbox.completed {
  background: #58C5A5;
  border-color: #58C5A5;
}

.task-text {
  color: #ECEFF4;
}

.task-text.completed {
  text-decoration: line-through;
  color: #8892A0;
}

/* 4️⃣ 动态通知卡 */
.notifications-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.notification-item {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  padding: 8px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
}

.notif-icon {
  font-size: 16px;
  flex-shrink: 0;
}

.notif-text {
  font-size: 12px;
  color: #ECEFF4;
  line-height: 1.4;
}

/* 学习概览主卡片 */
.main-overview-card {
  background: rgba(30, 41, 59, 0.6);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 24px;
  padding: 32px;
  margin-bottom: 32px;
  box-shadow: 0 16px 40px rgba(0, 0, 0, 0.2);
}

.overview-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 32px;
}

.level-progress-main {
  flex: 1;
}

.level-badge {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}

.level-text {
  background: linear-gradient(135deg, #58C5A5, #48B885);
  color: white;
  font-size: 18px;
  font-weight: 600;
  padding: 8px 16px;
  border-radius: 20px;
  box-shadow: 0 4px 16px rgba(88, 197, 165, 0.4);
}

.level-fire {
  font-size: 24px;
  animation: bounce 2s infinite;
}

@keyframes bounce {
  0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
  40% { transform: translateY(-10px); }
  60% { transform: translateY(-5px); }
}

.level-badge {
  background: linear-gradient(135deg, #00e0ff, #45ff9d);
  color: #0f172a;
  font-weight: 600;
  padding: 6px 14px;
  border-radius: 20px;
  box-shadow: 0 0 12px rgba(0, 255, 204, 0.6);
  display: inline-flex;
  align-items: center;
  gap: 6px;
  animation: pulse 2s infinite;
}

@keyframes pulse {
  0%, 100% { box-shadow: 0 0 8px rgba(0,255,204,0.5); }
  50% { box-shadow: 0 0 16px rgba(0,255,204,0.9); }
}

.badge-glow {
  background: linear-gradient(135deg, #00e0ff, #45ff9d);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  font-weight: 700;
}

/* 卡片玻璃拟态效果 */
.data-card {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.progress-info {
  display: flex;
  align-items: center;
  gap: 16px;
}

.progress-bar-main {
  flex: 1;
  height: 8px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  overflow: hidden;
}

.progress-fill-animated {
  height: 100%;
  background: linear-gradient(90deg, #58C5A5, #48B885, #58C5A5);
  background-size: 200% 100%;
  animation: progressMove 3s ease-in-out infinite;
  border-radius: 4px;
  transition: width 1s ease;
}

@keyframes progressMove {
  0% { background-position: 0% 50%; }
  50% { background-position: 100% 50%; }
  100% { background-position: 0% 50%; }
}

.progress-text {
  color: #8892A0;
  font-size: 14px;
  font-weight: 500;
  min-width: 140px;
}

.action-btn {
  background: rgba(88, 197, 165, 0.2);
  color: #58C5A5;
  border: 1px solid rgba(88, 197, 165, 0.3);
  padding: 12px 20px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.action-btn:hover {
  background: rgba(88, 197, 165, 0.3);
  transform: translateY(-2px);
}

/* 核心统计数据 */
.core-stats {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 20px;
  margin-bottom: 32px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  flex: 1;
  padding: 20px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  transition: all 0.3s ease;
}

.stat-item:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateY(-4px);
}

.stat-icon {
  font-size: 32px;
  margin-bottom: 12px;
}

.stat-content {
  text-align: center;
}

.stat-number {
  font-size: 36px;
  font-weight: 700;
  color: #58C5A5;
  text-shadow: 0 0 20px rgba(88, 197, 165, 0.4);
  margin-bottom: 4px;
}

.stat-unit {
  font-size: 14px;
  color: #8892A0;
  font-weight: 500;
  margin-bottom: 8px;
}

.stat-label {
  font-size: 16px;
  color: #ECEFF4;
  font-weight: 600;
}

.stat-divider {
  width: 1px;
  height: 80px;
  background: linear-gradient(to bottom, transparent, rgba(255, 255, 255, 0.1), transparent);
}

/* 学习小目标 Widget */
.learning-goals {
  background: rgba(168, 230, 207, 0.1);
  border: 1px solid rgba(168, 230, 207, 0.2);
  border-radius: 16px;
  padding: 20px;
}

.goal-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}

.goal-icon {
  font-size: 20px;
}

.goal-title {
  font-size: 18px;
  font-weight: 600;
  color: #A8E6CF;
}

.goal-text {
  color: #ECEFF4;
  font-size: 16px;
  margin-bottom: 16px;
  line-height: 1.5;
}

.goal-progress {
  display: flex;
  align-items: center;
  gap: 16px;
}

.goal-bar {
  flex: 1;
  height: 6px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 3px;
  overflow: hidden;
}

.goal-fill {
  height: 100%;
  background: linear-gradient(90deg, #58C5A5, #48B885);
  border-radius: 3px;
  transition: width 1s ease;
}

.goal-percentage {
  color: #58C5A5;
  font-weight: 600;
  min-width: 40px;
}

/* 数据卡片区 - 提升视觉核心地位 */
.data-cards-section {
  margin: 24px 0 32px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.section-title {
  margin: 0;
  font-size: 24px;
  font-weight: 700;
  color: #ECEFF4;
  display: flex;
  align-items: center;
  gap: 10px;
}

.filter-select {
  background: rgba(255, 255, 255, 0.08);
  color: #ECEFF4;
  border: 1px solid rgba(255, 255, 255, 0.12);
  padding: 8px 16px;
  border-radius: 8px;
  font-size: 14px;
}

.data-cards-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
  gap: 24px;
}

.data-card {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 20px;
  padding: 24px;
  transition: all 0.3s ease;
  cursor: pointer;
}

.data-card:hover {
  background: rgba(255, 255, 255, 0.12);
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.3);
}

.data-card.large {
  grid-column: span 2;
}

/* 优化后的学习概览卡片 */
.overview-card {
  background: rgba(30, 41, 59, 0.6);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 24px;
  padding: 24px;
  margin-bottom: 24px;
  box-shadow: 0 16px 40px rgba(0, 0, 0, 0.2);
}

.core-stats {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 20px;
  margin-bottom: 24px;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  flex: 1;
  padding: 16px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  transition: all 0.3s ease;
}

.stat-item:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateY(-2px);
}

.stat-icon {
  font-size: 28px;
  margin-bottom: 8px;
}

.stat-content {
  text-align: center;
}

.stat-number {
  font-size: 28px;
  font-weight: 700;
  color: #58C5A5;
  text-shadow: 0 0 15px rgba(88, 197, 165, 0.4);
  margin-bottom: 4px;
}

.stat-unit {
  font-size: 14px;
  color: #8892A0;
  font-weight: 500;
  margin-bottom: 4px;
}

.stat-label {
  font-size: 14px;
  color: #ECEFF4;
  font-weight: 500;
}

.stat-divider {
  width: 1px;
  height: 60px;
  background: linear-gradient(to bottom, transparent, rgba(255, 255, 255, 0.1), transparent);
}

.goal-progress-container {
  background: rgba(168, 230, 207, 0.1);
  border: 1px solid rgba(168, 230, 207, 0.2);
  border-radius: 16px;
  padding: 16px;
}

.goal-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 12px;
}

.goal-icon {
  font-size: 18px;
}

.goal-title {
  font-size: 16px;
  font-weight: 600;
  color: #A8E6CF;
}

.goal-text {
  color: #ECEFF4;
  font-size: 14px;
  margin-bottom: 12px;
  line-height: 1.4;
}

.goal-progress {
  display: flex;
  align-items: center;
  gap: 12px;
}

.goal-bar {
  flex: 1;
  height: 6px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 3px;
  overflow: hidden;
}

.goal-fill {
  height: 100%;
  background: linear-gradient(90deg, #58C5A5, #48B885);
  border-radius: 3px;
  transition: width 1s ease;
}

.goal-percentage {
  color: #58C5A5;
  font-weight: 600;
  min-width: 36px;
  font-size: 14px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.card-title {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 18px;
  font-weight: 600;
  color: #ECEFF4;
}

.title-icon {
  font-size: 20px;
}

.card-value {
  font-size: 32px;
  font-weight: 700;
  color: #58C5A5;
  text-shadow: 0 0 15px rgba(88, 197, 165, 0.4);
}

.value-unit {
  font-size: 16px;
  color: #8892A0;
  font-weight: 500;
}

/* 图表容器 */
.chart-container {
  height: 200px;
}

.trend-chart {
  width: 100%;
  height: 100%;
}

/* 学科统计 */
.subject-stats {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.subject-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 16px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  transition: all 0.3s ease;
}

.subject-item:hover {
  background: rgba(255, 255, 255, 0.08);
}

.subject-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.subject-icon {
  font-size: 18px;
}

.subject-name {
  color: #ECEFF4;
  font-weight: 500;
}

.subject-count {
  color: #58C5A5;
  font-weight: 600;
}

/* 错题统计 */
.mistake-stats {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 16px;
}

.mistake-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 14px;
}

.mistake-label {
  color: #8892A0;
}

.mistake-value {
  font-weight: 600;
  color: #ECEFF4;
}

.mistake-value.highlight {
  color: #58C5A5;
}

.card-action-btn {
  width: 100%;
  background: rgba(88, 197, 165, 0.2);
  color: #58C5A5;
  border: 1px solid rgba(88, 197, 165, 0.3);
  padding: 12px;
  border-radius: 12px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.card-action-btn:hover {
  background: rgba(88, 197, 165, 0.3);
}

/* 词汇进度 */
.word-progress {
  text-align: center;
}

.progress-ring {
  width: 80px;
  height: 80px;
  margin: 0 auto 16px;
  position: relative;
}

.ring-fill {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  background: conic-gradient(#58C5A5 0deg, #58C5A5 calc(var(--progress) * 3.6deg), rgba(255, 255, 255, 0.1) calc(var(--progress) * 3.6deg));
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
}

.ring-fill::before {
  content: '';
  position: absolute;
  width: 60px;
  height: 60px;
  background: rgba(30, 41, 59, 0.8);
  border-radius: 50%;
  z-index: -1;
}

.ring-percentage {
  font-size: 14px;
  font-weight: 600;
  color: #58C5A5;
}

.word-goal {
  color: #8892A0;
  font-size: 14px;
  margin: 0;
}

/* AI学习建议区 */
.ai-suggestions-section {
  margin-bottom: 32px;
}

.suggestions-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.suggestions-title {
  margin: 0;
  font-size: 24px;
  font-weight: 700;
  color: #ECEFF4;
}

.refresh-btn {
  background: rgba(255, 255, 255, 0.1);
  color: #8892A0;
  border: 1px solid rgba(255, 255, 255, 0.1);
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 16px;
}

.refresh-btn:hover:not(:disabled) {
  background: rgba(255, 255, 255, 0.2);
  color: #ECEFF4;
}

.refresh-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.suggestions-carousel {
  position: relative;
  overflow: hidden;
  padding: 10px 0 30px;
}

.suggestions-track {
  display: flex;
  gap: 20px;
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  padding-bottom: 10px;
  scrollbar-width: thin;
  scrollbar-color: rgba(88, 197, 165, 0.5) transparent;
}

.suggestions-track::-webkit-scrollbar {
  height: 6px;
}

.suggestions-track::-webkit-scrollbar-thumb {
  background: rgba(88, 197, 165, 0.5);
  border-radius: 3px;
}

.suggestion-card {
  background: rgba(30, 41, 59, 0.6);
  backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 20px;
  min-width: 320px;
  display: flex;
  gap: 16px;
  cursor: pointer;
  transition: all 0.3s ease;
  scroll-snap-align: start;
}

.suggestion-card:hover {
  background: rgba(30, 41, 59, 0.8);
  transform: translateY(-4px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
  border-color: rgba(88, 197, 165, 0.3);
}

.ai-more-btn {
  position: absolute;
  right: 20px;
  bottom: 10px;
  width: 48px;
  height: 48px;
  border-radius: 50%;
  background: linear-gradient(135deg, #58C5A5, #48B885);
  border: none;
  color: white;
  font-size: 20px;
  cursor: pointer;
  box-shadow: 0 4px 16px rgba(88, 197, 165, 0.4);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 10;
}

.ai-more-btn:hover {
  transform: scale(1.1);
  box-shadow: 0 6px 20px rgba(88, 197, 165, 0.6);
}

.suggestion-icon {
  font-size: 24px;
  width: 48px;
  height: 48px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  flex-shrink: 0;
}

.suggestion-content {
  flex: 1;
}

.suggestion-title {
  margin: 0 0 8px 0;
  font-size: 16px;
  font-weight: 600;
  color: #ECEFF4;
}

.suggestion-description {
  margin: 0 0 12px 0;
  font-size: 14px;
  color: #8892A0;
  line-height: 1.4;
}

.suggestion-meta {
  display: flex;
  gap: 12px;
}

.meta-item {
  font-size: 12px;
  color: #58C5A5;
  background: rgba(88, 197, 165, 0.1);
  padding: 2px 8px;
  border-radius: 6px;
}

.suggestion-action {
  display: flex;
  align-items: center;
  color: #58C5A5;
  font-size: 20px;
  transition: all 0.3s ease;
}

.suggestion-card:hover .suggestion-action {
  transform: translateX(4px);
}

/* AI助理侧边栏 */
.ai-assistant-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.5);
  backdrop-filter: blur(4px);
  z-index: 2000;
  display: flex;
  align-items: center;
  justify-content: flex-end;
}

.ai-assistant-sidebar {
  width: 480px;
  height: 100%;
  background: rgba(30, 41, 59, 0.95);
  backdrop-filter: blur(20px);
  border-left: 1px solid rgba(255, 255, 255, 0.1);
  display: flex;
  flex-direction: column;
  box-shadow: -8px 0 32px rgba(0, 0, 0, 0.3);
}

.ai-sidebar-header {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 24px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.ai-avatar-large {
  font-size: 48px;
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #58C5A5, #48B885);
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 8px 24px rgba(88, 197, 165, 0.4);
}

.ai-info h3 {
  margin: 0;
  font-size: 20px;
  font-weight: 700;
  color: #ECEFF4;
}

.ai-info p {
  margin: 4px 0 0 0;
  color: #8892A0;
  font-size: 14px;
}

.close-btn {
  margin-left: auto;
  background: rgba(255, 255, 255, 0.1);
  color: #8892A0;
  border: none;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
}

.close-btn:hover {
  background: rgba(255, 255, 255, 0.2);
  color: #ECEFF4;
}

.ai-content {
  flex: 1;
  overflow-y: auto;
  padding: 24px;
  display: flex;
  flex-direction: column;
  gap: 24px;
}

.quick-actions h4,
.ai-chat h4 {
  margin: 0 0 16px 0;
  font-size: 18px;
  font-weight: 600;
  color: #ECEFF4;
}

.quick-buttons {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.quick-btn {
  background: rgba(255, 255, 255, 0.05);
  color: #ECEFF4;
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 12px 16px;
  border-radius: 12px;
  text-align: left;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 14px;
}

.quick-btn:hover {
  background: rgba(255, 255, 255, 0.1);
  transform: translateY(-2px);
}

.chat-messages {
  height: 300px;
  overflow-y: auto;
  margin-bottom: 16px;
  padding-right: 8px;
}

.message {
  display: flex;
  gap: 12px;
  margin-bottom: 16px;
}

.message-avatar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  flex-shrink: 0;
}

.message.user .message-avatar {
  background: rgba(88, 197, 165, 0.2);
  color: #58C5A5;
}

.message.ai .message-avatar {
  background: rgba(96, 165, 250, 0.2);
  color: #60A5FA;
}

.message-content {
  background: rgba(255, 255, 255, 0.05);
  padding: 12px 16px;
  border-radius: 16px;
  font-size: 14px;
  line-height: 1.4;
  color: #ECEFF4;
  max-width: 80%;
}

.chat-input {
  display: flex;
  gap: 12px;
}

.ai-input-field {
  flex: 1;
  background: rgba(255, 255, 255, 0.05);
  color: #ECEFF4;
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 12px 16px;
  border-radius: 12px;
  font-size: 14px;
  outline: none;
}

.ai-input-field:focus {
  border-color: rgba(88, 197, 165, 0.4);
  background: rgba(255, 255, 255, 0.08);
}

.send-btn {
  background: rgba(88, 197, 165, 0.2);
  color: #58C5A5;
  border: 1px solid rgba(88, 197, 165, 0.3);
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 16px;
}

.send-btn:hover:not(:disabled) {
  background: rgba(88, 197, 165, 0.3);
}

.send-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

/* 动画 */
.slide-right-enter-active,
.slide-right-leave-active {
  transition: all 0.3s ease;
}

.slide-right-enter-from {
  transform: translateX(100%);
}

.slide-right-leave-to {
  transform: translateX(100%);
}

/* 响应式设计 */
@media (max-width: 1024px) {
  .data-cards-grid {
    grid-template-columns: 1fr;
  }

  .data-card.large {
    grid-column: span 1;
  }

  .suggestions-grid {
    grid-template-columns: 1fr;
  }

  .ai-assistant-sidebar {
    width: 100%;
    max-width: 400px;
  }
}

@media (max-width: 768px) {
  .dashboard-container {
    padding: 16px;
  }

  .top-header {
    flex-direction: column;
    gap: 16px;
    padding: 20px;
  }

  .core-stats {
    flex-direction: column;
    gap: 12px;
  }

  .stat-divider {
    width: 100%;
    height: 1px;
  }

  .overview-header {
    flex-direction: column;
    gap: 16px;
    align-items: flex-start;
  }

  .ai-assistant-fab {
    width: 50px;
    height: 50px;
    bottom: 20px;
    right: 20px;
  }

  .ai-fab-icon {
    font-size: 20px;
  }
}

@media (max-width: 480px) {
  .section-header {
    flex-direction: column;
    gap: 12px;
    align-items: flex-start;
  }

  .main-overview-card {
    padding: 20px;
  }

  .data-card {
    padding: 16px;
  }

  .suggestion-card {
    padding: 16px;
    flex-direction: column;
    text-align: center;
  }
}
</style>