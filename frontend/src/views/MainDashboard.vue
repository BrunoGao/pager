<template>
  <div class="gradient-bg">
    <div class="main-dashboard-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <h1>🎓 学习管理平台</h1>
          <div class="user-actions">
            <el-button @click="logout" type="danger" plain>退出登录</el-button>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content" v-loading="loading">
        <!-- 今日任务概览 -->
        <el-row :gutter="20" style="margin-bottom: 30px;">
          <el-col :span="6">
            <div class="stats-card urgent clickable" @click="goToTodayReview">
              <div class="stats-icon">⏰</div>
              <h3>{{ dashboardStats.due_reviews }}</h3>
              <p>今日待复习错题</p>
              <div class="stats-action">
                <el-button type="primary" size="small" icon="ArrowRight">
                  立即复习
                </el-button>
              </div>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card papers clickable" @click="goToAllPapers">
              <div class="stats-icon">📄</div>
              <h3>{{ dashboardStats.papers_count }}</h3>
              <p>试卷总数</p>
              <div class="stats-action">
                <el-button type="success" size="small" icon="ArrowRight">
                  查看试卷
                </el-button>
              </div>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card mistakes clickable" @click="goToMistakes">
              <div class="stats-icon">❌</div>
              <h3>{{ dashboardStats.mistakes_count }}</h3>
              <p>错题总数</p>
              <div class="stats-action">
                <el-button type="warning" size="small" icon="ArrowRight">
                  错题本
                </el-button>
              </div>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card accuracy clickable" @click="goToStatistics">
              <div class="stats-icon">📊</div>
              <h3>{{ Math.round(dashboardStats.recent_accuracy) }}%</h3>
              <p>最近准确率</p>
              <div class="stats-action">
                <el-button type="info" size="small" icon="ArrowRight">
                  查看统计
                </el-button>
              </div>
            </div>
          </el-col>
        </el-row>

        <!-- 学科导航 -->
        <div class="subjects-grid">
          <div 
            class="subject-card" 
            v-for="subject in subjects" 
            :key="subject.key"
            @click="enterSubject(subject.key)"
          >
            <div class="subject-content">
              <div class="subject-icon">{{ subject.icon }}</div>
              <h2>{{ subject.name }}</h2>
              <p>{{ subject.description }}</p>
              
              <div class="subject-stats" v-if="getSubjectStats(subject.key)">
                <div class="stat-item">
                  <span class="stat-number">{{ getSubjectStats(subject.key).papers || 0 }}</span>
                  <span class="stat-label">试卷</span>
                </div>
                <div class="stat-item">
                  <span class="stat-number">{{ getSubjectStats(subject.key).mistakes || 0 }}</span>
                  <span class="stat-label">错题</span>
                </div>
                <div class="stat-item">
                  <span class="stat-number">{{ getSubjectStats(subject.key).due || 0 }}</span>
                  <span class="stat-label">待复习</span>
                </div>
              </div>

              <div class="subject-actions">
                <el-button @click.stop="uploadPaper(subject.key)" icon="Upload" size="small">
                  上传试卷
                </el-button>
                <el-button @click.stop="quickReview(subject.key)" type="primary" size="small">
                  快速复习
                </el-button>
              </div>
            </div>
          </div>
        </div>

        <!-- 薄弱知识点分析 -->
        <el-row :gutter="20" style="margin-top: 30px;">
          <el-col :span="12">
            <el-card class="glass-effect">
              <template #header>
                <h2>📉 薄弱学科分析</h2>
              </template>
              <div class="weak-subjects">
                <div 
                  v-for="subject in dashboardStats.weak_subjects" 
                  :key="subject.subject"
                  class="weak-subject-item"
                >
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
          
          <el-col :span="12">
            <el-card class="glass-effect">
              <template #header>
                <h2>📈 最近学习趋势</h2>
              </template>
              <div class="trend-chart">
                <canvas id="trend-chart" width="400" height="200"></canvas>
              </div>
            </el-card>
          </el-col>
        </el-row>

        <!-- 快速操作 -->
        <el-row style="margin-top: 30px;">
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
                <el-button @click="goToAnalytics" icon="TrendCharts" size="large">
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
    <el-dialog v-model="showUploadDialog" title="上传试卷" width="600px">
      <el-form :model="uploadForm" label-width="100px">
        <el-form-item label="试卷标题" required>
          <el-input v-model="uploadForm.title" placeholder="请输入试卷标题" />
        </el-form-item>
        <el-form-item label="学科" required>
          <el-select v-model="uploadForm.subject" placeholder="请选择学科">
            <el-option label="数学" value="math" />
            <el-option label="化学" value="chemistry" />
            <el-option label="物理" value="physics" />
            <el-option label="英语" value="english" />
          </el-select>
        </el-form-item>
        <el-form-item label="年级" required>
          <el-select v-model="uploadForm.grade" placeholder="请选择年级">
            <el-option label="七年级" value="grade7" />
            <el-option label="八年级" value="grade8" />
            <el-option label="九年级" value="grade9" />
            <el-option label="高一" value="grade10" />
            <el-option label="高二" value="grade11" />
            <el-option label="高三" value="grade12" />
          </el-select>
        </el-form-item>
        <el-form-item label="考试类型" required>
          <el-select v-model="uploadForm.exam_type" placeholder="请选择考试类型">
            <el-option label="期中考试" value="midterm" />
            <el-option label="期末考试" value="final" />
            <el-option label="月考" value="monthly" />
            <el-option label="单元测试" value="unit" />
            <el-option label="练习题" value="practice" />
          </el-select>
        </el-form-item>
        <el-form-item label="考试日期" required>
          <el-date-picker
            v-model="uploadForm.exam_date"
            type="date"
            placeholder="选择考试日期"
          />
        </el-form-item>
        <el-form-item label="总分" required>
          <el-input-number v-model="uploadForm.total_score" :min="1" :max="1000" />
        </el-form-item>
        <el-form-item label="得分">
          <el-input-number v-model="uploadForm.achieved_score" :min="0" :max="uploadForm.total_score" />
        </el-form-item>
        <el-form-item label="试卷文件" required>
          <el-upload
            ref="uploadRef"
            :auto-upload="false"
            :on-change="handleFileChange"
            accept=".pdf,.jpg,.jpeg,.png"
            drag
          >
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
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { UploadFilled, ArrowRight } from '@element-plus/icons-vue'
import { useAuthStore } from '../stores/auth'
import api from '../services/api'

const router = useRouter()
const authStore = useAuthStore()

const loading = ref(false)
const dashboardStats = ref({
  papers_count: 0,
  mistakes_count: 0,
  due_reviews: 0,
  weak_subjects: [],
  recent_accuracy: 0
})

const showUploadDialog = ref(false)
const uploading = ref(false)
const selectedFile = ref(null)

const uploadForm = reactive({
  title: '',
  subject: '',
  grade: '',
  exam_type: '',
  exam_date: null,
  total_score: 100,
  achieved_score: null
})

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

const subjectStatsMap = computed(() => {
  // 优先使用后端的 subject_stats 数据
  if (dashboardStats.value.subject_stats) {
    return dashboardStats.value.subject_stats
  }
  
  // 兜底使用 weak_subjects 数据
  const statsMap = {}
  dashboardStats.value.weak_subjects.forEach(ws => {
    statsMap[ws.subject] = {
      papers: 0,
      mistakes: ws.mistake_count,
      due: 0
    }
  })
  return statsMap
})

const fetchDashboardStats = async () => {
  loading.value = true
  try {
    const response = await api.get('/dashboard')
    dashboardStats.value = response.data
    console.log('Dashboard stats fetched:', response.data)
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
  // 显示所有试卷，滚动到学科导航区域
  const subjectsElement = document.querySelector('.subjects-grid')
  if (subjectsElement) {
    subjectsElement.scrollIntoView({ behavior: 'smooth' })
  }
}

const goToStatistics = () => {
  router.push('/statistics')
}

const handleFileChange = (file) => {
  selectedFile.value = file.raw
}

const submitUpload = async () => {
  if (!selectedFile.value) {
    ElMessage.error('请选择要上传的文件')
    return
  }
  
  if (!uploadForm.title || !uploadForm.subject || !uploadForm.grade || !uploadForm.exam_type || !uploadForm.exam_date) {
    ElMessage.error('请填写完整的试卷信息')
    return
  }
  
  uploading.value = true
  try {
    // 1. 直接上传文件到我们的服务器
    const formData = new FormData()
    formData.append('file', selectedFile.value)
    
    // 使用我们的API上传文件
    const uploadResponse = await api.post('/file/upload/', formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
    
    // 2. 创建试卷记录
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
    
    ElMessage.success('试卷上传成功')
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
    
    // 刷新统计数据
    fetchDashboardStats()
  } catch (error) {
    ElMessage.error('上传失败：' + (error.response?.data?.detail || error.message))
  } finally {
    uploading.value = false
  }
}

const drawTrendChart = () => {
  const canvas = document.getElementById('trend-chart')
  if (!canvas) return
  
  const ctx = canvas.getContext('2d')
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  
  // 模拟数据 - 最近7天的复习准确率
  const data = [75, 80, 85, 78, 90, 88, 92]
  const width = canvas.width
  const height = canvas.height
  const margin = 40
  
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
    ctx.fillStyle = '#409eff'
    ctx.beginPath()
    ctx.arc(x, y, 4, 0, 2 * Math.PI)
    ctx.fill()
  })
  
  ctx.stroke()
  
  // 添加标题
  ctx.fillStyle = '#333'
  ctx.font = 'bold 14px Arial'
  ctx.textAlign = 'center'
  ctx.fillText('最近7天复习准确率趋势', width / 2, 20)
}

const logout = () => {
  authStore.logout()
  router.push('/login')
}

onMounted(() => {
  fetchDashboardStats()
  setTimeout(() => {
    drawTrendChart()
  }, 100)
})
</script>

<style scoped>
.main-dashboard-container {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

.header {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: none;
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
  padding: 0 20px;
}

.header-content {
  display: flex;
  align-items: center;
  justify-content: space-between;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

.header h1 {
  color: white;
  margin: 0;
  font-size: 1.8em;
  text-shadow: 0 2px 10px rgba(0,0,0,0.3);
}

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

.stats-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 25px;
  border-radius: 15px;
  text-align: center;
  box-shadow: 0 10px 25px rgba(0,0,0,0.1);
  position: relative;
  overflow: hidden;
  min-height: 180px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  transition: all 0.3s ease;
}

.stats-card.clickable {
  cursor: pointer;
}

.stats-card.clickable:hover {
  transform: translateY(-5px);
  box-shadow: 0 15px 35px rgba(0,0,0,0.2);
}

.stats-card.urgent {
  background: linear-gradient(135deg, #ff6b6b 0%, #ff8e53 100%);
}

.stats-card.papers {
  background: linear-gradient(135deg, #4ecdc4 0%, #26d0ce 100%);
}

.stats-card.mistakes {
  background: linear-gradient(135deg, #ffa726 0%, #ff7043 100%);
}

.stats-card.accuracy {
  background: linear-gradient(135deg, #42a5f5 0%, #478ed1 100%);
}

.stats-card h3 {
  font-size: 2.5em;
  margin: 10px 0;
  font-weight: bold;
}

.stats-card p {
  margin: 0;
  opacity: 0.9;
  font-size: 1.1em;
}

.stats-icon {
  position: absolute;
  top: 15px;
  right: 15px;
  font-size: 2em;
  opacity: 0.3;
}

.stats-action {
  margin-top: 15px;
}

.stats-action .el-button {
  background: rgba(255, 255, 255, 0.2);
  border: 1px solid rgba(255, 255, 255, 0.3);
  color: white;
}

.stats-action .el-button:hover {
  background: rgba(255, 255, 255, 0.3);
  transform: scale(1.05);
}

.subjects-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 20px;
  margin: 30px 0;
}

.subject-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 30px;
  cursor: pointer;
  transition: all 0.3s ease;
  color: white;
}

.subject-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 15px 35px rgba(0,0,0,0.2);
  border-color: rgba(255, 255, 255, 0.4);
}

.subject-content {
  text-align: center;
}

.subject-icon {
  font-size: 4em;
  margin-bottom: 15px;
}

.subject-card h2 {
  margin: 0 0 10px 0;
  font-size: 1.8em;
}

.subject-card p {
  margin: 0 0 20px 0;
  opacity: 0.8;
  line-height: 1.5;
}

.subject-stats {
  display: flex;
  justify-content: space-around;
  margin: 20px 0;
  padding: 15px 0;
  border-top: 1px solid rgba(255, 255, 255, 0.2);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
}

.stat-item {
  text-align: center;
}

.stat-number {
  display: block;
  font-size: 1.5em;
  font-weight: bold;
  color: #00f2fe;
}

.stat-label {
  font-size: 0.9em;
  opacity: 0.7;
}

.subject-actions {
  display: flex;
  gap: 10px;
  justify-content: center;
  margin-top: 20px;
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
  margin-bottom: 5px;
}

.mistake-count {
  font-size: 0.9em;
  opacity: 0.7;
  color: white;
}

.quick-actions-card {
  text-align: center;
}

.quick-actions {
  display: flex;
  gap: 15px;
  justify-content: center;
  flex-wrap: wrap;
}

.no-data {
  text-align: center;
  padding: 50px 20px;
  color: white;
}

.success-icon {
  font-size: 3em;
  margin-bottom: 15px;
}

.trend-chart {
  height: 220px;
  display: flex;
  justify-content: center;
  align-items: center;
}

:deep(.el-card__header) {
  background: rgba(255, 255, 255, 0.1);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
}

:deep(.el-card__body) {
  background: rgba(255, 255, 255, 0.05);
}

:deep(.el-card h2) {
  margin: 0;
  color: white;
}

@media (max-width: 768px) {
  .subjects-grid {
    grid-template-columns: 1fr;
  }
  
  .quick-actions {
    flex-direction: column;
    align-items: center;
  }
  
  .subject-actions {
    flex-direction: column;
  }
  
  .stats-card h3 {
    font-size: 2em;
  }
}
</style>