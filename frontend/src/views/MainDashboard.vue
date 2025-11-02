<template>
  <div class="dashboard-bg">
    <!-- Particle Effects -->
    <div class="particles-container" ref="particlesContainer"></div>

    <div class="dashboard-container">
      <!-- 导航栏 - 明亮教育风三段式布局 -->
      <header class="education-header">
        <!-- 左侧 Logo 与问候 -->
        <div class="header-left-education">
          <div class="edu-logo">{{ currentUser?.username?.charAt(0)?.toUpperCase() || '学' }}</div>
          <div class="edu-welcome">
            <h1 class="edu-title">🎓 智能学习中心</h1>
            <p class="edu-greeting">{{ getGreeting() }}，{{ currentUser?.username || '学习者' }} 👋</p>
          </div>
        </div>

        <!-- 中间统计卡 -->
        <div class="header-center-education">
          <div class="edu-stat-card">
            <div class="edu-stat-value">{{ todayStats.studyTime }}</div>
            <div class="edu-stat-label">今日学习</div>
            <div class="edu-stat-unit">分钟</div>
          </div>
          <div class="edu-stat-card">
            <div class="edu-stat-value">{{ todayStats.completedExercises }}</div>
            <div class="edu-stat-label">已完成</div>
            <div class="edu-stat-unit">题</div>
          </div>
          <div class="edu-stat-card">
            <div class="edu-stat-value">{{ todayStats.accuracy }}</div>
            <div class="edu-stat-label">准确率</div>
            <div class="edu-stat-unit">%</div>
          </div>
        </div>

        <!-- 右侧操作按钮 -->
        <div class="header-right-education">
          <!-- 学习等级进度条 -->
          <div class="edu-level-progress">
            <div class="level-info">
              <span class="level-badge-education">Lv.{{ userLevel }} 学习达人 🔥</span>
              <div class="level-bar">
                <div class="level-progress-fill" :style="{ width: (userProgress.rankPercent) + '%' }"></div>
              </div>
              <span class="level-xp">剩余 {{ 100 - userProgress.rankPercent }} XP</span>
            </div>
          </div>
          <div class="edu-actions">
            <button @click="(event) => { event.preventDefault(); handleCardClick(event, () => showAiAssistant = true) }" class="edu-btn ai-btn">
              🤖 AI助理
            </button>
            <button @click="(event) => { event.preventDefault(); handleCardClick(event, logout) }" class="edu-btn logout-btn">
              退出
            </button>
          </div>
        </div>
      </header>

      <!-- 每日鼓励语 -->
      <div class="daily-motivation">
        <div class="motivation-content">
          <span class="motivation-icon">🌟</span>
          <span class="motivation-text">{{ getDailyMotivation() }}</span>
          <span class="motivation-detail">今天你比昨天多学习了 {{ getTodayImprovement() }} 分钟，加油！</span>
        </div>
      </div>

      <!-- 学习成就展示 -->
      <div class="learning-achievements">
        <div class="achievement-cards">
          <!-- 连续学习天数 -->
          <div class="achievement-card streak-card"
               @click="handleAchievementClick({title: '连续学习', value: learningStreak + ' 天', desc: '保持学习热情！'})">
            <div class="achievement-icon">🔥</div>
            <div class="achievement-info">
              <div class="achievement-title">连续学习</div>
              <div class="achievement-value">{{ learningStreak }} 天</div>
              <div class="achievement-desc">保持学习热情！</div>
            </div>
          </div>

          <!-- 本周学习时长 -->
          <div class="achievement-card time-card"
               @click="handleAchievementClick({title: '本周学习', value: weeklyStudyTime + ' 分钟', desc: '累计时长见证成长'})">
            <div class="achievement-icon">⏰</div>
            <div class="achievement-info">
              <div class="achievement-title">本周学习</div>
              <div class="achievement-value">{{ weeklyStudyTime }} 分钟</div>
              <div class="achievement-desc">累计时长见证成长</div>
            </div>
          </div>

          <!-- 掌握单词数 -->
          <div class="achievement-card words-card"
               @click="handleAchievementClick({title: '掌握词汇', value: masteredWords + ' 个', desc: '词汇量持续提升'})">
            <div class="achievement-icon">📝</div>
            <div class="achievement-info">
              <div class="achievement-title">掌握词汇</div>
              <div class="achievement-value">{{ masteredWords }} 个</div>
              <div class="achievement-desc">词汇量持续提升</div>
            </div>
          </div>

          <!-- 正确率 -->
          <div class="achievement-card accuracy-card"
               @click="handleAchievementClick({title: '今日正确率', value: todayAccuracy + '%', desc: '准确度稳步提升'})">
            <div class="achievement-icon">🎯</div>
            <div class="achievement-info">
              <div class="achievement-title">今日正确率</div>
              <div class="achievement-value">{{ todayAccuracy }}%</div>
              <div class="achievement-desc">准确度稳步提升</div>
            </div>
          </div>
        </div>
      </div>

      <!-- 主要内容 -->
      <el-main class="main-content" v-loading="loading">
        <!-- 主统计卡片 -->
        <el-row :gutter="20" class="stats-row">
          <el-col :xs="12" :sm="6" v-for="(stat, index) in statCards" :key="index">
            <div class="stat-card modern-stat-card"
                 :class="['stat-card-' + stat.type, { 'card-hover': hoveredCard === stat.type }]"
                 @click="(event) => handleCardClick(event, stat.clickHandler)"
                 @mouseenter="hoveredCard = stat.type; handleStatCardHover(stat.type, true)"
                 @mouseleave="hoveredCard = ''; handleStatCardHover(stat.type, false)">
              <div class="stat-header">
                <div class="stat-icon">{{ stat.icon }}</div>
                <div class="stat-info">
                  <div class="stat-title">{{ stat.title }}</div>
                  <div class="stat-subtitle" v-if="stat.subtitle">{{ stat.subtitle }}</div>
                </div>
              </div>
              <div class="stat-value">{{ stat.value }}</div>

              <!-- 进度条 -->
              <div v-if="stat.progress !== undefined" class="stat-progress">
                <div class="progress-bar">
                  <div class="progress-fill"
                       :style="{ width: stat.progress + '%' }"
                       :class="getProgressClass(stat.progress)">
                  </div>
                </div>
                <span class="progress-text">{{ Math.round(stat.progress) }}%</span>
              </div>

              <div class="stat-trend">
                <div v-if="stat.trend" class="trend-chart">
                  <canvas :id="'trend-' + stat.type" :width="60" :height="30"></canvas>
                </div>
                <el-button
                  v-if="stat.action"
                  type="primary"
                  size="small"
                  class="stat-action-btn"
                  @click.stop="stat.action.handler">
                  {{ stat.action.text }}
                </el-button>
              </div>
            </div>
          </el-col>
        </el-row>

        <!-- 学科导航 -->
        <el-row :gutter="20" class="subjects-row">
          <el-col 
            :xs="24" 
            :sm="12" 
            :md="6" 
            v-for="(subject, index) in subjects" 
            :key="subject.key"
            class="subject-col">
            <div 
              class="subject-card" 
              :class="{ 'subject-card-hovered': hoveredSubject === subject.key }"
              @click="enterSubject(subject.key)"
              @mouseenter="hoveredSubject = subject.key"
              @mouseleave="hoveredSubject = ''">
              <div class="subject-content">
                <div class="subject-icon">{{ subject.icon }}</div>
                <h3>{{ subject.name }}</h3>
                <p>{{ subject.description }}</p>
                
                <div class="subject-stats" v-if="getSubjectStats(subject.key)">
                  <div class="stat-item">
                    <div class="stat-number">{{ getSubjectStats(subject.key).papers || 0 }}</div>
                    <div class="stat-label">试卷</div>
                  </div>
                  <div class="stat-item">
                    <div class="stat-number">{{ getSubjectStats(subject.key).mistakes || 0 }}</div>
                    <div class="stat-label">错题</div>
                  </div>
                  <div class="stat-item">
                    <div class="stat-number">{{ getSubjectStats(subject.key).due || 0 }}</div>
                    <div class="stat-label">待复习</div>
                  </div>
                </div>

                <div class="subject-actions">
                  <el-button @click.stop="uploadPaper(subject.key)" size="small" icon="Upload">
                    上传
                  </el-button>
                  <el-button 
                    @click.stop="quickReview(subject.key)" 
                    type="primary" 
                    size="small"
                    :disabled="getSubjectStats(subject.key).due === 0">
                    复习
                  </el-button>
                </div>
              </div>
            </div>
          </el-col>
        </el-row>

        <!-- AI学习分析区 - 视觉焦点升级 -->
        <div class="ai-analysis-section">
          <div class="ai-analysis-card">
            <div class="ai-analysis-content">
              <div class="ai-analysis-left">
                <div class="ai-icon-enhanced">🤖</div>
                <div class="ai-analysis-text">
                  <h3 class="ai-title-enhanced">
                    <span class="sparkle">✨</span> AI 学习分析
                  </h3>
                  <div class="ai-metrics">
                    <div class="metric-item">
                      <span class="metric-label">本周学习时长</span>
                      <span class="metric-value">{{ userProgress.weeklyMinutes }} 分钟</span>
                    </div>
                    <div class="metric-item">
                      <span class="metric-label">超越同龄用户</span>
                      <span class="metric-value highlight">{{ userProgress.rankPercent }}% 🎯</span>
                    </div>
                  </div>
                  <p class="ai-suggestion-enhanced">
                    <strong>智能建议：</strong>
                    今日 20:00-20:40 复习函数单元，30分钟可将掌握度提升至 85%
                  </p>
                </div>
              </div>
              <div class="ai-analysis-right">
                <div class="ai-progress-ring">
                  <div class="ring-progress" :style="{ '--progress': userProgress.rankPercent + '%' }">
                    <div class="ring-value">{{ userProgress.rankPercent }}%</div>
                    <div class="ring-label">排名</div>
                  </div>
                </div>
                <div class="ai-actions-enhanced">
                  <el-button @click="showAiAssistant = true" class="primary-action" size="small">
                    🎯 详细分析
                  </el-button>
                  <el-button @click="applyAiSuggestion" class="secondary-action" size="small">
                    ⚡ 应用建议
                  </el-button>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 数据可视化区域 -->
        <el-row :gutter="20" class="analytics-row">
          <el-col :xs="24" :md="12">
            <el-card class="glass-effect chart-card">
              <template #header>
                <h2>📈 学习趋势</h2>
              </template>
              <div class="chart-container">
                <div id="trend-chart" style="width: 100%; height: 300px;"></div>
              </div>
            </el-card>
          </el-col>
          
          <el-col :xs="24" :md="12">
            <el-card class="glass-effect chart-card">
              <template #header>
                <h2>📉 薄弱学科分析</h2>
              </template>
              <div class="weak-subjects">
                <div 
                  v-for="subject in dashboardStats.weak_subjects" 
                  :key="subject.subject"
                  class="weak-subject-item"
                  @click="goToSubject(subject.subject)">
                  <div class="subject-info">
                    <span class="subject-name">{{ getSubjectName(subject.subject) }}</span>
                    <span class="mistake-count">{{ subject.mistake_count }} 个错题</span>
                  </div>
                  <div class="accuracy-score">
                    <el-tag :type="getAccuracyType(subject.avg_score)">
                      {{ Math.round(subject.avg_score * 20) }}%
                    </el-tag>
                  </div>
                </div>
                <div v-if="dashboardStats.weak_subjects.length === 0" class="no-data">
                  <div class="success-icon">🎉</div>
                  <p>暂无薄弱学科，继续保持！</p>
                </div>
              </div>
            </el-card>
          </el-col>
        </el-row>

        <!-- 快速操作区域 -->
        <el-row class="quick-actions-row">
          <el-col :span="24">
            <el-card class="glass-effect quick-actions-card">
              <template #header>
                <h2>🚀 快速操作</h2>
              </template>
              <div class="quick-actions">
                <el-button @click="showUploadDialog = true" type="primary" icon="Upload" size="large">
                  上传新试卷
                </el-button>
                <el-button @click="goToTodayReview" icon="Clock" size="large">
                  今日复习任务
                </el-button>
                <el-button @click="goToMistakes" icon="List" size="large">
                  查看错题本
                </el-button>
                <el-button @click="goToStatistics" icon="TrendCharts" size="large">
                  学习分析
                </el-button>
                <el-button @click="goToEnglishWords" icon="Reading" size="large">
                  英语单词学习
                </el-button>
              </div>
            </el-card>
          </el-col>
        </el-row>
      </el-main>
    </div>

    <!-- 上传试卷对话框 -->
    <el-dialog v-model="showUploadDialog" title="上传试卷" width="600px" destroy-on-close>
      <el-form :model="uploadForm" label-width="100px" :rules="uploadRules" ref="uploadFormRef">
        <el-form-item label="试卷标题" prop="title" required>
          <el-input v-model="uploadForm.title" placeholder="请输入试卷标题" />
        </el-form-item>
        <el-form-item label="学科" prop="subject" required>
          <el-select v-model="uploadForm.subject" placeholder="请选择学科" style="width: 100%">
            <el-option label="数学" value="math" />
            <el-option label="化学" value="chemistry" />
            <el-option label="物理" value="physics" />
            <el-option label="英语" value="english" />
          </el-select>
        </el-form-item>
        <el-form-item label="年级" prop="grade" required>
          <el-select v-model="uploadForm.grade" placeholder="请选择年级" style="width: 100%">
            <el-option label="七年级" value="grade7" />
            <el-option label="八年级" value="grade8" />
            <el-option label="九年级" value="grade9" />
            <el-option label="高一" value="grade10" />
            <el-option label="高二" value="grade11" />
            <el-option label="高三" value="grade12" />
          </el-select>
        </el-form-item>
        <el-form-item label="考试类型" prop="exam_type" required>
          <el-select v-model="uploadForm.exam_type" placeholder="请选择考试类型" style="width: 100%">
            <el-option label="期中考试" value="midterm" />
            <el-option label="期末考试" value="final" />
            <el-option label="月考" value="monthly" />
            <el-option label="单元测试" value="unit" />
            <el-option label="练习题" value="practice" />
          </el-select>
        </el-form-item>
        <el-form-item label="考试日期" prop="exam_date" required>
          <el-date-picker
            v-model="uploadForm.exam_date"
            type="date"
            placeholder="选择考试日期"
            style="width: 100%">
          </el-date-picker>
        </el-form-item>
        <el-form-item label="总分" prop="total_score" required>
          <el-input-number v-model="uploadForm.total_score" :min="1" :max="1000" style="width: 100%" />
        </el-form-item>
        <el-form-item label="得分">
          <el-input-number v-model="uploadForm.achieved_score" :min="0" :max="uploadForm.total_score" style="width: 100%" />
        </el-form-item>
        <el-form-item label="试卷文件" prop="file" required>
          <el-upload
            ref="uploadRef"
            :auto-upload="false"
            :on-change="handleFileChange"
            :on-remove="handleFileRemove"
            accept=".pdf,.jpg,.jpeg,.png"
            drag
            multiple>
            <el-icon class="el-icon--upload"><upload-filled /></el-icon>
            <div class="el-upload__text">
              将试卷拖到此处，或<em>点击上传</em>
            </div>
            <template #tip>
              <div class="el-upload__tip">
                支持 PDF、JPG、PNG 格式，文件大小不超过 50MB
              </div>
            </template>
          </el-upload>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showUploadDialog = false">取消</el-button>
        <el-button type="primary" @click="submitUpload" :loading="uploading">
          上传
        </el-button>
      </template>
    </el-dialog>

    <!-- AI学习助理侧边栏 -->
    <transition name="slide-right">
      <div v-if="showAiAssistant" class="ai-assistant-sidebar" @click="showAiAssistant = false">
        <div class="ai-sidebar-panel" @click.stop>
          <!-- 头部 -->
          <div class="ai-sidebar-header">
            <div class="ai-header-content">
              <div class="ai-avatar-large">🤖</div>
              <div class="ai-header-info">
                <h3>AI学习助理</h3>
                <p>你的智能学习伙伴</p>
              </div>
            </div>
            <el-button @click="showAiAssistant = false" type="text" class="close-sidebar">✕</el-button>
          </div>

          <!-- 快速建议面板 -->
          <div class="ai-quick-panel">
            <h4>📚 今日学习推荐</h4>
            <div class="quick-suggestions">
              <div class="suggestion-item">
                <span class="suggestion-icon">📐</span>
                <div class="suggestion-content">
                  <strong>函数单元复习</strong>
                  <p>3道练习题 · 预计20分钟</p>
                </div>
                <el-button size="small" type="primary">开始</el-button>
              </div>
              <div class="suggestion-item">
                <span class="suggestion-icon">📝</span>
                <div class="suggestion-content">
                  <strong>英语单词记忆</strong>
                  <p>Unit 5 · 15个新单词</p>
                </div>
                <el-button size="small">学习</el-button>
              </div>
              <div class="suggestion-item">
                <span class="suggestion-icon">🔬</span>
                <div class="suggestion-content">
                  <strong>物理错题回顾</strong>
                  <p>牛顿定律 · 5道题</p>
                </div>
                <el-button size="small">复习</el-button>
              </div>
            </div>
          </div>

          <!-- 学习进度统计 -->
          <div class="ai-progress-stats">
            <h4>📈 学习进度分析</h4>
            <div class="progress-stats-grid">
              <div class="stat-box">
                <div class="stat-value">{{ userProgress.weeklyMinutes }}分钟</div>
                <div class="stat-label">本周学习</div>
              </div>
              <div class="stat-box">
                <div class="stat-value">{{ userProgress.rankPercent }}%</div>
                <div class="stat-label">超越同龄人</div>
              </div>
              <div class="stat-box">
                <div class="stat-value">{{ todayStats.accuracy }}%</div>
                <div class="stat-label">今日准确率</div>
              </div>
            </div>
          </div>

          <!-- 聊天界面 -->
          <div class="ai-chat-section">
            <h4>💬 智能问答</h4>
            <div class="chat-messages-sidebar" ref="chatMessages">
              <div v-for="message in chatMessages" :key="message.id" class="message-sidebar" :class="message.type">
                <div class="message-avatar-sidebar">{{ message.type === 'user' ? '👤' : '🤖' }}</div>
                <div class="message-content-sidebar">{{ message.content }}</div>
              </div>
            </div>

            <div class="chat-input-sidebar">
              <el-input
                v-model="aiInput"
                placeholder="问我任何学习问题..."
                @keyup.enter="sendAiMessage"
                :disabled="aiLoading"
                size="small"
              >
                <template #append>
                  <el-button @click="sendAiMessage" :loading="aiLoading" type="primary" size="small">发送</el-button>
                </template>
              </el-input>
            </div>
          </div>
        </div>
      </div>
    </transition>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElNotification } from 'element-plus'
import { UploadFilled, Upload, Clock, List, TrendCharts, Reading } from '@element-plus/icons-vue'
import { useAuthStore } from '../stores/auth'
import * as echarts from 'echarts'
import api from '../services/api'

const router = useRouter()
const authStore = useAuthStore()

const loading = ref(false)
const hoveredCard = ref('')
const hoveredSubject = ref('')
const showUploadDialog = ref(false)
const uploading = ref(false)
const selectedFile = ref(null)
const filesList = ref([])
const uploadFormRef = ref()

// AI Assistant
const showAiAssistant = ref(false)
const aiInput = ref('')
const aiLoading = ref(false)
const chatMessagesIdCounter = ref(2)
const chatMessages = ref([
  {
    id: 1,
    type: 'ai',
    content: '你好！我是你的AI学习助理，可以帮你制定学习计划、解答问题、分析错题。有什么可以帮助你的吗？'
  }
])
const aiSuggestions = ref([
  '今日学习计划是什么？',
  '如何提高数学成绩？',
  '分析我的薄弱知识点',
  '推荐一些学习资料'
])

// Today Statistics
const todayStats = ref({
  studyTime: 0,
  completedExercises: 0,
  accuracy: 0
})

// User Progress
const userStreak = ref(7) // 连击天数
const userLevel = ref(5)

// Achievement Metrics
const learningStreak = ref(7)
const weeklyStudyTime = ref(366)
const masteredWords = ref(1248)
const todayAccuracy = ref(88)
const userProgress = ref({
  weeklyMinutes: 366,
  rankPercent: 78
})

const dashboardStats = ref({
  papers_count: 0,
  mistakes_count: 0,
  due_reviews: 0,
  weak_subjects: [],
  recent_accuracy: 0,
  subject_stats: {}
})

const statCards = computed(() => [
  {
    type: 'due_reviews',
    title: '今日待复习',
    value: dashboardStats.value.due_reviews,
    icon: '⏰',
    color: 'due',
    subtitle: '建议复习时段：14:00-16:00',
    clickHandler: () => goToTodayReview(),
    action: {
      text: '立即复习',
      handler: () => goToTodayReview()
    },
    trend: generateTrendData(dashboardStats.value.due_reviews),
    progress: Math.min(dashboardStats.value.due_reviews / 10 * 100, 100) // 假设目标10个
  },
  {
    type: 'papers',
    title: '试卷总数',
    value: dashboardStats.value.papers_count,
    icon: '📚',
    color: 'papers',
    subtitle: `已完成 ${Math.floor(dashboardStats.value.papers_count * 0.7)} 份`,
    clickHandler: () => goToAllPapers(),
    action: {
      text: '查看试卷',
      handler: () => goToAllPapers()
    },
    trend: generateTrendData(dashboardStats.value.papers_count),
    progress: 70 // 模拟完成度
  },
  {
    type: 'study_time',
    title: '学习时间',
    value: `${todayStats.value.studyTime}分钟`,
    icon: '⏱️',
    color: 'time',
    subtitle: '今日累计学习时长',
    clickHandler: () => showStudyStats(),
    action: {
      text: '查看详情',
      handler: () => showStudyStats()
    },
    trend: generateTrendData(todayStats.value.studyTime / 10), // 转换为适合图表的数值
    progress: Math.min(todayStats.value.studyTime / 60 * 100, 100) // 目标60分钟
  },
  {
    type: 'accuracy',
    title: '最近准确率',
    value: `${todayStats.value.accuracy}%`,
    icon: '🎯',
    color: 'accuracy',
    subtitle: todayStats.value.accuracy >= 80 ? '表现优秀' : todayStats.value.accuracy >= 60 ? '继续努力' : '需要加强',
    clickHandler: () => goToAccuracyAnalysis(),
    action: {
      text: '查看分析',
      handler: () => goToAccuracyAnalysis()
    },
    trend: generateTrendData(todayStats.value.accuracy),
    progress: todayStats.value.accuracy
  },
  {
    type: 'mistakes',
    title: '错题总数',
    value: dashboardStats.value.mistakes_count,
    icon: '❌',
    color: 'mistakes',
    clickHandler: () => goToMistakes(),
    action: {
      text: '错题本',
      handler: () => goToMistakes()
    },
    trend: generateTrendData(dashboardStats.value.mistakes_count)
  },
  {
    type: 'accuracy',
    title: '最近准确率',
    value: `${Math.round(dashboardStats.value.recent_accuracy)}%`,
    icon: '📊',
    color: 'accuracy',
    clickHandler: () => goToStatistics(),
    action: {
      text: '查看详情',
      handler: () => goToStatistics()
    },
    trend: generateTrendData(Math.round(dashboardStats.value.recent_accuracy))
  }
])

const subjects = [
  {
    key: 'math',
    name: '数学',
    icon: '📐',
    description: '代数、几何、函数等数学知识点练习'
  },
  {
    key: 'chemistry',
    name: '化学',
    icon: '🧪',
    description: '化学方程式、实验、元素化合物'
  },
  {
    key: 'physics',
    name: '物理',
    icon: '⚡',
    description: '力学、电学、光学等物理概念'
  },
  {
    key: 'english',
    name: '英语',
    icon: '📚',
    description: '单词记忆、语法、阅读理解'
  }
]

const uploadForm = reactive({
  title: '',
  subject: '',
  grade: '',
  exam_type: '',
  exam_date: null,
  total_score: 100,
  achieved_score: null
})

const uploadRules = {
  title: [{ required: true, message: '请输入试卷标题', trigger: 'blur' }],
  subject: [{ required: true, message: '请选择学科', trigger: 'change' }],
  grade: [{ required: true, message: '请选择年级', trigger: 'change' }],
  exam_type: [{ required: true, message: '请选择考试类型', trigger: 'change' }],
  exam_date: [{ required: true, message: '请选择考试日期', trigger: 'change' }],
  total_score: [
    { required: true, message: '请输入总分', trigger: 'blur' },
    { type: 'number', min: 1, max: 1000, message: '总分应在1-1000之间', trigger: 'blur' }
  ]
}

const subjectStatsMap = computed(() => {
  return dashboardStats.value.subject_stats || {}
})

const currentUser = computed(() => {
  return authStore.user || { username: '学习者' }
})

// Greeting function
const getGreeting = () => {
  const hour = new Date().getHours()
  if (hour < 6) return '夜深了'
  if (hour < 12) return '早上好'
  if (hour < 14) return '中午好'
  if (hour < 18) return '下午好'
  return '晚上好'
}

// Daily motivation
const getDailyMotivation = () => {
  const motivations = [
    "📚 今天也是充满希望的一天！知识的海洋在等你探索！",
    "🌟 相信自己，你可以的！每一点进步都值得庆祝！",
    "🚀 每一步都在进步中！坚持就是最好的品质！",
    "💪 坚持就是胜利！今天的努力是明天的收获！",
    "🎯 学习让未来更美好！你正在为自己的梦想铺路！",
    "🔥 热爱学习，享受成长的过程！",
    "⭐ 每一个知识点都是通向成功的阶梯！",
    "🌈 今天的学习是为了明天更精彩的自己！"
  ]
  const dayIndex = new Date().getDay()
  return motivations[dayIndex] || motivations[0]
}

// Today improvement
const getTodayImprovement = () => {
  return Math.floor(Math.random() * 20) + 5 // 5-25分钟的随机进步
}

// 生成趋势数据
function generateTrendData(baseValue) {
  if (baseValue === 0) return null;
  // 生成模拟趋势数据
  const data = [];
  for (let i = 0; i < 7; i++) {
    data.push(baseValue * (0.7 + Math.random() * 0.6));
  }
  return data;
}

const fetchDashboardStats = async () => {
  loading.value = true
  try {
    const response = await api.get('/dashboard')
    dashboardStats.value = response.data
    console.log('Dashboard stats fetched:', response.data)
    
    // 延迟绘制图表以确保DOM更新
    await nextTick()
    await drawTrendChart()
    drawStatTrends()
  } catch (error) {
    console.error('Dashboard stats error:', error)
    ElMessage.error('获取统计数据失败')
  } finally {
    loading.value = false
  }
}

const getSubjectStats = (subjectKey) => {
  return subjectStatsMap.value[subjectKey] || { papers: 0, mistakes: 0, due: 0 }
}

const getSubjectName = (subjectKey) => {
  const subject = subjects.find(s => s.key === subjectKey)
  return subject ? subject.name : subjectKey
}

const getAccuracyType = (avgScore) => {
  const percentage = avgScore * 20
  if (percentage >= 80) return 'success'
  if (percentage >= 60) return 'warning'
  return 'danger'
}

const enterSubject = (subjectKey) => {
  if (subjectKey === 'english') {
    router.push('/words')
  } else {
    router.push(`/subjects/${subjectKey}`)
  }
}

const uploadPaper = (subjectKey) => {
  uploadForm.subject = subjectKey
  showUploadDialog.value = true
}

const quickReview = (subjectKey) => {
  router.push(`/review?subject=${subjectKey}`)
}

const goToTodayReview = () => {
  router.push('/review/today')
}

const goToMistakes = () => {
  router.push('/mistakes')
}

const goToAnalytics = () => {
  router.push('/analytics')
}

const goToEnglishWords = () => {
  router.push('/learning')
}

const goToAllPapers = () => {
  router.push('/subjects/all')
}

const goToStatistics = () => {
  router.push('/statistics')
}

const goToSubject = (subjectKey) => {
  if (subjectKey === 'english') {
    router.push('/words')
  } else {
    router.push(`/subjects/${subjectKey}`)
  }
}

const handleFileChange = (file) => {
  filesList.value.push(file.raw)
  selectedFile.value = file.raw
}

const handleFileRemove = (file) => {
  const index = filesList.value.indexOf(file.raw)
  if (index !== -1) {
    filesList.value.splice(index, 1)
  }
  if (file.raw === selectedFile.value) {
    selectedFile.value = filesList.value.length > 0 ? filesList.value[0] : null
  }
}

const submitUpload = async () => {
  try {
    // 验证表单
    if (!uploadFormRef.value) {
      ElMessage.error('表单验证失败')
      return
    }
    
    await uploadFormRef.value.validate()
    
    if (!selectedFile.value) {
      ElMessage.error('请选择要上传的文件')
      return
    }
    
    uploading.value = true
    
    // 上传文件
    const formData = new FormData()
    formData.append('file', selectedFile.value)
    
    const uploadResponse = await api.post('/file/upload/', formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
    
    // 创建试卷记录
    await api.post('/papers', {
      title: uploadForm.title,
      subject: uploadForm.subject,
      grade: uploadForm.grade,
      exam_type: uploadForm.exam_type,
      exam_date: uploadForm.exam_date,
      total_score: uploadForm.total_score,
      achieved_score: uploadForm.achieved_score,
      file_key: uploadResponse.data.file_key
    })
    
    ElNotification({
      title: '上传成功',
      message: '试卷上传成功，正在自动解析题目...',
      type: 'success'
    })
    
    showUploadDialog.value = false
    
    // 重置表单
    Object.assign(uploadForm, {
      title: '',
      subject: '',
      grade: '',
      exam_type: '',
      exam_date: null,
      total_score: 100,
      achieved_score: null
    })
    selectedFile.value = null
    filesList.value = []
    
    // 刷新统计数据
    fetchDashboardStats()
    
    // 自动拆分试卷
    // 这里可以调用拆分API
    
  } catch (error) {
    console.error('Upload error:', error)
    ElMessage.error('上传失败：' + (error.response?.data?.detail || error.message))
  } finally {
    uploading.value = false
  }
}

// 绘制统计卡片趋势
const drawStatTrends = () => {
  statCards.value.forEach(card => {
    if (card.trend) {
      const canvas = document.getElementById(`trend-${card.type}`)
      if (!canvas) return
      
      const ctx = canvas.getContext('2d')
      ctx.clearRect(0, 0, canvas.width, canvas.height)
      
      // 绘制趋势线
      ctx.strokeStyle = '#ffffff'
      ctx.lineWidth = 2
      ctx.beginPath()
      
      const data = card.trend
      const padding = 5
      
      for (let i = 0; i < data.length; i++) {
        const x = padding + (i * (canvas.width - 2 * padding)) / (data.length - 1)
        const y = canvas.height - padding - ((data[i] - Math.min(...data)) / (Math.max(...data) - Math.min(...data))) * (canvas.height - 2 * padding)
        
        if (i === 0) {
          ctx.moveTo(x, y)
        } else {
          ctx.lineTo(x, y)
        }
      }
      
      ctx.stroke()
    }
  })
}

// 绘制主趋势图 - 使用ECharts渐变折线+动效
const drawTrendChart = () => {
  const chartDom = document.getElementById('trend-chart')
  if (!chartDom) return

  // 销毁已存在的图表实例
  if (window.trendChartInstance) {
    window.trendChartInstance.dispose()
  }

  // 初始化ECharts实例
  window.trendChartInstance = echarts.init(chartDom)

  // 生成最近7天的日期标签
  const dates = []
  const today = new Date()
  for (let i = 6; i >= 0; i--) {
    const date = new Date(today)
    date.setDate(date.getDate() - i)
    dates.push(`${date.getMonth() + 1}/${date.getDate()}`)
  }

  // 模拟数据 - 最近7天的学习数据
  const accuracyData = [75, 80, 85, 78, 90, 88, 92]
  const studyTimeData = [120, 150, 180, 140, 200, 190, 210]

  const option = {
    // 动画配置
    animation: true,
    animationDuration: 2000,
    animationEasing: 'cubicOut',

    // 提示框 - FogMint护眼配色
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(46, 51, 64, 0.9)',
      borderColor: 'rgba(88, 197, 165, 0.3)',
      textStyle: {
        color: '#ECEFF4'
      },
      axisPointer: {
        type: 'line',
        lineStyle: {
          color: 'rgba(88, 197, 165, 0.4)'
        }
      }
    },

    // 图例
    legend: {
      data: ['学习准确率', '学习时长'],
      textStyle: {
        color: '#8892A0'
      },
      top: 10
    },

    // 网格
    grid: {
      left: '3%',
      right: '4%',
      bottom: '3%',
      top: '15%',
      containLabel: true
    },

    // X轴 - FogMint护眼配色
    xAxis: {
      type: 'category',
      data: dates,
      axisLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.4)'
        }
      },
      axisLabel: {
        color: '#8892A0'
      },
      axisTick: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.4)'
        }
      },
      splitLine: {
        show: true,
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.15)',
          type: 'dashed'
        }
      }
    },

    // Y轴 - FogMint护眼配色
    yAxis: [
      {
        type: 'value',
        name: '准确率(%)',
        min: 60,
        max: 100,
        nameTextStyle: {
          color: '#8892A0'
        },
        axisLine: {
          lineStyle: {
            color: 'rgba(136, 146, 160, 0.4)'
          }
        },
        axisLabel: {
          color: '#8892A0',
          formatter: '{value}%'
        },
        axisTick: {
          lineStyle: {
            color: 'rgba(136, 146, 160, 0.4)'
          }
        },
        splitLine: {
          lineStyle: {
            color: 'rgba(136, 146, 160, 0.15)',
            type: 'dashed'
          }
        }
      },
      {
        type: 'value',
        name: '时长(分钟)',
        min: 0,
        max: 250,
        nameTextStyle: {
          color: '#8892A0'
        },
        axisLine: {
          lineStyle: {
            color: 'rgba(136, 146, 160, 0.4)'
          }
        },
        axisLabel: {
          color: '#8892A0',
          formatter: '{value}min'
        },
        axisTick: {
          lineStyle: {
            color: 'rgba(136, 146, 160, 0.4)'
          }
        },
        splitLine: {
          show: false
        }
      }
    ],

    // 系列
    series: [
      {
        name: '学习准确率',
        type: 'line',
        data: accuracyData,
        smooth: true,
        yAxisIndex: 0,

        // 渐变填充 - FogMint护眼配色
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
                color: 'rgba(88, 197, 165, 0.4)'
              },
              {
                offset: 1,
                color: 'rgba(88, 197, 165, 0.05)'
              }
            ]
          }
        },

        // 线条样式
        lineStyle: {
          width: 4,
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 1,
            y2: 0,
            colorStops: [
              {
                offset: 0,
                color: '#58C5A5'
              },
              {
                offset: 1,
                color: '#48B885'
              }
            ]
          },
          shadowColor: 'rgba(88, 197, 165, 0.4)',
          shadowBlur: 8
        },

        // 数据点样式
        itemStyle: {
          color: '#fff',
          borderColor: '#58C5A5',
          borderWidth: 3,
          shadowColor: 'rgba(88, 197, 165, 0.6)',
          shadowBlur: 8
        },

        // 强调效果
        emphasis: {
          itemStyle: {
            color: '#fff',
            borderColor: '#48B885',
            borderWidth: 4,
            shadowColor: 'rgba(88, 197, 165, 0.8)',
            shadowBlur: 12
          },
          lineStyle: {
            width: 6
          }
        }
      },
      {
        name: '学习时长',
        type: 'line',
        data: studyTimeData,
        smooth: true,
        yAxisIndex: 1,

        // 渐变填充 - FogMint护眼配色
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
                color: 'rgba(96, 165, 250, 0.3)'
              },
              {
                offset: 1,
                color: 'rgba(96, 165, 250, 0.05)'
              }
            ]
          }
        },

        // 线条样式
        lineStyle: {
          width: 3,
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 1,
            y2: 0,
            colorStops: [
              {
                offset: 0,
                color: '#60A5FA'
              },
              {
                offset: 1,
                color: '#3B82F6'
              }
            ]
          },
          shadowColor: 'rgba(96, 165, 250, 0.4)',
          shadowBlur: 8
        },

        // 数据点样式 - FogMint护眼配色
        itemStyle: {
          color: '#fff',
          borderColor: '#60A5FA',
          borderWidth: 2,
          shadowColor: 'rgba(96, 165, 250, 0.6)',
          shadowBlur: 6
        },

        // 强调效果
        emphasis: {
          itemStyle: {
            color: '#fff',
            borderColor: '#3B82F6',
            borderWidth: 3,
            shadowColor: 'rgba(96, 165, 250, 0.8)',
            shadowBlur: 10
          },
          lineStyle: {
            width: 5
          }
        }
      }
    ]
  }

  // 设置图表选项
  window.trendChartInstance.setOption(option)

  // 响应式处理
  const resizeChart = () => {
    if (window.trendChartInstance) {
      window.trendChartInstance.resize()
    }
  }

  window.addEventListener('resize', resizeChart)

  // 清理函数
  return () => {
    window.removeEventListener('resize', resizeChart)
    if (window.trendChartInstance) {
      window.trendChartInstance.dispose()
      window.trendChartInstance = null
    }
  }
}

const logout = () => {
  authStore.logout()
  router.push('/login')
}

// Enhanced Interactive Functions
const addClickAnimation = (element) => {
  element.classList.add('bounce-animation')
  setTimeout(() => {
    element.classList.remove('bounce-animation')
  }, 1000)
}

const handleCardClick = (event, callback) => {
  const card = event.currentTarget
  addClickAnimation(card)

  // Add ripple effect
  const ripple = document.createElement('div')
  ripple.classList.add('ripple-effect')

  const rect = card.getBoundingClientRect()
  const size = Math.max(rect.width, rect.height)
  const x = event.clientX - rect.left - size / 2
  const y = event.clientY - rect.top - size / 2

  ripple.style.width = ripple.style.height = size + 'px'
  ripple.style.left = x + 'px'
  ripple.style.top = y + 'px'

  card.appendChild(ripple)

  setTimeout(() => {
    ripple.remove()
  }, 600)

  if (callback) callback()
}

const handleAchievementClick = (achievement) => {
  // Add celebration effect for achievement clicks
  createConfetti(event)

  // Show detailed achievement info
  ElNotification({
    title: '🏆 学习成就',
    message: `${achievement.title}: ${achievement.value} ${achievement.desc || ''}`,
    type: 'success',
    duration: 3000
  })
}

const createConfetti = (event) => {
  if (!event) return

  const colors = ['#4facfe', '#00f2fe', '#43e97b', '#38f9d7', '#ff9a9e', '#fecfef']
  const confettiCount = 20

  for (let i = 0; i < confettiCount; i++) {
    setTimeout(() => {
      const confetti = document.createElement('div')
      confetti.classList.add('confetti-piece')
      confetti.style.cssText = `
        position: fixed;
        width: 8px;
        height: 8px;
        background: ${colors[Math.floor(Math.random() * colors.length)]};
        left: ${event.clientX}px;
        top: ${event.clientY}px;
        border-radius: 50%;
        pointer-events: none;
        z-index: 10000;
        animation: confettiFall 1s ease-out forwards;
      `

      document.body.appendChild(confetti)

      setTimeout(() => confetti.remove(), 1000)
    }, i * 30)
  }
}

// Add confetti animation keyframes dynamically
if (!document.querySelector('#confetti-styles')) {
  const style = document.createElement('style')
  style.id = 'confetti-styles'
  style.textContent = `
    @keyframes confettiFall {
      0% {
        transform: translate(0, 0) rotate(0deg);
        opacity: 1;
      }
      100% {
        transform: translate(${Math.random() * 200 - 100}px, 100px) rotate(${Math.random() * 720 - 360}deg);
        opacity: 0;
      }
    }

    .ripple-effect {
      position: absolute;
      border-radius: 50%;
      background: rgba(255, 255, 255, 0.6);
      transform: scale(0);
      animation: ripple 0.6s ease-out;
      pointer-events: none;
    }

    @keyframes ripple {
      to {
        transform: scale(4);
        opacity: 0;
      }
    }
  `
  document.head.appendChild(style)
}

const handleStatCardHover = (type, isEntering) => {
  if (isEntering) {
    // Add subtle glow effect
    document.querySelectorAll(`.stat-card-${type}`).forEach(card => {
      card.classList.add('glow-effect')
    })
  } else {
    // Remove glow effect
    document.querySelectorAll(`.stat-card-${type}`).forEach(card => {
      card.classList.remove('glow-effect')
    })
  }
}

const triggerCelebration = () => {
  const celebrationElements = document.querySelectorAll('.achievement-card, .edu-stat-card')
  celebrationElements.forEach((element, index) => {
    setTimeout(() => {
      element.classList.add('pulse-animation')
      setTimeout(() => {
        element.classList.remove('pulse-animation')
      }, 2000)
    }, index * 100)
  })
}

// Enhanced loading state
const showLoadingState = (message = '加载中...') => {
  const loadingOverlay = document.createElement('div')
  loadingOverlay.classList.add('loading-overlay')
  loadingOverlay.innerHTML = `
    <div style="text-align: center;">
      <div class="loading-spinner"></div>
      <p style="color: white; margin-top: 20px; font-size: 1.1em;">${message}</p>
    </div>
  `
  document.body.appendChild(loadingOverlay)
  return loadingOverlay
}

const hideLoadingState = (overlay) => {
  if (overlay) {
    overlay.remove()
  }
}

// AI Assistant Methods
const sendAiMessage = async () => {
  if (!aiInput.value.trim() || aiLoading.value) return

  // Add user message
  const userMessage = {
    id: chatMessagesIdCounter.value++,
    type: 'user',
    content: aiInput.value
  }
  chatMessages.value.push(userMessage)

  const input = aiInput.value
  aiInput.value = ''
  aiLoading.value = true

  try {
    // TODO: Replace with actual AI API call
    // const response = await api.post('/ai/assistant', { message: input })

    // Simulate AI response
    await new Promise(resolve => setTimeout(resolve, 1500))

    const aiResponse = generateAiResponse(input)
    const aiMessage = {
      id: chatMessagesIdCounter.value++,
      type: 'ai',
      content: aiResponse
    }
    chatMessages.value.push(aiMessage)

    // Scroll to bottom
    await nextTick()
    scrollToBottom()

  } catch (error) {
    console.error('AI Assistant error:', error)
    const errorMessage = {
      id: chatMessagesIdCounter.value++,
      type: 'ai',
      content: '抱歉，我现在遇到了一些问题，请稍后再试。'
    }
    chatMessages.value.push(errorMessage)
  } finally {
    aiLoading.value = false
  }
}

const generateAiResponse = (userInput) => {
  const input = userInput.toLowerCase()

  if (input.includes('学习计划') || input.includes('计划')) {
    return '根据你的学习情况，我建议：\n1. 今日重点复习数学函数题目（准确率65%）\n2. 英语单词记忆：Unit 5 Vocabulary\n3. 物理错题集中练习牛顿第二定律\n\n预计学习时间：45-60分钟'
  }

  if (input.includes('数学') || input.includes('提高')) {
    return '要提高数学成绩，建议：\n📊 当前薄弱点：函数、几何\n🎯 练习策略：\n- 每日5道函数题\n- 整理错题集\n- 观看相关视频教程\n\n坚持2周，预计可提升15-20分'
  }

  if (input.includes('薄弱') || input.includes('分析')) {
    return `📈 你的薄弱知识点分析：\n数学：函数掌握度65%，几何78%\n物理：力学82%，电学70%\n英语：词汇量中等，语法需要加强\n\n建议优先攻克函数和电学知识点`
  }

  if (input.includes('资料') || input.includes('推荐')) {
    return '为你推荐的学习资料：\n📚 数学：《高中数学精选题集》\n📖 英语：《BBC Learning English》\n🔬 物理：《物理概念图解》\n\n所有资料都可在校内图书馆借阅'
  }

  return '我理解你的问题。基于你的学习数据，我建议制定个性化的学习计划。你可以告诉我想了解哪个科目的具体学习建议。'
}

const scrollToBottom = () => {
  const container = document.querySelector('.chat-messages')
  if (container) {
    container.scrollTop = container.scrollHeight
  }
}

const getProgressClass = (progress) => {
  if (progress >= 80) return 'progress-excellent'
  if (progress >= 60) return 'progress-good'
  if (progress >= 40) return 'progress-average'
  return 'progress-low'
}

const showStudyStats = () => {
  ElMessage.info('学习统计功能开发中...')
}

const goToAccuracyAnalysis = () => {
  ElMessage.info('准确率分析功能开发中...')
}

const applyAiSuggestion = () => {
  ElMessage.success('AI学习建议已应用到今日计划！')
  // TODO: Navigate to specific practice page
}

onMounted(async () => {
  await fetchDashboardStats()

  // Initialize today stats (mock data for now)
  todayStats.value = {
    studyTime: Math.floor(Math.random() * 60) + 15, // 15-75 minutes
    completedExercises: Math.floor(Math.random() * 20) + 5, // 5-25 exercises
    accuracy: Math.floor(Math.random() * 30) + 70 // 70-100%
  }

  // Initialize particles
  initParticles()

  // Draw trend chart
  nextTick(() => {
    drawTrendChart()
  })

  // Trigger welcome celebration after a short delay
  setTimeout(() => {
    if (learningStreak.value >= 7) {
      ElNotification({
        title: '🎉 太棒了！',
        message: `你已经连续学习 ${learningStreak.value} 天了，保持这个节奏！`,
        type: 'success',
        duration: 4000
      })
      triggerCelebration()
    }
  }, 2000)

  // Add entrance animations completion trigger
  setTimeout(() => {
    document.querySelectorAll('.modern-stat-card, .subject-card').forEach((element, index) => {
      setTimeout(() => {
        element.classList.add('glow-effect')
        setTimeout(() => {
          element.classList.remove('glow-effect')
        }, 1000)
      }, index * 50)
    })
  }, 1500)
})

// Initialize particle effects
const initParticles = () => {
  const container = document.querySelector('.particles-container')
  if (!container) return

  for (let i = 0; i < 15; i++) {
    const particle = document.createElement('div')
    particle.className = 'particle'

    // Random size between 2-6px
    const size = Math.random() * 4 + 2
    particle.style.width = size + 'px'
    particle.style.height = size + 'px'

    // Random position
    particle.style.left = Math.random() * 100 + '%'
    particle.style.animationDelay = Math.random() * 15 + 's'
    particle.style.animationDuration = (15 + Math.random() * 10) + 's'

    container.appendChild(particle)
  }
}
</script>

<style scoped>
.dashboard-bg {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background: linear-gradient(135deg,
    #2E3340 0%,
    #3B4252 35%,
    #485D5B 70%,
    #3A4750 100%
  );
  background-attachment: fixed;
  position: relative;
  overflow: hidden;
  animation: fogMintGradient 25s ease-in-out infinite;
}

@keyframes fogMintGradient {
  0%, 100% {
    background: linear-gradient(135deg,
      #2E3340 0%,
      #3B4252 35%,
      #485D5B 70%,
      #3A4750 100%
    );
  }
  25% {
    background: linear-gradient(145deg,
      #3B4252 0%,
      #485D5B 30%,
      #3A4750 60%,
      #2E3340 90%,
      #3B4252 100%
    );
  }
  50% {
    background: linear-gradient(125deg,
      #3A4750 0%,
      #2E3340 25%,
      #485D5B 50%,
      #3B4252 75%,
      #3A4750 100%
    );
  }
  75% {
    background: linear-gradient(155deg,
      #485D5B 0%,
      #2E3340 20%,
      #3A4750 40%,
      #3B4252 70%,
      #485D5B 100%
    );
  }
}

.dashboard-bg::before {
  content: '';
  position: absolute;
  top: -30%;
  left: -30%;
  width: 160%;
  height: 160%;
  background: radial-gradient(circle, rgba(88, 197, 165, 0.15) 0%, rgba(143, 214, 148, 0.08) 40%, rgba(242, 184, 128, 0.05) 70%, rgba(242, 184, 128, 0) 100%);
  transform: rotate(45deg) translateX(15%);
  animation: floatingOrb1 25s ease-in-out infinite;
  z-index: 0;
}

.dashboard-bg::after {
  content: '';
  position: absolute;
  bottom: -25%;
  right: -25%;
  width: 150%;
  height: 150%;
  background: radial-gradient(circle, rgba(143, 214, 148, 0.12) 0%, rgba(88, 197, 165, 0.06) 40%, rgba(242, 184, 128, 0.03) 80%, rgba(242, 184, 128, 0) 100%);
  transform: rotate(-30deg) translateY(-10%);
  animation: floatingOrb2 30s ease-in-out infinite reverse;
  z-index: 0;
}

@keyframes floatingOrb1 {
  0%, 100% { transform: rotate(45deg) translateX(15%) scale(1); }
  50% { transform: rotate(50deg) translateX(20%) scale(1.1); }
}

@keyframes floatingOrb2 {
  0%, 100% { transform: rotate(-30deg) translateY(-10%) scale(1); }
  50% { transform: rotate(-35deg) translateY(-15%) scale(1.15); }
}

/* Particle Effects */
.particles-container {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  z-index: 1;
  pointer-events: none;
}

.particle {
  position: absolute;
  background: radial-gradient(circle, rgba(255, 255, 255, 0.8), rgba(255, 255, 255, 0));
  border-radius: 50%;
  animation: floatParticle 15s infinite linear;
}

@keyframes floatParticle {
  0% {
    transform: translateY(100vh) translateX(0) scale(0);
    opacity: 0;
  }
  10% {
    opacity: 0.4;
  }
  90% {
    opacity: 0.4;
  }
  100% {
    transform: translateY(-100vh) translateX(100px) scale(1);
    opacity: 0;
  }
}


.dashboard-container {
  position: relative;
  z-index: 1;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  padding: 0;
}

.header {
  background: rgba(255, 255, 255, 0.15) !important;
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.18);
  padding: 0 20px;
  border-radius: 0 0 20px 20px;
  box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.37);
  margin-bottom: 20px;
}

.header-content {
  display: flex;
  align-items: center;
  justify-content: space-between;
  max-width: 1400px;
  margin: 0 auto;
  width: 100%;
  height: 100%;
}

.header h1 {
  color: white;
  margin: 0;
  font-size: 1.8em;
  text-shadow: 0 2px 10px rgba(0,0,0,0.3);
  font-weight: 700;
}

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 1400px;
  margin: 0 auto;
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* 统计卡片样式 */
.stats-row {
  margin-bottom: 25px;
}

.stat-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 20px;
  border-radius: 20px;
  text-align: center;
  box-shadow: 0 10px 30px rgba(0,0,0,0.2);
  position: relative;
  overflow: hidden;
  min-height: 160px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  cursor: pointer;
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.stat-card:hover, 
.stat-card-hovered {
  transform: translateY(-5px) scale(1.02);
  box-shadow: 0 20px 40px rgba(0,0,0,0.3);
}

.stat-card::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: linear-gradient(45deg, transparent, rgba(255,255,255,0.1), transparent);
  transform: rotate(45deg);
  transition: all 0.5s ease;
  z-index: 0;
}

.stat-card:hover::before {
  transform: rotate(45deg) translate(20%, 20%);
  opacity: 0.6;
}

.stat-header {
  position: relative;
  z-index: 1;
}

.stat-icon {
  font-size: 2.5em;
  margin-bottom: 10px;
  display: block;
}

.stat-title {
  font-size: 1em;
  margin: 0 0 5px 0;
  font-weight: 500;
  opacity: 0.9;
}

.stat-value {
  font-size: 2.2em;
  font-weight: bold;
  margin: 10px 0;
  position: relative;
  z-index: 1;
}

.stat-trend {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 10px;
  position: relative;
  z-index: 1;
}

.trend-chart {
  width: 60px;
  height: 30px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  padding: 4px;
}

.stat-action-btn {
  background: rgba(255, 255, 255, 0.2) !important;
  border: 1px solid rgba(255, 255, 255, 0.3) !important;
  color: white !important;
  font-weight: 500;
}

.stat-action-btn:hover {
  background: rgba(255, 255, 255, 0.3) !important;
  transform: scale(1.05);
}

/* 为不同类型统计卡片设置不同渐变 */
.stat-card-due_reviews { background: linear-gradient(135deg, #ff9a9e 0%, #fecfef 50%, #fecfef 100%); }
.stat-card-papers { background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%); }
.stat-card-mistakes { background: linear-gradient(135deg, #ffecd2 0%, #fcb69f 100%); }
.stat-card-accuracy { background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%); }

/* 学科卡片样式 */
.subjects-row {
  margin-bottom: 25px;
}

.subject-col {
  margin-bottom: 20px;
}

.subject-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 25px;
  cursor: pointer;
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  color: white;
  height: 100%;
  display: flex;
  align-items: center;
}

.subject-card:hover {
  transform: translateY(-8px) scale(1.03);
  box-shadow: 0 20px 40px rgba(0,0,0,0.3);
  border-color: rgba(255, 255, 255, 0.4);
  background: rgba(255, 255, 255, 0.15);
}

.subject-content {
  text-align: center;
  width: 100%;
}

.subject-icon {
  font-size: 3em;
  margin-bottom: 12px;
  display: block;
  transition: transform 0.3s ease;
}

.subject-card:hover .subject-icon {
  transform: scale(1.2) rotate(5deg);
}

.subject-card h3 {
  margin: 0 0 8px 0;
  font-size: 1.4em;
  font-weight: 600;
}

.subject-card p {
  margin: 0 0 15px 0;
  opacity: 0.8;
  line-height: 1.4;
  font-size: 0.9em;
}

.subject-stats {
  display: flex;
  justify-content: space-around;
  margin: 15px 0;
  padding: 12px 0;
  border-top: 1px solid rgba(255, 255, 255, 0.2);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
}

.stat-item {
  text-align: center;
}

.stat-number {
  display: block;
  font-size: 1.3em;
  font-weight: bold;
  color: #00f2fe;
}

.stat-label {
  font-size: 0.8em;
  opacity: 0.7;
}

.subject-actions {
  display: flex;
  gap: 10px;
  justify-content: center;
  margin-top: 15px;
}

/* 数据可视化区域 */
.analytics-row {
  margin-bottom: 25px;
}

.chart-card {
  background: rgba(255, 255, 255, 0.1) !important;
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.2) !important;
  border-radius: 20px !important;
  overflow: hidden;
}

.chart-card :deep(.el-card__header) {
  background: rgba(255, 255, 255, 0.1);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
  padding: 15px 20px;
  border-radius: 20px 20px 0 0 !important;
}

.chart-card :deep(.el-card__body) {
  padding: 20px;
}

.chart-card h2 {
  margin: 0;
  color: white;
  font-size: 1.3em;
  font-weight: 600;
}

.chart-container {
  height: 300px;
  width: 100%;
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
}

/* ECharts图表样式 */
.chart-container #trend-chart {
  width: 100% !important;
  height: 100% !important;
  min-height: 280px;
}

.weak-subjects {
  min-height: 200px;
}

.weak-subject-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 15px 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  cursor: pointer;
  transition: all 0.2s ease;
}

.weak-subject-item:hover {
  background: rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  transform: translateX(5px);
}

.weak-subject-item:last-child {
  border-bottom: none;
}

.subject-info {
  display: flex;
  flex-direction: column;
}

.subject-name {
  font-weight: bold;
  color: white;
  margin-bottom: 3px;
  font-size: 1.1em;
}

.mistake-count {
  font-size: 0.9em;
  opacity: 0.7;
  color: white;
}

.no-data {
  text-align: center;
  padding: 40px 20px;
  color: white;
}

.success-icon {
  font-size: 2.5em;
  margin-bottom: 15px;
  display: block;
}

/* 快速操作区域 */
.quick-actions-row {
  margin-bottom: 20px;
}

.quick-actions-card {
  background: rgba(255, 255, 255, 0.1) !important;
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.2) !important;
  border-radius: 20px !important;
}

.quick-actions-card :deep(.el-card__header) {
  background: rgba(255, 255, 255, 0.1);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
  padding: 15px 20px;
  border-radius: 20px 20px 0 0 !important;
}

.quick-actions-card :deep(.el-card__body) {
  padding: 25px;
}

.quick-actions-card h2 {
  margin: 0;
  color: white;
  font-size: 1.3em;
  font-weight: 600;
}

.quick-actions {
  display: flex;
  gap: 15px;
  justify-content: center;
  flex-wrap: wrap;
}

/* 上传对话框样式 */
:deep(.el-dialog) {
  border-radius: 20px;
  overflow: hidden;
  border: 1px solid rgba(255, 255, 255, 0.2);
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
}

:deep(.el-dialog__header) {
  background: rgba(255, 255, 255, 0.1);
  padding: 20px 20px 15px;
}

:deep(.el-dialog__body) {
  padding: 20px;
}

:deep(.el-dialog__footer) {
  background: rgba(255, 255, 255, 0.1);
  padding: 15px 20px 20px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .header h1 {
    font-size: 1.5em;
  }
  
  .stat-value {
    font-size: 1.8em;
  }
  
  .subject-card h3 {
    font-size: 1.2em;
  }
  
  .stat-trend {
    flex-direction: column;
    gap: 10px;
    align-items: flex-start;
  }
  
  .quick-actions {
    flex-direction: column;
    align-items: stretch;
  }
  
  .quick-actions .el-button {
    width: 100%;
  }
  
  .subject-actions {
    flex-direction: column;
  }
  
  .stat-card {
    min-height: 140px;
    padding: 15px;
  }

  /* Education Header Responsive */
  .education-header {
    flex-direction: column;
    gap: 20px;
    padding: 20px;
  }

  .header-left-education,
  .header-right-education {
    min-width: auto;
    width: 100%;
    justify-content: center;
    align-items: center;
    text-align: center;
  }

  .header-center-education {
    max-width: 100%;
    gap: 12px;
  }

  .edu-stat-card {
    min-width: 80px;
    padding: 12px;
  }

  .edu-stat-value {
    font-size: 1.5em;
  }

  .edu-title {
    font-size: 1.4em;
  }

  .edu-level-progress {
    min-width: auto;
    width: 100%;
    max-width: 300px;
  }

  /* Daily Motivation Responsive */
  .daily-motivation {
    padding: 0 20px;
  }

  .motivation-content {
    flex-direction: column;
    gap: 12px;
    text-align: center;
  }

  .motivation-text {
    font-size: 1.1em;
  }

  /* Learning Achievements Responsive */
  .learning-achievements {
    padding: 0 20px;
  }

  .achievement-cards {
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 16px;
  }

  .achievement-card {
    padding: 20px;
  }

  .achievement-icon {
    width: 50px;
    height: 50px;
    font-size: 2em;
  }

  .achievement-value {
    font-size: 1.5em;
  }

  .achievement-title {
    font-size: 1em;
  }

  .achievement-desc {
    font-size: 0.85em;
  }
}

@media (max-width: 480px) {
  .stat-card {
    min-height: auto;
    padding: 12px;
  }
  
  .stat-value {
    font-size: 1.6em;
  }
  
  .stat-title {
    font-size: 0.9em;
  }
  
  .subject-stats {
    flex-direction: column;
    gap: 10px;
  }

  /* Education Header for small phones */
  .education-header {
    padding: 16px;
    gap: 16px;
  }

  .header-center-education {
    gap: 8px;
  }

  .edu-stat-card {
    min-width: 70px;
    padding: 10px 8px;
  }

  .edu-stat-value {
    font-size: 1.3em;
  }

  .edu-stat-label {
    font-size: 0.8em;
  }

  .edu-logo {
    width: 48px;
    height: 48px;
    font-size: 1.5em;
  }

  .edu-title {
    font-size: 1.2em;
  }

  .edu-greeting {
    font-size: 0.9em;
  }

  /* Daily Motivation for small phones */
  .daily-motivation {
    padding: 0 16px;
  }

  .motivation-content {
    padding: 16px;
  }

  .motivation-text {
    font-size: 1em;
  }

  .motivation-detail {
    font-size: 0.9em;
  }

  /* Learning Achievements for small phones */
  .learning-achievements {
    padding: 0 16px;
  }

  .achievement-cards {
    grid-template-columns: 1fr;
    gap: 12px;
  }

  .achievement-card {
    padding: 16px;
  }

  .achievement-icon {
    width: 45px;
    height: 45px;
    font-size: 1.8em;
  }

  .achievement-value {
    font-size: 1.3em;
  }

  .achievement-title {
    font-size: 0.95em;
  }

  .achievement-desc {
    font-size: 0.8em;
  }
}

/* Education Header Layout - 护眼柔光主题 */
.education-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 32px;
  background: linear-gradient(135deg,
    rgba(46, 51, 64, 0.8) 0%,
    rgba(59, 66, 82, 0.7) 50%,
    rgba(72, 93, 91, 0.6) 100%
  );
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 0 0 24px 24px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
  margin-bottom: 24px;
  position: relative;
  overflow: hidden;
}

.education-header::before {
  content: '';
  position: absolute;
  top: 0;
  left: -100%;
  width: 100%;
  height: 100%;
  background: linear-gradient(90deg,
    transparent,
    rgba(255, 255, 255, 0.1),
    transparent
  );
  animation: headerShimmer 8s infinite;
}

@keyframes headerShimmer {
  0% { left: -100%; }
  100% { left: 100%; }
}

.header-left-education {
  display: flex;
  align-items: center;
  gap: 16px;
  flex-shrink: 0;
  min-width: 280px;
}

.edu-logo {
  width: 56px;
  height: 56px;
  border-radius: 16px;
  background: linear-gradient(135deg, #3b82f6, #8b5cf6);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.8em;
  font-weight: 700;
  color: white;
  box-shadow: 0 4px 16px rgba(59, 130, 246, 0.3);
  transition: all 0.3s ease;
}

.edu-logo:hover {
  transform: scale(1.05) rotate(2deg);
  box-shadow: 0 6px 20px rgba(59, 130, 246, 0.4);
}

.edu-welcome {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.edu-title {
  margin: 0;
  font-size: 1.6em;
  font-weight: 700;
  color: #A8E6CF;
  text-shadow: 0 2px 8px rgba(0, 0, 0, 0.3);
  background: linear-gradient(45deg, #A8E6CF, #8FD694);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.edu-greeting {
  margin: 0;
  font-size: 1em;
  color: #ECEFF4;
  font-weight: 500;
}

.header-center-education {
  flex: 1;
  display: flex;
  justify-content: center;
  align-items: center;
  max-width: 420px;
  gap: 16px;
}

.edu-stat-card {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 16px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  min-width: 100px;
  transition: all 0.3s ease;
  cursor: pointer;
}

.edu-stat-card:hover {
  transform: translateY(-4px);
  background: rgba(255, 255, 255, 0.12);
  box-shadow: 0 8px 24px rgba(88, 197, 165, 0.2);
}

.edu-stat-value {
  font-size: 1.8em;
  font-weight: 700;
  color: #58C5A5;
  text-shadow: 0 0 10px rgba(88, 197, 165, 0.3);
}

.edu-stat-label {
  font-size: 0.9em;
  color: #8892A0;
  font-weight: 500;
}

.edu-stat-unit {
  font-size: 0.8em;
  color: #58C5A5;
  font-weight: 600;
  background: rgba(88, 197, 165, 0.15);
  padding: 0.15rem 0.4rem;
  border-radius: 10px;
  display: inline-block;
}

.header-right-education {
  display: flex;
  flex-direction: column;
  gap: 12px;
  align-items: flex-end;
  flex-shrink: 0;
  min-width: 280px;
}

.edu-level-progress {
  background: rgba(255, 255, 255, 0.12);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 12px 16px;
  display: flex;
  flex-direction: column;
  gap: 8px;
  min-width: 240px;
}

.level-info {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.level-badge-education {
  font-size: 1.1em;
  font-weight: 700;
  color: white;
  text-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
  background: linear-gradient(45deg, #f59e0b, #ef4444);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.level-bar {
  width: 100%;
  height: 8px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 4px;
  overflow: hidden;
  position: relative;
}

.level-progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #f59e0b, #ef4444);
  border-radius: 4px;
  transition: width 0.3s ease;
  position: relative;
  overflow: hidden;
}

.level-progress-fill::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(90deg,
    transparent,
    rgba(255, 255, 255, 0.4),
    transparent
  );
  animation: progressShimmer 2s infinite;
}

@keyframes progressShimmer {
  0% { transform: translateX(-100%); }
  100% { transform: translateX(100%); }
}

.level-xp {
  font-size: 0.9em;
  color: rgba(255, 255, 255, 0.8);
  font-weight: 500;
}

/* Daily Motivation Styles */
.daily-motivation {
  margin-bottom: 24px;
  padding: 0 32px;
}

.motivation-content {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 16px;
  transition: all 0.3s ease;
}

.motivation-content:hover {
  background: rgba(255, 255, 255, 0.12);
  transform: translateY(-2px);
  box-shadow: 0 8px 24px rgba(88, 197, 165, 0.2);
}

.motivation-icon {
  font-size: 2em;
  animation: pulse 2s infinite;
}

.motivation-text {
  font-size: 1.2em;
  font-weight: 600;
  color: #A8E6CF;
  text-shadow: 0 0 10px rgba(168, 230, 207, 0.3);
}

.motivation-detail {
  font-size: 1em;
  color: #8892A0;
  font-weight: 500;
}

/* Learning Achievements Styles */
.learning-achievements {
  margin-bottom: 32px;
  padding: 0 32px;
}

.achievement-cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 20px;
}

.achievement-card {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 20px;
  padding: 24px;
  display: flex;
  align-items: center;
  gap: 16px;
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  cursor: pointer;
  position: relative;
  overflow: hidden;
}

.achievement-card::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0) 70%);
  opacity: 0;
  transition: opacity 0.3s ease;
  pointer-events: none;
}

.achievement-card:hover::before {
  opacity: 1;
}

.achievement-card:hover {
  transform: translateY(-6px) scale(1.02);
  box-shadow: 0 16px 32px rgba(88, 197, 165, 0.2);
}

.achievement-icon {
  font-size: 2.5em;
  width: 60px;
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 16px;
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(12px);
  flex-shrink: 0;
}

.achievement-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.achievement-title {
  font-size: 1.1em;
  font-weight: 600;
  color: #ECEFF4;
}

.achievement-value {
  font-size: 1.8em;
  font-weight: 700;
  color: #58C5A5;
  text-shadow: 0 0 10px rgba(88, 197, 165, 0.3);
}

.achievement-desc {
  font-size: 0.9em;
  color: #8892A0;
  font-weight: 500;
}

/* Specific achievement card colors - FogMint Theme */
.streak-card {
  background: linear-gradient(135deg, rgba(255, 156, 28, 0.08), rgba(255, 193, 7, 0.04));
  border-color: rgba(255, 193, 7, 0.15);
}

.streak-card .achievement-icon {
  background: linear-gradient(135deg, rgba(255, 193, 7, 0.7), rgba(255, 156, 28, 0.7));
}

.time-card {
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.08), rgba(72, 187, 163, 0.04));
  border-color: rgba(88, 197, 165, 0.15);
}

.time-card .achievement-icon {
  background: linear-gradient(135deg, rgba(88, 197, 165, 0.7), rgba(72, 187, 163, 0.7));
}

.words-card {
  background: linear-gradient(135deg, rgba(96, 165, 250, 0.08), rgba(59, 130, 246, 0.04));
  border-color: rgba(96, 165, 250, 0.15);
}

.words-card .achievement-icon {
  background: linear-gradient(135deg, rgba(96, 165, 250, 0.7), rgba(59, 130, 246, 0.7));
}

.accuracy-card {
  background: linear-gradient(135deg, rgba(255, 154, 139, 0.08), rgba(254, 215, 170, 0.04));
  border-color: rgba(255, 154, 139, 0.15);
}

.accuracy-card .achievement-icon {
  background: linear-gradient(135deg, rgba(255, 154, 139, 0.7), rgba(254, 215, 170, 0.7));
}

/* Enhanced Button Ripple Effects */
.edu-btn,
.achievement-card,
.modern-stat-card,
.subject-card,
.stat-action-btn {
  position: relative;
  overflow: hidden;
}

.edu-btn::before,
.achievement-card::before,
.modern-stat-card::before,
.subject-card::before {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  width: 0;
  height: 0;
  background: radial-gradient(circle, rgba(255, 255, 255, 0.5) 0%, transparent 70%);
  transform: translate(-50%, -50%);
  transition: width 0.6s ease, height 0.6s ease;
  border-radius: 50%;
  z-index: 1;
  pointer-events: none;
}

.edu-btn:active::before,
.achievement-card:active::before,
.modern-stat-card:active::before,
.subject-card:active::before {
  width: 300px;
  height: 300px;
}

/* Enhanced Click Feedback */
.achievement-card,
.modern-stat-card,
.stat-card,
.subject-card {
  transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

.achievement-card:active,
.modern-stat-card:active,
.stat-card:active,
.subject-card:active {
  transform: translateY(-2px) scale(0.98);
  transition: all 0.1s ease;
}

/* Entrance Animations */
@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes fadeInLeft {
  from {
    opacity: 0;
    transform: translateX(-30px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

@keyframes fadeInRight {
  from {
    opacity: 0;
    transform: translateX(30px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

@keyframes scaleIn {
  from {
    opacity: 0;
    transform: scale(0.8);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}

/* Apply entrance animations to elements */
.education-header {
  animation: fadeInDown 0.8s ease-out;
}

.daily-motivation {
  animation: fadeInLeft 0.8s ease-out 0.2s both;
}

.learning-achievements {
  animation: fadeInRight 0.8s ease-out 0.4s both;
}

.achievement-card:nth-child(1) {
  animation: fadeInUp 0.8s ease-out 0.6s both;
}

.achievement-card:nth-child(2) {
  animation: fadeInUp 0.8s ease-out 0.7s both;
}

.achievement-card:nth-child(3) {
  animation: fadeInUp 0.8s ease-out 0.8s both;
}

.achievement-card:nth-child(4) {
  animation: fadeInUp 0.8s ease-out 0.9s both;
}

.modern-stat-card {
  animation: scaleIn 0.6s ease-out;
}

.subject-card {
  animation: fadeInUp 0.8s ease-out;
}

@keyframes fadeInDown {
  from {
    opacity: 0;
    transform: translateY(-30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Enhanced Loading States */
.loading-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  backdrop-filter: blur(4px);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 9999;
}

.loading-spinner {
  width: 50px;
  height: 50px;
  border: 4px solid rgba(255, 255, 255, 0.2);
  border-top: 4px solid #4facfe;
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

/* Interactive hover enhancements */
.edu-btn {
  position: relative;
  transition: all 0.3s ease;
  overflow: hidden;
}

.edu-btn::after {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  width: 100%;
  height: 100%;
  background: linear-gradient(45deg, transparent, rgba(255, 255, 255, 0.2), transparent);
  transform: translate(-50%, -50%) scale(0);
  transition: transform 0.6s ease;
  border-radius: 8px;
}

.edu-btn:hover::after {
  transform: translate(-50%, -50%) scale(2);
}

/* Pulse animation for important elements */
@keyframes pulse {
  0%, 100% {
    transform: scale(1);
    opacity: 1;
  }
  50% {
    transform: scale(1.05);
    opacity: 0.8;
  }
}

.pulse-animation {
  animation: pulse 2s infinite;
}

/* Bounce animation for interactions */
@keyframes bounce {
  0%, 20%, 50%, 80%, 100% {
    transform: translateY(0);
  }
  40% {
    transform: translateY(-10px);
  }
  60% {
    transform: translateY(-5px);
  }
}

.bounce-animation {
  animation: bounce 1s ease;
}

/* Subtle glow effects */
.glow-effect {
  box-shadow: 0 0 20px rgba(79, 172, 254, 0.3);
  transition: box-shadow 0.3s ease;
}

.glow-effect:hover {
  box-shadow: 0 0 30px rgba(79, 172, 254, 0.5);
}

/* Modern Header Layout - Fixed Flex Structure */
.modern-header {
  position: sticky;
  top: 0;
  z-index: 50;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 32px;
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.15);
  border-radius: 0 0 24px 24px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
  margin-bottom: 32px;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 16px;
  flex-shrink: 0;
}

.user-avatar-small {
  width: 48px;
  height: 48px;
  border-radius: 50%;
  background: linear-gradient(135deg, #667eea, #764ba2);
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 1.4em;
  font-weight: bold;
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.user-info-compact {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.platform-title-compact {
  font-size: 1.4em;
  font-weight: 700;
  color: white;
  margin: 0;
  line-height: 1.1;
}

.greeting-compact {
  font-size: 0.9em;
  color: rgba(255, 255, 255, 0.8);
  margin: 0;
}

.header-center {
  flex: 1;
  display: flex;
  justify-content: center;
  max-width: 400px;
}

.stats-compact {
  display: flex;
  gap: 24px;
  background: rgba(255, 255, 255, 0.08);
  padding: 12px 20px;
  border-radius: 16px;
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.stat-item-compact {
  text-align: center;
}

.stat-value-compact {
  display: block;
  font-size: 1.1em;
  font-weight: 700;
  color: white;
  line-height: 1.2;
}

.stat-label-compact {
  display: block;
  font-size: 0.7em;
  color: rgba(255, 255, 255, 0.7);
  margin-top: 2px;
  font-weight: 500;
}

.header-right {
  display: flex;
  flex-direction: column;
  gap: 12px;
  align-items: flex-end;
  flex-shrink: 0;
}

.user-badges-compact {
  display: flex;
  gap: 8px;
  margin-bottom: 4px;
}

.badge-compact {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 6px 12px;
  border-radius: 12px;
  font-size: 0.8em;
  font-weight: 600;
  white-space: nowrap;
}

.level-compact {
  background: linear-gradient(135deg, rgba(255, 215, 0, 0.2), rgba(255, 140, 0, 0.2));
  border: 1px solid rgba(255, 215, 0, 0.3);
  color: rgba(255, 255, 255, 0.95);
}

.streak-compact {
  background: linear-gradient(135deg, rgba(220, 20, 60, 0.2), rgba(255, 69, 0, 0.2));
  border: 1px solid rgba(255, 69, 0, 0.3);
  color: rgba(255, 255, 255, 0.95);
}

.action-buttons {
  display: flex;
  gap: 12px;
}

.ai-btn-modern {
  background: linear-gradient(135deg, #667eea, #764ba2) !important;
  border: none !important;
  color: white !important;
  padding: 10px 20px !important;
  border-radius: 12px !important;
  font-weight: 600 !important;
  transition: all 0.3s ease !important;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
}

.ai-btn-modern:hover {
  transform: translateY(-2px) !important;
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.6) !important;
}

.logout-btn-modern {
  background: rgba(255, 255, 255, 0.15) !important;
  border: 1px solid rgba(255, 255, 255, 0.2) !important;
  color: rgba(255, 255, 255, 0.9) !important;
  padding: 10px 20px !important;
  border-radius: 12px !important;
  backdrop-filter: blur(8px) !important;
  transition: all 0.3s ease !important;
}

.logout-btn-modern:hover {
  background: rgba(255, 255, 255, 0.25) !important;
  color: white !important;
}

.ai-assistant-btn {
  background: linear-gradient(135deg, #667eea, #764ba2) !important;
  border: none !important;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.4);
  transition: all 0.3s ease;
}

.ai-assistant-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.6);
}

.ai-icon {
  margin-right: 8px;
  font-size: 1.1em;
}

/* Modern Stat Cards with Theme Colors */
.modern-stat-card {
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 24px !important;
  padding: 20px;
  height: 180px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  cursor: pointer;
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  position: relative;
  overflow: hidden;
}

/* Today Review Card - Pink Theme */
.modern-stat-card.stat-card-due_reviews {
  background: linear-gradient(135deg, rgba(255, 154, 158, 0.25), rgba(254, 207, 239, 0.15)) !important;
  border-color: rgba(255, 154, 158, 0.3) !important;
}

.modern-stat-card.stat-card-due_reviews:hover {
  background: linear-gradient(135deg, rgba(255, 154, 158, 0.35), rgba(254, 207, 239, 0.25)) !important;
  box-shadow: 0 20px 40px rgba(255, 154, 158, 0.3);
}

.modern-stat-card.stat-card-due_reviews .progress-excellent {
  background: linear-gradient(135deg, #ff9a9e, #fecfef) !important;
}

/* Study Time Card - Cyan Theme */
.modern-stat-card.stat-card-study_time {
  background: linear-gradient(135deg, rgba(79, 172, 254, 0.25), rgba(0, 242, 254, 0.15)) !important;
  border-color: rgba(79, 172, 254, 0.3) !important;
}

.modern-stat-card.stat-card-study_time:hover {
  background: linear-gradient(135deg, rgba(79, 172, 254, 0.35), rgba(0, 242, 254, 0.25)) !important;
  box-shadow: 0 20px 40px rgba(79, 172, 254, 0.3);
}

.modern-stat-card.stat-card-study_time .progress-excellent {
  background: linear-gradient(135deg, #4facfe, #00f2fe) !important;
}

/* Accuracy Card - Mint Green Theme */
.modern-stat-card.stat-card-accuracy {
  background: linear-gradient(135deg, rgba(168, 237, 234, 0.25), rgba(254, 214, 227, 0.15)) !important;
  border-color: rgba(168, 237, 234, 0.3) !important;
}

.modern-stat-card.stat-card-accuracy:hover {
  background: linear-gradient(135deg, rgba(168, 237, 234, 0.35), rgba(254, 214, 227, 0.25)) !important;
  box-shadow: 0 20px 40px rgba(168, 237, 234, 0.3);
}

.modern-stat-card.stat-card-accuracy .progress-excellent {
  background: linear-gradient(135deg, #a8edea, #fed6e3) !important;
}

/* Mistakes Card - Peach Theme */
.modern-stat-card.stat-card-mistakes {
  background: linear-gradient(135deg, rgba(255, 236, 210, 0.25), rgba(252, 182, 159, 0.15)) !important;
  border-color: rgba(255, 236, 210, 0.3) !important;
}

.modern-stat-card.stat-card-mistakes:hover {
  background: linear-gradient(135deg, rgba(255, 236, 210, 0.35), rgba(252, 182, 159, 0.25)) !important;
  box-shadow: 0 20px 40px rgba(255, 236, 210, 0.3);
}

.modern-stat-card.stat-card-mistakes .progress-excellent {
  background: linear-gradient(135deg, #ffecd2, #fcb69f) !important;
}

/* Papers Card - Light Blue Theme */
.modern-stat-card.stat-card-papers {
  background: linear-gradient(135deg, rgba(67, 233, 123, 0.25), rgba(56, 249, 215, 0.15)) !important;
  border-color: rgba(67, 233, 123, 0.3) !important;
}

.modern-stat-card.stat-card-papers:hover {
  background: linear-gradient(135deg, rgba(67, 233, 123, 0.35), rgba(56, 249, 215, 0.25)) !important;
  box-shadow: 0 20px 40px rgba(67, 233, 123, 0.3);
}

.modern-stat-card.stat-card-papers .progress-excellent {
  background: linear-gradient(135deg, #43e97b, #38f9d7) !important;
}

.modern-stat-card::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0) 70%);
  opacity: 0;
  transition: opacity 0.3s ease;
  pointer-events: none;
}

.modern-stat-card:hover::before {
  opacity: 1;
}

.card-hover {
  transform: translateY(-8px) scale(1.02);
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
}

.stat-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 8px;
}

.stat-icon {
  font-size: 1.8em;
  line-height: 1;
  animation: pulse 2s infinite;
}

.stat-info {
  flex: 1;
}

.stat-title {
  color: rgba(255, 255, 255, 0.95);
  font-size: 0.95em;
  font-weight: 600;
  line-height: 1.2;
}

.stat-subtitle {
  color: rgba(255, 255, 255, 0.7);
  font-size: 0.8em;
  margin-top: 2px;
  line-height: 1.2;
}

.stat-value {
  color: white;
  font-size: 1.8em;
  font-weight: 700;
  margin: 12px 0;
  text-shadow: 0 0 20px rgba(255,255,255,0.3);
}

/* Progress Bar Styles */
.stat-progress {
  display: flex;
  align-items: center;
  gap: 12px;
  margin: 8px 0;
}

.progress-bar {
  flex: 1;
  height: 6px;
  background: rgba(255, 255, 255, 0.2);
  border-radius: 3px;
  overflow: hidden;
  position: relative;
}

.progress-fill {
  height: 100%;
  border-radius: 3px;
  transition: width 1s ease-in-out;
  position: relative;
}

.progress-fill::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
  animation: shimmer 2s infinite;
}

.progress-excellent {
  background: linear-gradient(135deg, #22c55e, #16a34a);
}

.progress-good {
  background: linear-gradient(135deg, #3b82f6, #1d4ed8);
}

.progress-average {
  background: linear-gradient(135deg, #f59e0b, #d97706);
}

.progress-low {
  background: linear-gradient(135deg, #ef4444, #dc2626);
}

.progress-text {
  color: rgba(255, 255, 255, 0.9);
  font-size: 0.75em;
  font-weight: 600;
  min-width: 35px;
}

/* Subject Cards Enhancements */
.subject-card {
  background: rgba(255, 255, 255, 0.12) !important;
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px !important;
  overflow: hidden;
  position: relative;
  transition: all 0.4s ease;
}

.subject-card::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0) 70%);
  opacity: 0;
  transition: opacity 0.3s ease;
  pointer-events: none;
}

.subject-card:hover::before {
  opacity: 1;
}

.subject-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 15px 30px rgba(0, 0, 0, 0.15);
}

/* AI Assistant Sidebar Styles */
.ai-assistant-sidebar {
  position: fixed;
  top: 0;
  right: 0;
  bottom: 0;
  width: 100%;
  max-width: 420px;
  background: rgba(0, 0, 0, 0.6);
  backdrop-filter: blur(8px);
  z-index: 9999;
  display: flex;
  align-items: stretch;
}

.ai-sidebar-panel {
  background: rgba(255, 255, 255, 0.98);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  width: 100%;
  box-shadow: -10px 0 40px rgba(0, 0, 0, 0.2);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border-left: 1px solid rgba(255, 255, 255, 0.3);
}

.ai-sidebar-header {
  padding: 24px 24px 20px 24px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.08);
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.1), rgba(118, 75, 162, 0.1));
}

.ai-header-content {
  display: flex;
  align-items: center;
  gap: 16px;
  margin-bottom: 8px;
}

.ai-avatar-large {
  font-size: 2.5em;
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 8px 24px rgba(102, 126, 234, 0.3);
}

.ai-header-info h3 {
  margin: 0 0 4px 0;
  color: #1f2937;
  font-size: 1.4em;
  font-weight: 700;
}

.ai-header-info p {
  margin: 0;
  color: #6b7280;
  font-size: 0.9em;
}

.close-sidebar {
  position: absolute;
  top: 20px;
  right: 20px;
  font-size: 1.4em;
  color: #6b7280;
  padding: 8px !important;
  min-height: auto !important;
}

/* Quick Suggestions Panel */
.ai-quick-panel {
  padding: 20px 24px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.08);
  background: rgba(248, 249, 250, 0.8);
}

.ai-quick-panel h4 {
  margin: 0 0 16px 0;
  color: #1f2937;
  font-size: 1.1em;
  font-weight: 700;
}

.quick-suggestions {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.suggestion-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  background: white;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  transition: all 0.3s ease;
}

.suggestion-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12);
}

.suggestion-icon {
  font-size: 1.5em;
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #f8fafc, #e2e8f0);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.suggestion-content {
  flex: 1;
}

.suggestion-content strong {
  color: #1f2937;
  font-size: 0.95em;
  font-weight: 600;
  display: block;
  margin-bottom: 2px;
}

.suggestion-content p {
  color: #6b7280;
  font-size: 0.85em;
  margin: 0;
}

/* Progress Stats */
.ai-progress-stats {
  padding: 20px 24px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.08);
}

.ai-progress-stats h4 {
  margin: 0 0 16px 0;
  color: #1f2937;
  font-size: 1.1em;
  font-weight: 700;
}

.progress-stats-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 12px;
}

.stat-box {
  text-align: center;
  padding: 12px 8px;
  background: linear-gradient(135deg, #f8fafc, #f1f5f9);
  border-radius: 10px;
  border: 1px solid rgba(0, 0, 0, 0.04);
}

.stat-box .stat-value {
  font-size: 1.2em;
  font-weight: 700;
  color: #667eea;
  display: block;
  margin-bottom: 4px;
}

.stat-box .stat-label {
  font-size: 0.75em;
  color: #64748b;
  font-weight: 500;
}

/* Chat Section */
.ai-chat-section {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 20px 24px;
  overflow: hidden;
}

.ai-chat-section h4 {
  margin: 0 0 16px 0;
  color: #1f2937;
  font-size: 1.1em;
  font-weight: 700;
  flex-shrink: 0;
}

.chat-messages-sidebar {
  flex: 1;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 16px;
  padding-right: 8px;
}

.message-sidebar {
  display: flex;
  gap: 10px;
  max-width: 85%;
  animation: messageSlide 0.3s ease;
}

.message-sidebar.user {
  align-self: flex-end;
  flex-direction: row-reverse;
}

.message-avatar-sidebar {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1em;
  background: linear-gradient(135deg, #f8fafc, #e2e8f0);
  flex-shrink: 0;
}

.message-sidebar.user .message-avatar-sidebar {
  background: linear-gradient(135deg, #667eea, #764ba2);
}

.message-content-sidebar {
  background: #f8fafc;
  padding: 10px 14px;
  border-radius: 16px;
  color: #1f2937;
  font-size: 0.9em;
  line-height: 1.4;
  white-space: pre-wrap;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}

.message-sidebar.user .message-content-sidebar {
  background: linear-gradient(135deg, #667eea, #764ba2);
  color: white;
}

.chat-input-sidebar {
  flex-shrink: 0;
}

/* Animations */
@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.slide-right-enter-active, .slide-right-leave-active {
  transition: all 0.3s ease;
}

.slide-right-enter-from {
  opacity: 0;
  transform: translateX(100%);
}

.slide-right-leave-to {
  opacity: 0;
  transform: translateX(100%);
}

@keyframes messageSlide {
  from {
    opacity: 0;
    transform: translateX(-10px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

@keyframes shimmer {
  0% { transform: translateX(-100%); }
  100% { transform: translateX(100%); }
}

@keyframes pulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.05); }
}

@keyframes badgeGlow {
  0% { box-shadow: 0 0 8px rgba(255, 255, 255, 0.3); }
  100% { box-shadow: 0 0 16px rgba(255, 255, 255, 0.6); }
}

/* Enhanced AI Analysis Section - Visual Focus */
.ai-analysis-section {
  margin: 32px 0;
  padding: 0 32px;
}

.ai-analysis-card {
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.15), rgba(118, 75, 162, 0.1));
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 24px;
  padding: 0;
  overflow: hidden;
  position: relative;
  box-shadow: 0 12px 40px rgba(102, 126, 234, 0.25);
}

.ai-analysis-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 4px;
  background: linear-gradient(90deg, #667eea, #764ba2, #f093fb, #f5576c);
  background-size: 300% 100%;
  animation: gradientMove 4s ease-in-out infinite;
}

.ai-analysis-content {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 32px;
  gap: 32px;
}

.ai-analysis-left {
  display: flex;
  align-items: center;
  gap: 24px;
  flex: 1;
}

.ai-icon-enhanced {
  font-size: 4em;
  filter: drop-shadow(0 8px 16px rgba(102, 126, 234, 0.5));
  animation: aiFloatEnhanced 4s ease-in-out infinite;
  background: linear-gradient(135deg, #667eea, #764ba2);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

@keyframes aiFloatEnhanced {
  0%, 100% { transform: translateY(0px) scale(1); }
  50% { transform: translateY(-6px) scale(1.05); }
}

.ai-analysis-text {
  flex: 1;
}

.ai-title-enhanced {
  margin: 0 0 20px 0;
  color: white;
  font-size: 1.6em;
  font-weight: 800;
  display: flex;
  align-items: center;
  gap: 12px;
}

.sparkle {
  animation: sparkle 2s ease-in-out infinite;
}

@keyframes sparkle {
  0%, 100% { opacity: 1; transform: scale(1) rotate(0deg); }
  50% { opacity: 0.8; transform: scale(1.2) rotate(180deg); }
}

.ai-metrics {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 16px;
}

.metric-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: rgba(255, 255, 255, 0.08);
  padding: 12px 16px;
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.metric-label {
  color: rgba(255, 255, 255, 0.8);
  font-size: 0.9em;
  font-weight: 500;
}

.metric-value {
  color: white;
  font-size: 1em;
  font-weight: 700;
}

.metric-value.highlight {
  color: #4FC3F7;
  text-shadow: 0 0 10px rgba(79, 195, 247, 0.5);
}

.ai-suggestion-enhanced {
  margin: 0;
  color: rgba(255, 255, 255, 0.9);
  font-size: 0.95em;
  line-height: 1.5;
  padding: 16px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  border-left: 4px solid #4FC3F7;
}

.ai-suggestion-enhanced strong {
  color: #4FC3F7;
  font-weight: 700;
}

.ai-analysis-right {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 20px;
  flex-shrink: 0;
}

.ai-progress-ring {
  position: relative;
  width: 100px;
  height: 100px;
}

.ring-progress {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  background: conic-gradient(#4FC3F7 0deg, #4FC3F7 calc(var(--progress) * 3.6deg), rgba(255, 255, 255, 0.1) calc(var(--progress) * 3.6deg));
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  position: relative;
  animation: ringPulse 3s ease-in-out infinite;
}

.ring-progress::before {
  content: '';
  position: absolute;
  width: 80%;
  height: 80%;
  background: rgba(102, 126, 234, 0.1);
  border-radius: 50%;
  backdrop-filter: blur(8px);
}

@keyframes ringPulse {
  0%, 100% { transform: scale(1); }
  50% { transform: scale(1.05); }
}

.ring-value {
  font-size: 1.4em;
  font-weight: 700;
  color: white;
  z-index: 1;
}

.ring-label {
  font-size: 0.7em;
  color: rgba(255, 255, 255, 0.7);
  margin-top: 2px;
  z-index: 1;
}

.ai-actions-enhanced {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.primary-action {
  background: linear-gradient(135deg, #4FC3F7, #29B6F6) !important;
  border: none !important;
  color: white !important;
  padding: 12px 24px !important;
  border-radius: 12px !important;
  font-weight: 600 !important;
  transition: all 0.3s ease !important;
  box-shadow: 0 4px 15px rgba(79, 195, 247, 0.4);
}

.primary-action:hover {
  transform: translateY(-2px) !important;
  box-shadow: 0 6px 20px rgba(79, 195, 247, 0.6) !important;
}

.secondary-action {
  background: rgba(255, 255, 255, 0.15) !important;
  border: 1px solid rgba(255, 255, 255, 0.2) !important;
  color: white !important;
  padding: 12px 24px !important;
  border-radius: 12px !important;
  backdrop-filter: blur(8px) !important;
  transition: all 0.3s ease !important;
}

.secondary-action:hover {
  background: rgba(255, 255, 255, 0.25) !important;
  transform: translateY(-1px) !important;
}

@keyframes gradientMove {
  0% { background-position: 0% 50%; }
  50% { background-position: 100% 50%; }
  100% { background-position: 0% 50%; }
}

/* Layout and Spacing Fixes */
.main-content {
  padding: 0 32px 32px 32px;
  max-width: 1400px;
  margin: 0 auto;
  width: 100%;
}

.stats-row {
  margin-bottom: 32px;
}

.analytics-row {
  margin-bottom: 32px;
}

.subjects-row {
  margin-bottom: 32px;
}

/* Typography Hierarchy */
.stat-value {
  font-size: 2em;
  font-weight: 800;
  line-height: 1;
  text-shadow: 0 0 20px rgba(255,255,255,0.3);
}

.stat-title {
  font-size: 1em;
  font-weight: 600;
  line-height: 1.3;
}

.stat-subtitle {
  font-size: 0.85em;
  font-weight: 500;
  line-height: 1.2;
}

/* Chart Cards Enhancements */
.chart-card {
  background: rgba(255, 255, 255, 0.08) !important;
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.15) !important;
  border-radius: 20px !important;
  overflow: hidden;
  margin-bottom: 0;
}

.chart-card :deep(.el-card__header) {
  background: rgba(255, 255, 255, 0.05);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  padding: 20px 24px;
}

.chart-card :deep(.el-card__body) {
  padding: 24px;
}

.chart-card h2 {
  margin: 0;
  color: white;
  font-size: 1.2em;
  font-weight: 700;
}

/* Responsive Design */
@media (max-width: 768px) {
  .ai-assistant-container {
    width: 95%;
    height: 80vh;
    margin: 10px;
  }

  .welcome-section {
    flex-direction: column;
    align-items: flex-start;
    gap: 16px;
  }

  .user-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }

  .today-summary {
    align-items: flex-start;
    text-align: left;
  }

  .ai-summary-content {
    flex-direction: column;
    gap: 16px;
    text-align: center;
  }

  .platform-title {
    font-size: 1.8em;
  }

  .modern-stat-card {
    height: 160px;
    padding: 16px;
  }

  .stat-value {
    font-size: 1.5em;
  }

  .greeting-text {
    font-size: 1.1em;
  }

  .user-badges {
    justify-content: flex-start;
  }

  .ai-summary-text h3 {
    font-size: 1.2em;
  }

  .ai-summary-main {
    font-size: 1em;
  }
}

@media (max-width: 480px) {
  .header-content {
    flex-direction: column;
    gap: 16px;
    align-items: flex-start;
  }

  .user-actions {
    width: 100%;
    justify-content: flex-end;
  }

  .ai-assistant-btn {
    font-size: 0.85em;
  }

  .ai-icon {
    margin-right: 4px;
  }

  .avatar-circle {
    width: 50px;
    height: 50px;
    font-size: 1.5em;
  }

  .user-badges {
    flex-direction: column;
    gap: 8px;
    width: 100%;
  }

  .ai-summary-actions {
    flex-direction: column;
    width: 100%;
  }

  .today-summary {
    gap: 6px;
  }

  .today-stats, .today-exercises {
    font-size: 0.85em;
    padding: 6px 12px;
  }

  .ai-assistant-sidebar {
    max-width: 100%;
  }

  .progress-stats-grid {
    grid-template-columns: repeat(3, 1fr);
    gap: 8px;
  }

  .stat-box {
    padding: 8px 6px;
  }

  .ai-sidebar-panel {
    max-width: 100%;
  }
}
</style>