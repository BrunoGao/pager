<template>
  <div class="gradient-bg">
    <div class="paper-detail-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <div class="nav-breadcrumb">
            <el-button @click="goBack" icon="ArrowLeft" text>返回</el-button>
            <span class="separator">/</span>
            <h1>{{ paper?.title || '加载中...' }}</h1>
          </div>
          <div class="header-actions" v-if="paper">
            <el-button @click="viewPaper" icon="View" type="success">
              查看试卷
            </el-button>
            <el-button @click="downloadPaper" icon="Download" type="primary">
              下载试卷
            </el-button>
            <el-button @click="showExtractDialog = true" icon="DocumentAdd" type="warning">
              提取错题
            </el-button>
            <el-button @click="splitPaper" icon="Scissor" type="info" :loading="splitting">
              拆分题目
            </el-button>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content" v-loading="loading">
        <div v-if="paper" class="paper-content">
          <!-- 试卷信息 -->
          <el-card class="glass-effect paper-info-card">
            <template #header>
              <h2>试卷信息</h2>
            </template>
            <div class="paper-info-grid">
              <div class="info-item">
                <span class="label">学科:</span>
                <span class="value">{{ getSubjectName(paper.subject) }}</span>
              </div>
              <div class="info-item">
                <span class="label">年级:</span>
                <span class="value">{{ getGradeLabel(paper.grade) }}</span>
              </div>
              <div class="info-item">
                <span class="label">考试类型:</span>
                <span class="value">{{ getExamTypeLabel(paper.exam_type) }}</span>
              </div>
              <div class="info-item">
                <span class="label">考试日期:</span>
                <span class="value">{{ formatDate(paper.exam_date) }}</span>
              </div>
              <div class="info-item">
                <span class="label">总分:</span>
                <span class="value">{{ paper.total_score }}分</span>
              </div>
              <div class="info-item" v-if="paper.achieved_score">
                <span class="label">得分:</span>
                <span class="value score-highlight">{{ paper.achieved_score }}分</span>
              </div>
            </div>
            <div v-if="paper.tags && paper.tags.length" class="paper-tags">
              <el-tag v-for="tag in paper.tags" :key="tag" size="small">{{ tag }}</el-tag>
            </div>
          </el-card>

          <!-- 错题统计 -->
          <el-card class="glass-effect mistakes-stats-card">
            <template #header>
              <h2>错题统计</h2>
            </template>
            <div class="stats-grid">
              <div class="stat-item">
                <div class="stat-number">{{ mistakeStats.total }}</div>
                <div class="stat-label">总错题数</div>
              </div>
              <div class="stat-item">
                <div class="stat-number">{{ mistakeStats.due_today }}</div>
                <div class="stat-label">今日待复习</div>
              </div>
              <div class="stat-item">
                <div class="stat-number">{{ mistakeStats.mastered }}</div>
                <div class="stat-label">已掌握</div>
              </div>
              <div class="stat-item">
                <div class="stat-number">{{ Math.round(mistakeStats.accuracy) }}%</div>
                <div class="stat-label">复习准确率</div>
              </div>
            </div>
          </el-card>

          <!-- 错题列表 -->
          <el-card class="glass-effect mistakes-list-card">
            <template #header>
              <div class="card-header">
                <h2>错题列表</h2>
                <el-button @click="reviewAllMistakes" type="primary" icon="Reading">
                  开始复习
                </el-button>
              </div>
            </template>
            
            <div v-if="mistakes.length === 0" class="empty-mistakes">
              <div class="empty-icon">📝</div>
              <p>暂无错题记录</p>
              <el-button @click="showExtractDialog = true" type="primary">
                提取错题
              </el-button>
            </div>

            <div v-else class="mistakes-list">
              <div 
                class="mistake-item" 
                v-for="mistake in mistakes" 
                :key="mistake.id"
                @click="viewMistake(mistake)"
              >
                <div class="mistake-header">
                  <span class="mistake-subject">{{ getSubjectName(mistake.subject) }}</span>
                  <span class="mistake-difficulty">
                    难度: {{ '★'.repeat(mistake.difficulty) }}
                  </span>
                </div>
                
                <div class="mistake-content">
                  <div class="knowledge-points">
                    <el-tag 
                      v-for="point in mistake.knowledge_points" 
                      :key="point" 
                      size="small"
                      type="info"
                    >
                      {{ point }}
                    </el-tag>
                  </div>
                  
                  <div class="mistake-reason">
                    错因: {{ getReasonLabel(mistake.reason_tag) }}
                  </div>
                </div>

                <div class="mistake-footer">
                  <span class="review-level">
                    复习级别: {{ mistake.review_level }}
                  </span>
                  <span class="next-review" :class="getReviewStatusClass(mistake.next_review_date)">
                    {{ getReviewStatus(mistake.next_review_date) }}
                  </span>
                </div>
              </div>
            </div>
          </el-card>
        </div>
      </el-main>
    </div>

    <!-- 提取错题对话框 -->
    <el-dialog v-model="showExtractDialog" title="提取错题" width="800px">
      <div class="extract-form">
        <el-form :model="extractForm" label-width="100px">
          <el-form-item label="错题页码" required>
            <el-input-number v-model="extractForm.page" :min="1" :max="100" />
          </el-form-item>
          
          <el-form-item label="错题位置" required>
            <div class="bbox-inputs">
              <el-input-number v-model="extractForm.bbox.x" placeholder="X坐标" style="width: 120px;" />
              <el-input-number v-model="extractForm.bbox.y" placeholder="Y坐标" style="width: 120px;" />
              <el-input-number v-model="extractForm.bbox.width" placeholder="宽度" style="width: 120px;" />
              <el-input-number v-model="extractForm.bbox.height" placeholder="高度" style="width: 120px;" />
            </div>
          </el-form-item>

          <el-form-item label="知识点" required>
            <el-select 
              v-model="extractForm.knowledge_points" 
              multiple 
              filterable 
              allow-create
              placeholder="选择或输入知识点"
              style="width: 100%;"
            >
              <el-option 
                v-for="point in knowledgePointOptions" 
                :key="point" 
                :label="point" 
                :value="point" 
              />
            </el-select>
          </el-form-item>

          <el-form-item label="错误原因" required>
            <el-select v-model="extractForm.reason_tag" placeholder="选择错误原因">
              <el-option label="概念理解错误" value="concept" />
              <el-option label="计算错误" value="calc" />
              <el-option label="粗心大意" value="careless" />
              <el-option label="记忆错误" value="memory" />
              <el-option label="解题步骤错误" value="steps" />
              <el-option label="题目理解错误" value="reading" />
            </el-select>
          </el-form-item>

          <el-form-item label="难度等级">
            <el-rate v-model="extractForm.difficulty" :max="5" />
          </el-form-item>

          <el-form-item label="正确答案">
            <el-input 
              v-model="extractForm.answer" 
              type="textarea" 
              :rows="3"
              placeholder="输入正确答案" 
            />
          </el-form-item>

          <el-form-item label="解析">
            <el-input 
              v-model="extractForm.analysis" 
              type="textarea" 
              :rows="4"
              placeholder="输入题目解析" 
            />
          </el-form-item>

          <el-form-item label="备注">
            <el-input 
              v-model="extractForm.notes" 
              type="textarea" 
              :rows="2"
              placeholder="添加备注信息" 
            />
          </el-form-item>
        </el-form>
      </div>
      
      <template #footer>
        <el-button @click="showExtractDialog = false">取消</el-button>
        <el-button type="primary" @click="submitExtract" :loading="extracting">
          提取错题
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox, ElNotification } from 'element-plus'
import { ArrowLeft, Download, DocumentAdd, Reading, Scissor } from '@element-plus/icons-vue'
import api from '../services/api'
import { buildFileUrl } from '../config'

const router = useRouter()
const route = useRoute()

const paperId = ref(route.params.id)
const paper = ref(null)
const mistakes = ref([])
const loading = ref(false)
const extracting = ref(false)
const showExtractDialog = ref(false)
const splitting = ref(false)

const extractForm = reactive({
  page: 1,
  bbox: { x: 0, y: 0, width: 100, height: 50 },
  knowledge_points: [],
  reason_tag: '',
  difficulty: 3,
  answer: '',
  analysis: '',
  notes: ''
})

const mistakeStats = computed(() => {
  const total = mistakes.value.length
  const dueToday = mistakes.value.filter(m => 
    new Date(m.next_review_date) <= new Date()
  ).length
  const mastered = mistakes.value.filter(m => m.review_level >= 5).length
  
  // 简单计算准确率 (可以根据实际复习记录计算)
  const accuracy = total > 0 ? (mastered / total) * 100 : 0
  
  return { total, due_today: dueToday, mastered, accuracy }
})

const knowledgePointOptions = ref([
  '函数图像', '二次函数', '一元二次方程', '几何证明', '三角形',
  '化学方程式', '酸碱反应', '氧化还原', '有机化合物', '元素周期表',
  '牛顿定律', '电路分析', '光学', '热力学', '波动',
  '语法', '词汇', '阅读理解', '写作', '听力'
])

const fetchPaper = async () => {
  loading.value = true
  try {
    const response = await api.get(`/papers/${paperId.value}`)
    paper.value = response.data
  } catch (error) {
    ElMessage.error('获取试卷详情失败')
  } finally {
    loading.value = false
  }
}

const fetchMistakes = async () => {
  try {
    const response = await api.get('/mistakes', {
      params: { paper_id: paperId.value }
    })
    mistakes.value = response.data
  } catch (error) {
    ElMessage.error('获取错题列表失败')
  }
}

const getSubjectName = (subject) => {
  const subjects = {
    math: '数学',
    chemistry: '化学', 
    physics: '物理',
    english: '英语'
  }
  return subjects[subject] || subject
}

const getGradeLabel = (grade) => {
  const labels = {
    grade7: '七年级',
    grade8: '八年级',
    grade9: '九年级', 
    grade10: '高一',
    grade11: '高二',
    grade12: '高三'
  }
  return labels[grade] || grade
}

const getExamTypeLabel = (examType) => {
  const labels = {
    midterm: '期中考试',
    final: '期末考试',
    monthly: '月考',
    unit: '单元测试',
    practice: '练习题'
  }
  return labels[examType] || examType
}

const getReasonLabel = (reason) => {
  const labels = {
    concept: '概念理解错误',
    calc: '计算错误',
    careless: '粗心大意',
    memory: '记忆错误',
    steps: '解题步骤错误',
    reading: '题目理解错误'
  }
  return labels[reason] || reason
}

const formatDate = (dateStr) => {
  return new Date(dateStr).toLocaleDateString('zh-CN')
}

const getReviewStatus = (nextReviewDate) => {
  const now = new Date()
  const reviewDate = new Date(nextReviewDate)
  const diffDays = Math.ceil((reviewDate - now) / (1000 * 60 * 60 * 24))
  
  if (diffDays < 0) return `逾期${Math.abs(diffDays)}天`
  if (diffDays === 0) return '今日复习'
  return `${diffDays}天后复习`
}

const getReviewStatusClass = (nextReviewDate) => {
  const now = new Date()
  const reviewDate = new Date(nextReviewDate)
  const diffDays = Math.ceil((reviewDate - now) / (1000 * 60 * 60 * 24))
  
  if (diffDays < 0) return 'overdue'
  if (diffDays === 0) return 'due-today'
  return 'upcoming'
}

const goBack = () => {
  router.go(-1)
}

const downloadPaper = () => {
  // 实现试卷下载功能
  const url = buildFileUrl(`papers/${paperId.value}/file`)
  window.open(url, '_blank')
}

const viewPaper = () => {
  router.push(`/papers/${paperId.value}/view`)
}

const viewMistake = (mistake) => {
  router.push(`/mistakes/${mistake.id}`)
}

const reviewAllMistakes = () => {
  if (mistakes.value.length === 0) {
    ElMessage.warning('暂无错题可复习')
    return
  }
  router.push(`/review?paper_id=${paperId.value}`)
}

const submitExtract = async () => {
  if (!extractForm.knowledge_points.length || !extractForm.reason_tag) {
    ElMessage.error('请填写必填项')
    return
  }
  
  extracting.value = true
  try {
    await api.post('/mistakes', {
      paper_id: parseInt(paperId.value),
      page: extractForm.page,
      bbox: extractForm.bbox,
      subject: paper.value.subject,
      knowledge_points: extractForm.knowledge_points,
      reason_tag: extractForm.reason_tag,
      difficulty: extractForm.difficulty,
      answer: extractForm.answer,
      analysis: extractForm.analysis,
      notes: extractForm.notes
    })
    
    ElMessage.success('错题提取成功')
    showExtractDialog.value = false
    
    // 重置表单
    Object.assign(extractForm, {
      page: 1,
      bbox: { x: 0, y: 0, width: 100, height: 50 },
      knowledge_points: [],
      reason_tag: '',
      difficulty: 3,
      answer: '',
      analysis: '',
      notes: ''
    })
    
    // 刷新错题列表
    fetchMistakes()
  } catch (error) {
    ElMessage.error('提取失败：' + (error.response?.data?.detail || error.message))
  } finally {
    extracting.value = false
  }
}

// 拆分试卷为题目
const splitPaper = async () => {
  try {
    await ElMessageBox.confirm(
      '拆分试卷将自动识别并分割题目，此过程可能需要几分钟，确定要继续吗？',
      '确认拆分',
      {
        confirmButtonText: '确定拆分',
        cancelButtonText: '取消',
        type: 'warning',
      }
    )
    
    splitting.value = true
    const response = await api.post(`/papers/${paperId.value}/split`)
    
    if (response.data.success) {
      ElNotification.success({
        title: '拆分成功',
        message: `成功识别 ${response.data.stats.total_questions} 道题目`,
        duration: 3000
      })
    } else {
      ElMessage.error(`拆分失败: ${response.data.error}`)
    }
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('拆分失败：' + (error.response?.data?.detail || error.message))
    }
  } finally {
    splitting.value = false
  }
}

onMounted(() => {
  fetchPaper()
  fetchMistakes()
})
</script>

<style scoped>
.paper-detail-container {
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
  justify-content: space-between;
  align-items: center;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

.nav-breadcrumb {
  display: flex;
  align-items: center;
  gap: 10px;
}

.separator {
  color: rgba(255, 255, 255, 0.6);
}

.header h1 {
  color: white;
  margin: 0;
  font-size: 1.5em;
}

.header-actions {
  display: flex;
  gap: 10px;
}

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

.paper-content {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.paper-info-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.paper-info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 15px;
  margin-bottom: 15px;
}

.info-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.label {
  color: rgba(255, 255, 255, 0.8);
  font-size: 0.9em;
}

.value {
  color: white;
  font-weight: 500;
}

.score-highlight {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 3px 8px;
  border-radius: 6px;
}

.paper-tags {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.mistakes-stats-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 20px;
}

.stat-item {
  text-align: center;
  padding: 20px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 10px;
}

.stat-number {
  font-size: 2em;
  font-weight: bold;
  color: #00f2fe;
  margin-bottom: 5px;
}

.stat-label {
  color: rgba(255, 255, 255, 0.8);
  font-size: 0.9em;
}

.mistakes-list-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.empty-mistakes {
  text-align: center;
  padding: 60px 20px;
  color: rgba(255, 255, 255, 0.8);
}

.empty-icon {
  font-size: 4em;
  margin-bottom: 20px;
}

.mistakes-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.mistake-item {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 15px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.mistake-item:hover {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.3);
}

.mistake-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.mistake-subject {
  font-weight: bold;
  color: #00f2fe;
}

.mistake-difficulty {
  color: #ffd700;
  font-size: 0.9em;
}

.mistake-content {
  margin-bottom: 10px;
}

.knowledge-points {
  margin-bottom: 8px;
}

.knowledge-points .el-tag {
  margin-right: 5px;
}

.mistake-reason {
  color: rgba(255, 255, 255, 0.8);
  font-size: 0.9em;
}

.mistake-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 0.9em;
}

.review-level {
  color: rgba(255, 255, 255, 0.7);
}

.next-review.overdue {
  color: #ff6b6b;
}

.next-review.due-today {
  color: #ffa726;
}

.next-review.upcoming {
  color: #66bb6a;
}

.extract-form {
  max-height: 60vh;
  overflow-y: auto;
}

.bbox-inputs {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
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
  .header-content {
    flex-direction: column;
    gap: 15px;
  }
  
  .header-actions {
    width: 100%;
    justify-content: center;
  }
  
  .paper-info-grid {
    grid-template-columns: 1fr;
  }
  
  .stats-grid {
    grid-template-columns: repeat(2, 1fr);
  }
  
  .bbox-inputs {
    flex-direction: column;
  }
  
  .bbox-inputs > * {
    width: 100%;
  }
}
</style>