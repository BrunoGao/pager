<template>
  <div class="dashboard-bg">
    <div class="dashboard-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <h1>🎓 学习管理平台</h1>
          <div class="user-actions">
            <el-button @click="logout" type="danger" plain size="default">退出登录</el-button>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content" v-loading="loading">
        <!-- 主统计卡片 -->
        <el-row :gutter="20" class="stats-row">
          <el-col :xs="12" :sm="6" v-for="(stat, index) in statCards" :key="index">
            <div class="stat-card" 
                 :class="['stat-card-' + stat.type]" 
                 @click="stat.clickHandler"
                 @mouseenter="hoveredCard = stat.type"
                 @mouseleave="hoveredCard = ''">
              <div class="stat-header">
                <div class="stat-icon">{{ stat.icon }}</div>
                <div class="stat-title">{{ stat.title }}</div>
              </div>
              <div class="stat-value">{{ stat.value }}</div>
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

        <!-- 数据可视化区域 -->
        <el-row :gutter="20" class="analytics-row">
          <el-col :xs="24" :md="12">
            <el-card class="glass-effect chart-card">
              <template #header>
                <h2>📈 学习趋势</h2>
              </template>
              <div class="chart-container">
                <canvas id="trend-chart" width="400" height="200"></canvas>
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
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElNotification } from 'element-plus'
import { UploadFilled, Upload, Clock, List, TrendCharts, Reading } from '@element-plus/icons-vue'
import { useAuthStore } from '../stores/auth'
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
    clickHandler: () => goToTodayReview(),
    action: {
      text: '立即复习',
      handler: () => goToTodayReview()
    },
    trend: generateTrendData(dashboardStats.value.due_reviews)
  },
  {
    type: 'papers',
    title: '试卷总数',
    value: dashboardStats.value.papers_count,
    icon: '📄',
    color: 'papers',
    clickHandler: () => goToAllPapers(),
    action: {
      text: '查看试卷',
      handler: () => goToAllPapers()
    },
    trend: generateTrendData(dashboardStats.value.papers_count)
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

// 绘制主趋势图
const drawTrendChart = () => {
  const canvas = document.getElementById('trend-chart')
  if (!canvas) return
  
  const ctx = canvas.getContext('2d')
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  
  // 模拟数据 - 最近7天的学习准确率
  const data = [75, 80, 85, 78, 90, 88, 92]
  const width = canvas.width
  const height = canvas.height
  const margin = 40
  
  // 绘制网格
  ctx.strokeStyle = 'rgba(255, 255, 255, 0.2)'
  ctx.lineWidth = 1
  
  // 水平网格线
  for (let i = 0; i <= 5; i++) {
    const y = margin + (i * (height - 2 * margin)) / 5
    ctx.beginPath()
    ctx.moveTo(margin, y)
    ctx.lineTo(width - margin, y)
    ctx.stroke()
  }
  
  // 垂直网格线
  for (let i = 0; i <= 7; i++) {
    const x = margin + (i * (width - 2 * margin)) / 7
    ctx.beginPath()
    ctx.moveTo(x, margin)
    ctx.lineTo(x, height - margin)
    ctx.stroke()
  }
  
  // 绘制趋势线
  ctx.strokeStyle = '#4facfe'
  ctx.lineWidth = 3
  ctx.beginPath()
  
  data.forEach((value, index) => {
    const x = margin + (index * (width - 2 * margin)) / (data.length - 1)
    const y = height - margin - ((value - 60) / 40) * (height - 2 * margin)
    
    if (index === 0) {
      ctx.moveTo(x, y)
    } else {
      ctx.lineTo(x, y)
    }
    
    // 绘制数据点
    ctx.fillStyle = '#ffffff'
    ctx.beginPath()
    ctx.arc(x, y, 4, 0, 2 * Math.PI)
    ctx.fill()
  })
  
  ctx.stroke()
  
  // 添加标题
  ctx.fillStyle = '#ffffff'
  ctx.font = 'bold 14px Arial'
  ctx.textAlign = 'center'
  ctx.fillText('最近7天学习趋势', width / 2, 20)
}

const logout = () => {
  authStore.logout()
  router.push('/login')
}

onMounted(async () => {
  await fetchDashboardStats()
})
</script>

<style scoped>
.dashboard-bg {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  position: relative;
  overflow-x: hidden;
}

.dashboard-bg::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0) 70%);
  transform: rotate(30deg);
  z-index: 0;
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
.stat-card-due_reviews { background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%); }
.stat-card-papers { background: linear-gradient(135deg, #4ecdc4 0%, #26d0ce 100%); }
.stat-card-mistakes { background: linear-gradient(135deg, #ffa726 0%, #ff7043 100%); }
.stat-card-accuracy { background: linear-gradient(135deg, #66bb6a 0%, #43a047 100%); }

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
  height: 200px;
  display: flex;
  align-items: center;
  justify-content: center;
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
}
</style>