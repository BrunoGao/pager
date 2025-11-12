<template>
  <div class="paper-management">
    <!-- 背景层 -->
    <div class="bg-gradient">
      <div class="floating-shapes">
        <div class="shape shape-1"></div>
        <div class="shape shape-2"></div>
        <div class="shape shape-3"></div>
      </div>
    </div>

    <!-- 顶部筛选条件条 -->
    <div class="filter-bar" :class="{ 'filter-bar-fixed': filterBarFixed }">
      <div class="filter-container">
        <!-- 左侧面包屑和标题 -->
        <div class="filter-left">
          <button @click="goBack" class="back-button">
            <span class="back-icon">←</span>
          </button>
          <div class="breadcrumb-section">
            <h1 class="page-title">{{ currentSubject.name }}试卷</h1>
            <div class="breadcrumb">
              <span class="breadcrumb-item">主页</span>
              <span class="breadcrumb-separator">/</span>
              <span class="breadcrumb-item">{{ currentSubject.name }}</span>
              <span class="breadcrumb-separator">/</span>
              <span class="breadcrumb-item current">试卷管理</span>
            </div>
          </div>
        </div>

        <!-- 右侧搜索和筛选 -->
        <div class="filter-right">
          <div class="search-box">
            <span class="search-icon">🔍</span>
            <input
              v-model="searchQuery"
              type="text"
              placeholder="搜索试卷名称..."
              class="search-input"
              @input="handleSearch"
            />
            <button
              v-if="searchQuery"
              @click="clearSearch"
              class="clear-btn"
            >
              ✕
            </button>
          </div>

          <div class="filter-dropdowns">
            <select v-model="filterGrade" @change="handleFilter" class="filter-select">
              <option value="">全部年级</option>
              <option value="grade7">七年级</option>
              <option value="grade8">八年级</option>
              <option value="grade9">九年级</option>
              <option value="grade10">高一</option>
              <option value="grade11">高二</option>
              <option value="grade12">高三</option>
            </select>

            <select v-model="filterExamType" @change="handleFilter" class="filter-select">
              <option value="">全部类型</option>
              <option value="midterm">期中考试</option>
              <option value="final">期末考试</option>
              <option value="monthly">月考</option>
              <option value="unit">单元测试</option>
              <option value="practice">练习题</option>
            </select>

            <select v-model="sortBy" @change="handleSort" class="filter-select">
              <option value="date_desc">最新优先</option>
              <option value="date_asc">最早优先</option>
              <option value="title_asc">标题A-Z</option>
              <option value="title_desc">标题Z-A</option>
              <option value="score_desc">分数从高到低</option>
              <option value="score_asc">分数从低到高</option>
            </select>
          </div>

          <button @click="toggleViewMode" class="view-mode-btn" :title="viewMode === 'grid' ? '切换到列表视图' : '切换到网格视图'">
            {{ viewMode === 'grid' ? '📋' : '🔲' }}
          </button>
        </div>
      </div>
    </div>

    <!-- 主内容区 -->
    <main class="main-content">
      <!-- ✅ 顶层：学习概览区 -->
      <div class="overview-section">
        <!-- 学科总览卡 -->
        <div class="subject-overview-card">
          <div class="overview-header">
            <div class="subject-title-section">
              <div class="subject-icon-large">{{ currentSubject.icon }}</div>
              <div>
                <h2 class="subject-name">{{ currentSubject.name }}</h2>
                <p class="subject-subtitle">{{ getSubjectSubtitle() }}</p>
              </div>
            </div>
          </div>

          <div class="overview-stats-grid">
            <div class="overview-stat">
              <div class="stat-icon-bg">📚</div>
              <div class="stat-info">
                <div class="stat-number">{{ stats.totalPapers }}</div>
                <div class="stat-label">试卷总数</div>
              </div>
            </div>
            <div class="overview-stat">
              <div class="stat-icon-bg">📈</div>
              <div class="stat-info">
                <div class="stat-number">{{ stats.avgScore }}%</div>
                <div class="stat-label">平均得分</div>
              </div>
            </div>
            <div class="overview-stat">
              <div class="stat-icon-bg">🎯</div>
              <div class="stat-info">
                <div class="stat-number">{{ stats.avgAccuracy }}%</div>
                <div class="stat-label">正确率</div>
              </div>
            </div>
            <div class="overview-stat">
              <div class="stat-icon-bg">⏱️</div>
              <div class="stat-info">
                <div class="stat-number">{{ stats.totalStudyTime }}</div>
                <div class="stat-label">学习时长(h)</div>
              </div>
            </div>
          </div>
        </div>

        <!-- 考试倒计时 + 本周目标 -->
        <div class="side-cards">
          <div class="exam-countdown-card" v-if="upcomingExam">
            <div class="countdown-header">
              <span class="countdown-icon">📅</span>
              <span class="countdown-title">考试倒计时</span>
            </div>
            <div class="countdown-content">
              <div class="exam-name">{{ upcomingExam.name }}</div>
              <div class="days-left">
                <span class="days-number">{{ upcomingExam.daysLeft }}</span>
                <span class="days-unit">天</span>
              </div>
              <div class="exam-date">{{ upcomingExam.date }}</div>
            </div>
          </div>

          <div class="weekly-goal-card">
            <div class="goal-header">
              <span class="goal-icon">🎯</span>
              <span class="goal-title">本周目标</span>
            </div>
            <div class="goal-content">
              <div class="goal-progress-info">
                <span class="goal-current">{{ weeklyGoal.current }}</span>
                <span class="goal-separator">/</span>
                <span class="goal-target">{{ weeklyGoal.target }}题</span>
              </div>
              <div class="goal-progress-bar">
                <div class="goal-progress-fill" :style="{ width: getWeeklyProgress() + '%' }"></div>
              </div>
              <div class="goal-percentage">{{ getWeeklyProgress() }}% 完成</div>
            </div>
          </div>
        </div>
      </div>

      <!-- 📊 中层：统计与趋势分析 -->
      <div class="analytics-section">
        <div class="section-title-bar">
          <h3 class="section-title">📊 学习分析</h3>
          <div class="time-filter">
            <button
              v-for="period in ['week', 'month', 'quarter']"
              :key="period"
              @click="selectedPeriod = period"
              :class="['time-btn', { active: selectedPeriod === period }]"
            >
              {{ period === 'week' ? '最近7天' : period === 'month' ? '最近30天' : '最近3个月' }}
            </button>
          </div>
        </div>

        <div class="analytics-grid">
          <!-- 学习趋势图 -->
          <div class="analytics-card trend-card">
            <h4 class="card-title">学习趋势</h4>
            <div class="chart-container">
              <div id="trend-chart" class="chart"></div>
            </div>
          </div>

          <!-- 知识点掌握度雷达图 -->
          <div class="analytics-card radar-card">
            <h4 class="card-title">知识点掌握度</h4>
            <div class="chart-container">
              <div id="knowledge-radar" class="chart"></div>
            </div>
          </div>

          <!-- 错题分布 -->
          <div class="analytics-card mistakes-card">
            <h4 class="card-title">错题分布</h4>
            <div class="chart-container">
              <div id="mistakes-chart" class="chart"></div>
            </div>
          </div>
        </div>
      </div>

      <!-- 🧠 底层：AI洞察 + 行动建议 -->
      <div class="ai-insights-section">
        <div class="ai-analysis-card">
          <div class="ai-header">
            <span class="ai-icon">🤖</span>
            <h3 class="ai-title">AI 学习分析</h3>
          </div>
          <div class="ai-content">
            <p class="ai-insight">{{ aiInsight }}</p>
          </div>
        </div>

        <div class="quick-actions-card">
          <h4 class="actions-title">快速入口</h4>
          <div class="actions-grid">
            <button @click="goToReview" class="quick-action-btn">
              <span class="action-icon">📝</span>
              <span class="action-text">错题复习</span>
            </button>
            <button @click="startPractice" class="quick-action-btn">
              <span class="action-icon">💪</span>
              <span class="action-text">模拟测验</span>
            </button>
            <button @click="showUploadDialog = true" class="quick-action-btn">
              <span class="action-icon">📤</span>
              <span class="action-text">上传试卷</span>
            </button>
            <button @click="viewProgress" class="quick-action-btn">
              <span class="action-icon">📊</span>
              <span class="action-text">学习报告</span>
            </button>
          </div>
        </div>
      </div>

      <!-- 试卷卡片区域 -->
      <div class="papers-section">
        <div class="section-title-bar">
          <h3 class="section-title">📚 试卷列表</h3>
          <span class="papers-count">共 {{ filteredPapers.length }} 份试卷</span>
        </div>
        <!-- 网格视图 -->
        <div v-if="viewMode === 'grid'" class="papers-grid waterfall-layout">
          <div
            v-for="paper in filteredPapers"
            :key="paper.id"
            class="paper-card"
            :class="{ 'card-large': paper.featured }"
            @click="viewPaper(paper)"
          >
            <!-- 试卷状态标识 -->
            <div class="paper-status">
              <span class="status-dot" :class="getStatusClass(paper)"></span>
              <span class="status-text">{{ getStatusText(paper) }}</span>
            </div>

            <!-- 试卷封面信息 -->
            <div class="paper-cover">
              <div class="subject-icon">{{ getSubjectIcon(paper.subject) }}</div>
              <div class="paper-title">{{ paper.title }}</div>
              <div class="paper-meta">
                <div class="meta-item">
                  <span class="meta-icon">📅</span>
                  <span class="meta-text">{{ formatDate(paper.exam_date) }}</span>
                </div>
                <div class="meta-item">
                  <span class="meta-icon">🎓</span>
                  <span class="meta-text">{{ getGradeLabel(paper.grade) }}</span>
                </div>
                <div class="meta-item">
                  <span class="meta-icon">📋</span>
                  <span class="meta-text">{{ getExamTypeLabel(paper.exam_type) }}</span>
                </div>
              </div>
            </div>

            <!-- 分数显示 -->
            <div v-if="paper.achieved_score" class="score-display">
              <div class="score-circle" :class="getScoreClass(paper)">
                <span class="score-number">{{ paper.achieved_score }}</span>
                <span class="score-total">/ {{ paper.total_score }}</span>
              </div>
              <div class="score-percentage">{{ getScorePercentage(paper) }}%</div>
            </div>

            <!-- 学习进度 -->
            <div class="progress-section">
              <div class="progress-label">学习进度</div>
              <div class="progress-bar">
                <div class="progress-fill" :style="{ width: getProgressPercentage(paper) + '%' }"></div>
              </div>
              <div class="progress-text">{{ getProgressPercentage(paper) }}% 完成</div>
            </div>

            <!-- 错题统计 -->
            <div v-if="paper.mistake_count > 0" class="mistake-stats">
              <div class="mistake-item">
                <span class="mistake-icon">⚠️</span>
                <span class="mistake-count">{{ paper.mistake_count }}</span>
                <span class="mistake-label">道错题</span>
              </div>
            </div>

            <!-- 标签 -->
            <div v-if="paper.tags && paper.tags.length" class="paper-tags">
              <span
                v-for="tag in paper.tags.slice(0, 3)"
                :key="tag"
                class="paper-tag"
              >
                {{ tag }}
              </span>
              <span v-if="paper.tags.length > 3" class="tag-more">
                +{{ paper.tags.length - 3 }}
              </span>
            </div>

            <!-- 操作按钮 -->
            <div class="paper-actions">
              <button @click.stop="viewPaper(paper)" class="action-btn primary">
                查看详情
              </button>
              <button @click.stop="extractMistakes(paper)" class="action-btn secondary">
                提取错题
              </button>
            </div>
          </div>
        </div>

        <!-- 列表视图 -->
        <div v-else class="papers-list">
          <div
            v-for="paper in filteredPapers"
            :key="paper.id"
            class="list-item"
            @click="viewPaper(paper)"
          >
            <div class="list-left">
              <div class="list-icon">{{ getSubjectIcon(paper.subject) }}</div>
              <div class="list-info">
                <h3 class="list-title">{{ paper.title }}</h3>
                <div class="list-meta">
                  <span class="meta-badge">{{ getGradeLabel(paper.grade) }}</span>
                  <span class="meta-badge">{{ getExamTypeLabel(paper.exam_type) }}</span>
                  <span class="meta-date">{{ formatDate(paper.exam_date) }}</span>
                </div>
              </div>
            </div>
            <div class="list-center">
              <div v-if="paper.achieved_score" class="list-score">
                <span class="score-number">{{ paper.achieved_score }}/{{ paper.total_score }}</span>
                <div class="score-percentage">{{ getScorePercentage(paper) }}%</div>
              </div>
              <div v-else class="no-score">
                <span>未完成</span>
              </div>
            </div>
            <div class="list-right">
              <div v-if="paper.mistake_count > 0" class="list-mistakes">
                <span class="mistake-count">{{ paper.mistake_count }}道错题</span>
              </div>
              <div class="list-actions">
                <button @click.stop="viewPaper(paper)" class="list-btn">
                  查看
                </button>
                <button @click.stop="extractMistakes(paper)" class="list-btn">
                  提取
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- 空状态 -->
        <div v-if="!loading && filteredPapers.length === 0" class="empty-state">
          <div class="empty-illustration">
            <div class="empty-icon">📚</div>
            <div class="empty-text">
              <h3>暂无试卷</h3>
              <p>{{ getEmptyStateMessage() }}</p>
            </div>
          </div>
          <button @click="showUploadDialog = true" class="empty-action">
            📤 上传第一份试卷
          </button>
        </div>

        <!-- 加载状态 -->
        <div v-if="loading" class="loading-state">
          <div class="loading-spinner"></div>
          <p>正在加载试卷...</p>
        </div>
      </div>
    </main>

    <!-- 悬浮上传按钮 (FAB) -->
    <div class="fab-container">
      <button @click="showUploadDialog = true" class="fab-button">
        <span class="fab-icon">➕</span>
        <span class="fab-text">上传试卷</span>
      </button>
      <div class="fab-pulse"></div>
    </div>

    <!-- 上传对话框 -->
    <div v-if="showUploadDialog" class="upload-overlay" @click="showUploadDialog = false">
      <div class="upload-dialog" @click.stop>
        <div class="dialog-header">
          <h2>📤 上传试卷</h2>
          <button @click="showUploadDialog = false" class="close-btn">✕</button>
        </div>
        <div class="dialog-content">
          <div class="upload-area" :class="{ 'drag-active': dragActive }"
               @dragover.prevent="dragActive = true"
               @dragleave.prevent="dragActive = false"
               @drop.prevent="handleFileDrop">
            <div class="upload-icon">📄</div>
            <h3>拖拽文件到此处上传</h3>
            <p>支持 PDF、Word、图片等格式</p>
            <button @click="triggerFileInput" class="browse-btn">
              浏览文件
            </button>
            <input
              ref="fileInput"
              type="file"
              accept=".pdf,.doc,.docx,.jpg,.jpeg,.png"
              multiple
              @change="handleFileSelect"
              style="display: none;"
            />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted, nextTick } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElNotification } from 'element-plus'
import * as echarts from 'echarts'
import api from '../services/api'

const router = useRouter()
const route = useRoute()

// 响应式数据
const loading = ref(false)
const searchQuery = ref('')
const filterGrade = ref('')
const filterExamType = ref('')
const sortBy = ref('date_desc')
const viewMode = ref('grid') // 'grid' | 'list'
const filterBarFixed = ref(false)
const dragActive = ref(false)
const showUploadDialog = ref(false)
const fileInput = ref(null)

// 试卷数据
const papers = ref([])
const currentSubject = reactive({
  name: '',
  icon: '📚'
})

// 统计数据
const stats = reactive({
  totalPapers: 0,
  completedPapers: 0,
  pendingPapers: 0,
  avgScore: 0,
  avgAccuracy: 85,
  totalStudyTime: 24
})

// 新增数据
const selectedPeriod = ref('week')
const upcomingExam = ref({
  name: '期中考试',
  daysLeft: 15,
  date: '2025年11月27日'
})
const weeklyGoal = ref({
  current: 68,
  target: 100
})
const aiInsight = ref('数学函数题正确率仅 60%，建议重点复习函数章节。最近学习效率较高，继续保持！')

// Helper Methods
const getSubjectSubtitle = () => {
  const completedCount = stats.completedPapers
  const totalCount = stats.totalPapers
  return `已完成 ${completedCount}/${totalCount} 份试卷`
}

const getWeeklyProgress = () => {
  return Math.min(Math.round((weeklyGoal.value.current / weeklyGoal.value.target) * 100), 100)
}

const goToReview = () => {
  router.push('/review')
}

const startPractice = () => {
  ElMessage.info('模拟测验功能开发中...')
}

const viewProgress = () => {
  router.push('/statistics')
}

// Chart Initialization Methods
const initTrendChart = () => {
  const chartDom = document.getElementById('trend-chart')
  if (!chartDom) return

  if (window.trendChartInstance) {
    window.trendChartInstance.dispose()
  }

  window.trendChartInstance = echarts.init(chartDom)

  const option = {
    backgroundColor: 'transparent',
    grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(50, 50, 50, 0.9)',
      borderColor: 'transparent',
      textStyle: { color: '#fff' }
    },
    xAxis: {
      type: 'category',
      data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
      axisLine: { lineStyle: { color: 'rgba(136, 146, 160, 0.4)' } },
      axisLabel: { color: '#8892A0', fontSize: 11 }
    },
    yAxis: {
      type: 'value',
      name: '学习时长(min)',
      nameTextStyle: { color: '#8892A0', fontSize: 11 },
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#8892A0', fontSize: 11 },
      splitLine: {
        lineStyle: { color: 'rgba(136, 146, 160, 0.15)', type: 'dashed' }
      }
    },
    series: [
      {
        type: 'line',
        data: [45, 62, 58, 73, 51, 68, 75],
        smooth: true,
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(88, 197, 165, 0.4)' },
            { offset: 1, color: 'rgba(88, 197, 165, 0.05)' }
          ])
        },
        lineStyle: { color: '#58C5A5', width: 2 },
        itemStyle: { color: '#58C5A5' },
        symbol: 'circle',
        symbolSize: 6
      }
    ]
  }

  window.trendChartInstance.setOption(option)
}

const initKnowledgeRadar = () => {
  const chartDom = document.getElementById('knowledge-radar')
  if (!chartDom) return

  if (window.knowledgeRadarInstance) {
    window.knowledgeRadarInstance.dispose()
  }

  window.knowledgeRadarInstance = echarts.init(chartDom)

  const option = {
    backgroundColor: 'transparent',
    radar: {
      indicator: [
        { name: '函数', max: 100 },
        { name: '几何', max: 100 },
        { name: '代数', max: 100 },
        { name: '概率', max: 100 },
        { name: '统计', max: 100 }
      ],
      shape: 'polygon',
      splitNumber: 4,
      name: { textStyle: { color: '#8892A0', fontSize: 11 } },
      splitLine: { lineStyle: { color: 'rgba(136, 146, 160, 0.2)' } },
      splitArea: {
        show: true,
        areaStyle: {
          color: ['rgba(255, 255, 255, 0.05)', 'rgba(255, 255, 255, 0.02)']
        }
      },
      axisLine: { lineStyle: { color: 'rgba(136, 146, 160, 0.3)' } }
    },
    series: [{
      type: 'radar',
      data: [{
        value: [60, 82, 75, 88, 79],
        name: '知识点掌握度',
        areaStyle: { color: 'rgba(88, 197, 165, 0.3)' },
        lineStyle: { color: '#58C5A5', width: 2 },
        itemStyle: { color: '#58C5A5' }
      }]
    }]
  }

  window.knowledgeRadarInstance.setOption(option)
}

const initMistakesChart = () => {
  const chartDom = document.getElementById('mistakes-chart')
  if (!chartDom) return

  if (window.mistakesChartInstance) {
    window.mistakesChartInstance.dispose()
  }

  window.mistakesChartInstance = echarts.init(chartDom)

  const option = {
    backgroundColor: 'transparent',
    grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' },
      backgroundColor: 'rgba(50, 50, 50, 0.9)',
      borderColor: 'transparent',
      textStyle: { color: '#fff' }
    },
    xAxis: {
      type: 'category',
      data: ['函数', '几何', '代数', '概率', '统计'],
      axisLine: { lineStyle: { color: 'rgba(136, 146, 160, 0.4)' } },
      axisLabel: { color: '#8892A0', fontSize: 11 }
    },
    yAxis: {
      type: 'value',
      name: '错题数',
      nameTextStyle: { color: '#8892A0', fontSize: 11 },
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: { color: '#8892A0', fontSize: 11 },
      splitLine: {
        lineStyle: { color: 'rgba(136, 146, 160, 0.15)', type: 'dashed' }
      }
    },
    series: [{
      type: 'bar',
      data: [12, 5, 8, 3, 6],
      itemStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: '#EF4444' },
          { offset: 1, color: '#DC2626' }
        ]),
        borderRadius: [4, 4, 0, 0]
      },
      barWidth: '50%'
    }]
  }

  window.mistakesChartInstance.setOption(option)
}

// 计算属性
const filteredPapers = computed(() => {
  let result = papers.value

  // 搜索过滤
  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase()
    result = result.filter(paper =>
      paper.title.toLowerCase().includes(query) ||
      (paper.tags && paper.tags.some(tag => tag.toLowerCase().includes(query)))
    )
  }

  // 年级过滤
  if (filterGrade.value) {
    result = result.filter(paper => paper.grade === filterGrade.value)
  }

  // 考试类型过滤
  if (filterExamType.value) {
    result = result.filter(paper => paper.exam_type === filterExamType.value)
  }

  // 排序
  switch (sortBy.value) {
    case 'date_asc':
      result.sort((a, b) => new Date(a.exam_date) - new Date(b.exam_date))
      break
    case 'date_desc':
      result.sort((a, b) => new Date(b.exam_date) - new Date(a.exam_date))
      break
    case 'title_asc':
      result.sort((a, b) => a.title.localeCompare(b.title))
      break
    case 'title_desc':
      result.sort((a, b) => b.title.localeCompare(a.title))
      break
    case 'score_desc':
      result.sort((a, b) => (b.achieved_score || 0) - (a.achieved_score || 0))
      break
    case 'score_asc':
      result.sort((a, b) => (a.achieved_score || 0) - (b.achieved_score || 0))
      break
  }

  return result
})

// 获取试卷数据
const fetchPapers = async () => {
  loading.value = true
  try {
    // 从路由参数获取学科
    const subject = route.params.subject || 'all'

    // 调用API获取试卷数据
    const params = {
      limit: 50
    }

    // 如果不是全部学科，添加学科筛选
    if (subject !== 'all') {
      params.subject = subject
    }

    const response = await api.get('/papers', { params })
    papers.value = response.data.map(paper => ({
      ...paper,
      mistake_count: paper.mistake_count || 0, // 确保有默认值
      tags: paper.tags || [],
      progress: paper.achieved_score ? Math.round((paper.achieved_score / paper.total_score) * 100) : 0,
      featured: false // 可以根据需要设置
    }))

    // 设置当前学科名称
    currentSubject.name = subject === 'all' ? '全部科目' : getSubjectName(subject)

    // 更新统计数据
    updateStats()

  } catch (error) {
    console.error('获取试卷失败:', error)
    ElMessage.error('获取试卷列表失败')

    // 如果API调用失败，显示空数组而不是模拟数据
    papers.value = []
    currentSubject.name = subject === 'all' ? '全部科目' : getSubjectName(subject)
    updateStats()
  } finally {
    loading.value = false
  }
}

// 获取学科名称
const getSubjectName = (subject) => {
  const subjectMap = {
    math: '数学',
    physics: '物理',
    chemistry: '化学',
    english: '英语',
    history: '历史',
    biology: '生物',
    geography: '地理'
  }
  return subjectMap[subject] || subject
}

// 更新统计数据
const updateStats = () => {
  stats.totalPapers = papers.value.length
  stats.completedPapers = papers.value.filter(p => p.achieved_score !== null).length
  stats.pendingPapers = papers.value.filter(p => p.achieved_score === null).length

  const completedPapers = papers.value.filter(p => p.achieved_score !== null)
  if (completedPapers.length > 0) {
    const avgScore = completedPapers.reduce((sum, p) => {
      return sum + (p.achieved_score / p.total_score * 100)
    }, 0) / completedPapers.length
    stats.avgScore = Math.round(avgScore)
  } else {
    stats.avgScore = 0
  }
}

// 处理搜索
const handleSearch = () => {
  // 搜索逻辑已在computed中处理
}

// 处理筛选
const handleFilter = () => {
  // 筛选逻辑已在computed中处理
}

// 处理排序
const handleSort = () => {
  // 排序逻辑已在computed中处理
}

// 清除搜索
const clearSearch = () => {
  searchQuery.value = ''
}

// 切换视图模式
const toggleViewMode = () => {
  viewMode.value = viewMode.value === 'grid' ? 'list' : 'grid'
}

// 查看试卷详情
const viewPaper = (paper) => {
  router.push(`/papers/${paper.id}`)
}

// 提取错题
const extractMistakes = async (paper) => {
  try {
    ElNotification({
      title: '🔄 开始提取错题',
      message: `正在分析《${paper.title}》...`,
      type: 'info'
    })

    // 模拟提取过程
    await new Promise(resolve => setTimeout(resolve, 2000))

    ElNotification({
      title: '✅ 错题提取完成',
      message: `成功提取 ${paper.mistake_count || 8} 道错题`,
      type: 'success'
    })
  } catch (error) {
    console.error('提取错题失败:', error)
    ElMessage.error('提取错题失败')
  }
}

// 文件处理
const triggerFileInput = () => {
  fileInput.value?.click()
}

const handleFileSelect = (event) => {
  const files = Array.from(event.target.files)
  handleFiles(files)
}

const handleFileDrop = (event) => {
  dragActive.value = false
  const files = Array.from(event.dataTransfer.files)
  handleFiles(files)
}

const handleFiles = async (files) => {
  if (files.length === 0) return

  ElNotification({
    title: '📁 文件已选择',
    message: `选择了 ${files.length} 个文件，开始上传...`,
    type: 'info'
  })

  // 检查文件类型
  const validTypes = ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'image/jpeg', 'image/jpg', 'image/png']

  for (const file of files) {
    if (!validTypes.includes(file.type) && !file.name.toLowerCase().match(/\.(pdf|doc|docx|jpg|jpeg|png)$/)) {
      ElMessage.error(`文件 "${file.name}" 格式不支持，请上传 PDF、Word 或图片文件`)
      continue
    }

    try {
      // 显示上传进度
      const loadingMessage = ElMessage({
        message: `正在上传 "${file.name}"...`,
        type: 'info',
        duration: 0
      })

      // 1. 先上传文件
      const formData = new FormData()
      formData.append('file', file)

      const uploadResponse = await api.post('/file/upload/', formData, {
        headers: {
          'Content-Type': 'multipart/form-data'
        }
      })

      if (uploadResponse.data.error) {
        throw new Error(uploadResponse.data.error)
      }

      const fileKey = uploadResponse.data.file_key

      // 2. 创建试卷记录
      const paperData = {
        title: file.name.replace(/\.[^/.]+$/, ""), // 移除文件扩展名
        subject: route.params.subject || 'math', // 从路由参数获取学科，默认为math
        grade: '',
        exam_type: 'practice',
        exam_date: new Date().toISOString().split('T')[0],
        total_score: 100,
        achieved_score: null,
        file_path: fileKey,
        tags: []
      }

      const paperResponse = await api.post('/papers', paperData)

      loadingMessage.close()

      ElNotification({
        title: '✅ 上传成功',
        message: `试卷 "${file.name}" 上传成功`,
        type: 'success'
      })

      // 刷新试卷列表
      await fetchPapers()

    } catch (error) {
      console.error('上传失败:', error)

      ElNotification({
        title: '❌ 上传失败',
        message: `文件 "${file.name}" 上传失败: ${error.response?.data?.detail || error.message}`,
        type: 'error'
      })
    }
  }

  showUploadDialog.value = false
}

// 获取学科图标
const getSubjectIcon = (subject) => {
  const icons = {
    '数学': '📐',
    '英语': '🔤',
    '物理': '🔬',
    '化学': '⚗️',
    '生物': '🧬',
    '历史': '📜',
    '地理': '🌍',
    '政治': '⚖️'
  }
  return icons[subject] || '📚'
}

// 获取年级标签
const getGradeLabel = (grade) => {
  const labels = {
    'grade7': '七年级',
    'grade8': '八年级',
    'grade9': '九年级',
    'grade10': '高一',
    'grade11': '高二',
    'grade12': '高三'
  }
  return labels[grade] || '未知年级'
}

// 获取考试类型标签
const getExamTypeLabel = (type) => {
  const labels = {
    'midterm': '期中考试',
    'final': '期末考试',
    'monthly': '月考',
    'unit': '单元测试',
    'practice': '练习题'
  }
  return labels[type] || '未知类型'
}

// 格式化日期
const formatDate = (dateString) => {
  const date = new Date(dateString)
  return `${date.getMonth() + 1}/${date.getDate()}`
}

// 获取状态类
const getStatusClass = (paper) => {
  if (paper.achieved_score === null) return 'status-pending'
  if (paper.achieved_score / paper.total_score >= 0.8) return 'status-excellent'
  if (paper.achieved_score / paper.total_score >= 0.6) return 'status-good'
  return 'status-poor'
}

// 获取状态文本
const getStatusText = (paper) => {
  if (paper.achieved_score === null) return '待完成'
  if (paper.achieved_score / paper.total_score >= 0.8) return '优秀'
  if (paper.achieved_score / paper.total_score >= 0.6) return '良好'
  return '需提升'
}

// 获取分数类
const getScoreClass = (paper) => {
  const percentage = getScorePercentage(paper)
  if (percentage >= 90) return 'score-excellent'
  if (percentage >= 80) return 'score-good'
  if (percentage >= 70) return 'score-average'
  return 'score-poor'
}

// 获取分数百分比
const getScorePercentage = (paper) => {
  if (!paper.achieved_score) return 0
  return Math.round((paper.achieved_score / paper.total_score) * 100)
}

// 获取进度百分比
const getProgressPercentage = (paper) => {
  return paper.progress || Math.floor(Math.random() * 40) + 60
}

// 获取空状态消息
const getEmptyStateMessage = () => {
  if (searchQuery.value) {
    return `没有找到包含"${searchQuery.value}"的试卷`
  }
  if (filterGrade.value || filterExamType.value) {
    return '当前筛选条件下暂无试卷'
  }
  return '还没有上传任何试卷，快上传第一份试卷开始学习吧！'
}

// 返回上一页
const goBack = () => {
  router.go(-1)
}

// 监听滚动事件
const handleScroll = () => {
  filterBarFixed.value = window.scrollY > 100
}

// 生命周期
onMounted(async () => {
  await fetchPapers()
  window.addEventListener('scroll', handleScroll)

  // 初始化图表
  nextTick(() => {
    initTrendChart()
    initKnowledgeRadar()
    initMistakesChart()
  })
})
</script>

<style scoped>
/* 总体布局 */
.paper-management {
  min-height: 100vh;
  position: relative;
  background: linear-gradient(135deg,
    #f8fafc 0%,
    #e2e8f0 25%,
    #cbd5e1 50%,
    #94a3b8 75%,
    #64748b 100%
  );
}

/* 背景装饰 */
.bg-gradient {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  z-index: -1;
}

.floating-shapes {
  position: absolute;
  width: 100%;
  height: 100%;
}

.shape {
  position: absolute;
  border-radius: 50%;
  opacity: 0.1;
  animation: float 6s ease-in-out infinite;
}

.shape-1 {
  width: 200px;
  height: 200px;
  background: linear-gradient(45deg, #6366f1, #8b5cf6);
  top: 10%;
  right: 10%;
  animation-delay: 0s;
}

.shape-2 {
  width: 150px;
  height: 150px;
  background: linear-gradient(45deg, #06b6d4, #3b82f6);
  bottom: 20%;
  left: 15%;
  animation-delay: 2s;
}

.shape-3 {
  width: 120px;
  height: 120px;
  background: linear-gradient(45deg, #10b981, #14b8a6);
  top: 50%;
  right: 30%;
  animation-delay: 4s;
}

@keyframes float {
  0%, 100% { transform: translateY(0px) rotate(0deg); }
  50% { transform: translateY(-20px) rotate(180deg); }
}

/* 筛选条 */
.filter-bar {
  position: relative;
  z-index: 100;
  transition: all 0.3s ease;
}

.filter-bar-fixed {
  position: sticky;
  top: 0;
  backdrop-filter: blur(20px);
  background: rgba(255, 255, 255, 0.9);
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.filter-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 24px;
}

.filter-left {
  display: flex;
  align-items: center;
  gap: 16px;
}

.back-button {
  width: 40px;
  height: 40px;
  background: rgba(255, 255, 255, 0.9);
  border: 1px solid rgba(0, 0, 0, 0.1);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 18px;
  color: #64748b;
}

.back-button:hover {
  background: rgba(255, 255, 255, 1);
  transform: translateY(-2px);
}

.breadcrumb-section {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.page-title {
  margin: 0;
  font-size: 24px;
  font-weight: 700;
  color: #1e293b;
}

.breadcrumb {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
}

.breadcrumb-item {
  color: #64748b;
}

.breadcrumb-item.current {
  color: #1e293b;
  font-weight: 500;
}

.breadcrumb-separator {
  color: #cbd5e1;
}

.filter-right {
  display: flex;
  align-items: center;
  gap: 16px;
  flex: 1;
  justify-content: flex-end;
}

.search-box {
  position: relative;
  width: 300px;
}

.search-icon {
  position: absolute;
  left: 12px;
  top: 50%;
  transform: translateY(-50%);
  color: #94a3b8;
  font-size: 16px;
}

.search-input {
  width: 100%;
  padding: 10px 16px 10px 40px;
  border: 1px solid rgba(0, 0, 0, 0.1);
  border-radius: 12px;
  font-size: 14px;
  background: rgba(255, 255, 255, 0.9);
  transition: all 0.3s ease;
}

.search-input:focus {
  outline: none;
  border-color: #6366f1;
  background: rgba(255, 255, 255, 1);
}

.clear-btn {
  position: absolute;
  right: 12px;
  top: 50%;
  transform: translateY(-50%);
  background: none;
  border: none;
  color: #94a3b8;
  cursor: pointer;
  font-size: 12px;
  width: 20px;
  height: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  transition: all 0.3s ease;
}

.clear-btn:hover {
  background: rgba(0, 0, 0, 0.05);
  color: #64748b;
}

.filter-dropdowns {
  display: flex;
  gap: 8px;
}

.filter-select {
  padding: 8px 12px;
  border: 1px solid rgba(0, 0, 0, 0.1);
  border-radius: 8px;
  font-size: 14px;
  background: rgba(255, 255, 255, 0.9);
  cursor: pointer;
  transition: all 0.3s ease;
}

.filter-select:focus {
  outline: none;
  border-color: #6366f1;
}

.view-mode-btn {
  width: 40px;
  height: 40px;
  background: rgba(255, 255, 255, 0.9);
  border: 1px solid rgba(0, 0, 0, 0.1);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 18px;
}

.view-mode-btn:hover {
  background: rgba(255, 255, 255, 1);
  transform: translateY(-2px);
}

/* 主内容区 */
.main-content {
  max-width: 1400px;
  margin: 0 auto;
  padding: 0 20px 40px;
}

/* ========== 顶层：学习概览区 ========== */
.overview-section {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 20px;
  margin-bottom: 32px;
}

.subject-overview-card {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 28px;
  transition: all 0.3s ease;
}

.subject-overview-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.overview-header {
  margin-bottom: 24px;
}

.subject-title-section {
  display: flex;
  align-items: center;
  gap: 16px;
}

.subject-icon-large {
  font-size: 48px;
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.15), rgba(72, 184, 133, 0.15));
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.subject-name {
  margin: 0;
  font-size: 28px;
  font-weight: 700;
  color: #1e293b;
  line-height: 1.2;
}

.subject-subtitle {
  margin: 6px 0 0 0;
  font-size: 14px;
  color: #64748b;
}

.overview-stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
}

.overview-stat {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px;
  background: rgba(248, 250, 252, 0.6);
  border-radius: 12px;
  transition: all 0.3s ease;
}

.overview-stat:hover {
  background: rgba(248, 250, 252, 1);
  transform: translateX(4px);
}

.stat-icon-bg {
  font-size: 24px;
  width: 48px;
  height: 48px;
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.2), rgba(72, 184, 133, 0.2));
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.stat-info {
  flex: 1;
}

.overview-stat .stat-number {
  font-size: 24px;
  font-weight: 700;
  color: #1e293b;
  margin-bottom: 2px;
  display: block;
}

.overview-stat .stat-label {
  font-size: 12px;
  color: #64748b;
  font-weight: 500;
}

/* 侧边卡片 */
.side-cards {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.exam-countdown-card,
.weekly-goal-card {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 20px;
  transition: all 0.3s ease;
}

.exam-countdown-card:hover,
.weekly-goal-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.countdown-header,
.goal-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.05);
}

.countdown-icon,
.goal-icon {
  font-size: 18px;
}

.countdown-title,
.goal-title {
  font-size: 14px;
  font-weight: 600;
  color: #64748b;
}

.countdown-content {
  text-align: center;
}

.exam-name {
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
  margin-bottom: 12px;
}

.days-left {
  display: flex;
  align-items: baseline;
  justify-content: center;
  gap: 4px;
  margin-bottom: 8px;
}

.days-number {
  font-size: 48px;
  font-weight: 700;
  color: #EF4444;
  line-height: 1;
}

.days-unit {
  font-size: 18px;
  font-weight: 600;
  color: #EF4444;
}

.exam-date {
  font-size: 12px;
  color: #64748b;
}

.goal-content {
  text-align: center;
}

.goal-progress-info {
  display: flex;
  align-items: baseline;
  justify-content: center;
  gap: 4px;
  margin-bottom: 12px;
}

.goal-current {
  font-size: 32px;
  font-weight: 700;
  color: #58C5A5;
}

.goal-separator {
  font-size: 20px;
  color: #94a3b8;
}

.goal-target {
  font-size: 16px;
  font-weight: 600;
  color: #64748b;
}

.goal-progress-bar {
  height: 8px;
  background: rgba(0, 0, 0, 0.05);
  border-radius: 4px;
  overflow: hidden;
  margin-bottom: 8px;
}

.goal-progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #58C5A5, #48B885);
  border-radius: 4px;
  transition: width 0.6s ease;
}

.goal-percentage {
  font-size: 12px;
  color: #64748b;
  font-weight: 500;
}

/* ========== 中层：统计与趋势分析 ========== */
.analytics-section {
  margin-bottom: 32px;
}

.section-title-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.section-title {
  font-size: 20px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.time-filter {
  display: flex;
  gap: 8px;
  background: rgba(255, 255, 255, 0.5);
  padding: 4px;
  border-radius: 10px;
}

.time-btn {
  padding: 6px 14px;
  font-size: 13px;
  font-weight: 500;
  color: #64748b;
  background: transparent;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.time-btn:hover {
  color: #1e293b;
  background: rgba(0, 0, 0, 0.05);
}

.time-btn.active {
  color: white;
  background: linear-gradient(135deg, #58C5A5, #48B885);
  box-shadow: 0 2px 8px rgba(88, 197, 165, 0.3);
}

.analytics-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 20px;
}

.analytics-card {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 20px;
  transition: all 0.3s ease;
}

.analytics-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.analytics-card .card-title {
  font-size: 15px;
  font-weight: 600;
  color: #1e293b;
  margin: 0 0 16px 0;
}

.chart-container {
  width: 100%;
  height: 240px;
}

.chart {
  width: 100%;
  height: 100%;
}

/* ========== 底层：AI洞察 + 快速入口 ========== */
.ai-insights-section {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 20px;
  margin-bottom: 32px;
}

.ai-analysis-card,
.quick-actions-card {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 24px;
  transition: all 0.3s ease;
}

.ai-analysis-card:hover,
.quick-actions-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.ai-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 16px;
}

.ai-icon {
  font-size: 24px;
}

.ai-title {
  font-size: 18px;
  font-weight: 700;
  color: #1e293b;
  margin: 0;
}

.ai-content {
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.08), rgba(72, 184, 133, 0.08));
  border-left: 4px solid #58C5A5;
  border-radius: 8px;
  padding: 16px;
}

.ai-insight {
  font-size: 14px;
  line-height: 1.6;
  color: #475569;
  margin: 0;
}

.actions-title {
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
  margin: 0 0 16px 0;
}

.actions-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}

.quick-action-btn {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 16px 12px;
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.1), rgba(72, 184, 133, 0.1));
  border: 1px solid rgba(88, 197, 165, 0.2);
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.quick-action-btn:hover {
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.2), rgba(72, 184, 133, 0.2));
  border-color: rgba(88, 197, 165, 0.4);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(88, 197, 165, 0.2);
}

.action-icon {
  font-size: 28px;
}

.action-text {
  font-size: 13px;
  font-weight: 600;
  color: #1e293b;
}

/* 试卷列表区域标题 */
.papers-section .section-title-bar {
  background: rgba(255, 255, 255, 0.6);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  padding: 16px 20px;
  margin-bottom: 20px;
}

.papers-count {
  font-size: 14px;
  color: #64748b;
  font-weight: 500;
}

/* 统计卡片 */
.stats-section {
  margin-bottom: 32px;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 16px;
}

.stat-card {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  transition: all 0.3s ease;
}

.stat-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.stat-icon {
  font-size: 32px;
  width: 56px;
  height: 56px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, rgba(99, 102, 241, 0.1), rgba(139, 92, 246, 0.1));
  border-radius: 14px;
}

.stat-number {
  font-size: 28px;
  font-weight: 700;
  color: #1e293b;
  margin-bottom: 4px;
}

.stat-label {
  font-size: 14px;
  color: #64748b;
  font-weight: 500;
}

/* 瀑布流网格布局 */
.papers-section {
  margin-bottom: 40px;
}

.papers-grid.waterfall-layout {
  column-count: 4;
  column-gap: 20px;
  counter-reset: item-counter;
}

.paper-card {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 20px;
  margin-bottom: 20px;
  break-inside: avoid;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
}

.paper-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.paper-card.card-large {
  grid-column: span 2;
  grid-row: span 2;
}

/* 试卷状态 */
.paper-status {
  position: absolute;
  top: 16px;
  right: 16px;
  display: flex;
  align-items: center;
  gap: 6px;
  background: rgba(255, 255, 255, 0.9);
  padding: 4px 8px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 500;
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.status-excellent { background: #10b981; }
.status-good { background: #3b82f6; }
.status-average { background: #f59e0b; }
.status-poor { background: #ef4444; }
.status-pending { background: #6b7280; }

/* 试卷封面 */
.paper-cover {
  margin-bottom: 16px;
}

.subject-icon {
  font-size: 32px;
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, rgba(99, 102, 241, 0.1), rgba(139, 92, 246, 0.1));
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 12px;
}

.paper-title {
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
  margin-bottom: 12px;
  line-height: 1.4;
}

.paper-meta {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.meta-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: #64748b;
}

.meta-icon {
  font-size: 14px;
}

/* 分数显示 */
.score-display {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}

.score-circle {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  width: 60px;
  height: 60px;
  border-radius: 50%;
  font-weight: 600;
}

.score-excellent { background: linear-gradient(135deg, #10b981, #059669); color: white; }
.score-good { background: linear-gradient(135deg, #3b82f6, #2563eb); color: white; }
.score-average { background: linear-gradient(135deg, #f59e0b, #d97706); color: white; }
.score-poor { background: linear-gradient(135deg, #ef4444, #dc2626); color: white; }

.score-number {
  font-size: 16px;
  font-weight: 700;
}

.score-total {
  font-size: 10px;
  opacity: 0.8;
}

.score-percentage {
  font-size: 18px;
  font-weight: 700;
  color: #1e293b;
}

/* 进度条 */
.progress-section {
  margin-bottom: 12px;
}

.progress-label {
  font-size: 12px;
  color: #64748b;
  margin-bottom: 4px;
}

.progress-bar {
  height: 4px;
  background: rgba(0, 0, 0, 0.1);
  border-radius: 2px;
  overflow: hidden;
  margin-bottom: 4px;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #6366f1, #8b5cf6);
  border-radius: 2px;
  transition: width 1s ease;
}

.progress-text {
  font-size: 11px;
  color: #64748b;
  text-align: right;
}

/* 错题统计 */
.mistake-stats {
  background: rgba(239, 68, 68, 0.1);
  border-radius: 8px;
  padding: 8px 12px;
  margin-bottom: 12px;
}

.mistake-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #ef4444;
  font-weight: 500;
}

/* 标签 */
.paper-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-bottom: 12px;
}

.paper-tag {
  background: rgba(99, 102, 241, 0.1);
  color: #6366f1;
  padding: 2px 8px;
  border-radius: 6px;
  font-size: 11px;
  font-weight: 500;
}

.tag-more {
  background: rgba(0, 0, 0, 0.05);
  color: #64748b;
  padding: 2px 8px;
  border-radius: 6px;
  font-size: 11px;
  font-weight: 500;
}

/* 操作按钮 */
.paper-actions {
  display: flex;
  gap: 8px;
}

.action-btn {
  flex: 1;
  padding: 8px 12px;
  border-radius: 8px;
  font-size: 12px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  border: none;
}

.action-btn.primary {
  background: #6366f1;
  color: white;
}

.action-btn.primary:hover {
  background: #5558e3;
  transform: translateY(-1px);
}

.action-btn.secondary {
  background: rgba(99, 102, 241, 0.1);
  color: #6366f1;
  border: 1px solid rgba(99, 102, 241, 0.2);
}

.action-btn.secondary:hover {
  background: rgba(99, 102, 241, 0.2);
  transform: translateY(-1px);
}

/* 列表视图 */
.papers-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.list-item {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 12px;
  padding: 16px 20px;
  display: flex;
  align-items: center;
  gap: 20px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.list-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.1);
}

.list-left {
  display: flex;
  align-items: center;
  gap: 16px;
  flex: 1;
}

.list-icon {
  font-size: 24px;
  width: 48px;
  height: 48px;
  background: linear-gradient(135deg, rgba(99, 102, 241, 0.1), rgba(139, 92, 246, 0.1));
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.list-title {
  margin: 0 0 8px 0;
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
}

.list-meta {
  display: flex;
  gap: 8px;
}

.meta-badge {
  background: rgba(99, 102, 241, 0.1);
  color: #6366f1;
  padding: 2px 8px;
  border-radius: 6px;
  font-size: 11px;
  font-weight: 500;
}

.meta-date {
  color: #64748b;
  font-size: 11px;
}

.list-center {
  text-align: center;
  min-width: 100px;
}

.score-number {
  font-size: 18px;
  font-weight: 700;
  color: #1e293b;
}

.no-score {
  color: #64748b;
  font-size: 14px;
}

.list-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 8px;
}

.list-mistakes {
  color: #ef4444;
  font-size: 12px;
  font-weight: 500;
}

.list-actions {
  display: flex;
  gap: 8px;
}

.list-btn {
  padding: 6px 12px;
  background: rgba(99, 102, 241, 0.1);
  color: #6366f1;
  border: 1px solid rgba(99, 102, 241, 0.2);
  border-radius: 6px;
  font-size: 12px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.list-btn:hover {
  background: rgba(99, 102, 241, 0.2);
  transform: translateY(-1px);
}

/* 空状态 */
.empty-state {
  text-align: center;
  padding: 80px 20px;
}

.empty-illustration {
  margin-bottom: 32px;
}

.empty-icon {
  font-size: 64px;
  margin-bottom: 16px;
  animation: bounce 2s infinite;
}

@keyframes bounce {
  0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
  40% { transform: translateY(-20px); }
  60% { transform: translateY(-10px); }
}

.empty-text h3 {
  margin: 0 0 8px 0;
  font-size: 24px;
  font-weight: 600;
  color: #1e293b;
}

.empty-text p {
  margin: 0;
  color: #64748b;
  font-size: 16px;
}

.empty-action {
  background: #6366f1;
  color: white;
  border: none;
  padding: 12px 24px;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
}

.empty-action:hover {
  background: #5558e3;
  transform: translateY(-2px);
}

/* 加载状态 */
.loading-state {
  text-align: center;
  padding: 60px 20px;
}

.loading-spinner {
  width: 40px;
  height: 40px;
  border: 4px solid rgba(99, 102, 241, 0.2);
  border-top: 4px solid #6366f1;
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin: 0 auto 16px;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

/* 悬浮上传按钮 (FAB) */
.fab-container {
  position: fixed;
  bottom: 30px;
  right: 30px;
  z-index: 1000;
}

.fab-button {
  display: flex;
  align-items: center;
  gap: 8px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  color: white;
  border: none;
  padding: 16px 20px;
  border-radius: 50px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  box-shadow: 0 8px 24px rgba(99, 102, 241, 0.4);
  transition: all 0.3s ease;
  position: relative;
  z-index: 2;
}

.fab-button:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(99, 102, 241, 0.6);
}

.fab-icon {
  font-size: 20px;
}

.fab-text {
  font-size: 14px;
}

.fab-pulse {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  border-radius: 50px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  animation: pulse 2s infinite;
  z-index: 1;
}

@keyframes pulse {
  0% { transform: scale(1); opacity: 1; }
  50% { transform: scale(1.1); opacity: 0.7; }
  100% { transform: scale(1); opacity: 1; }
}

/* 上传对话框 */
.upload-overlay {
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
  justify-content: center;
}

.upload-dialog {
  background: white;
  border-radius: 20px;
  width: 90%;
  max-width: 500px;
  box-shadow: 0 20px 48px rgba(0, 0, 0, 0.2);
  overflow: hidden;
}

.dialog-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 24px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.1);
}

.dialog-header h2 {
  margin: 0;
  font-size: 20px;
  font-weight: 600;
  color: #1e293b;
}

.close-btn {
  background: none;
  border: none;
  font-size: 20px;
  color: #64748b;
  cursor: pointer;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s ease;
}

.close-btn:hover {
  background: rgba(0, 0, 0, 0.05);
  color: #1e293b;
}

.dialog-content {
  padding: 24px;
}

.upload-area {
  border: 2px dashed #cbd5e1;
  border-radius: 16px;
  padding: 40px 20px;
  text-align: center;
  transition: all 0.3s ease;
  cursor: pointer;
}

.upload-area:hover,
.upload-area.drag-active {
  border-color: #6366f1;
  background: rgba(99, 102, 241, 0.05);
}

.upload-icon {
  font-size: 48px;
  margin-bottom: 16px;
}

.upload-area h3 {
  margin: 0 0 8px 0;
  font-size: 18px;
  font-weight: 600;
  color: #1e293b;
}

.upload-area p {
  margin: 0 0 20px 0;
  color: #64748b;
  font-size: 14px;
}

.browse-btn {
  background: #6366f1;
  color: white;
  border: none;
  padding: 12px 24px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
}

.browse-btn:hover {
  background: #5558e3;
  transform: translateY(-2px);
}

/* 响应式设计 */
@media (max-width: 1200px) {
  .papers-grid.waterfall-layout {
    column-count: 3;
  }

  .analytics-grid {
    grid-template-columns: 1fr;
  }

  .overview-stats-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}

@media (max-width: 768px) {
  .filter-container {
    flex-direction: column;
    gap: 16px;
    align-items: stretch;
  }

  .filter-left,
  .filter-right {
    justify-content: center;
  }

  .filter-right {
    flex-wrap: wrap;
    gap: 12px;
  }

  .search-box {
    width: 100%;
    max-width: 300px;
  }

  .stats-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .papers-grid.waterfall-layout {
    column-count: 2;
  }

  .paper-card.card-large {
    grid-column: span 1;
  }

  .list-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }

  .list-left,
  .list-center,
  .list-right {
    width: 100%;
  }

  .list-center {
    text-align: left;
  }

  .list-right {
    align-items: flex-start;
  }

  .fab-button {
    padding: 12px 16px;
    border-radius: 25px;
  }

  .fab-text {
    display: none;
  }

  /* 新增响应式样式 */
  .overview-section,
  .ai-insights-section {
    grid-template-columns: 1fr;
  }

  .overview-stats-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .analytics-grid {
    grid-template-columns: 1fr;
  }

  .actions-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .subject-icon-large {
    width: 64px;
    height: 64px;
    font-size: 36px;
  }

  .subject-name {
    font-size: 24px;
  }
}

@media (max-width: 480px) {
  .main-content {
    padding: 0 12px 20px;
  }

  .stats-grid {
    grid-template-columns: 1fr;
  }

  .papers-grid.waterfall-layout {
    column-count: 1;
  }

  .filter-dropdowns {
    flex-direction: column;
    width: 100%;
  }

  .filter-select {
    width: 100%;
  }

  /* 新增小屏幕响应式样式 */
  .overview-stats-grid {
    grid-template-columns: 1fr;
  }

  .actions-grid {
    grid-template-columns: 1fr;
  }

  .subject-icon-large {
    width: 56px;
    height: 56px;
    font-size: 32px;
  }

  .subject-name {
    font-size: 20px;
  }

  .days-number {
    font-size: 36px;
  }

  .goal-current {
    font-size: 28px;
  }

  .chart-container {
    height: 200px;
  }
}
</style>