<template>
  <div class="paper-viewer-enhanced gradient-bg">
    <!-- 顶部导航栏 -->
    <div class="top-header glass-effect">
      <div class="header-content">
        <div class="nav-section">
          <el-button @click="goBack" icon="ArrowLeft" text class="back-btn">返回</el-button>
          <span class="separator">/</span>
          <h1 class="page-title">{{ paper?.title || '试卷预览' }}</h1>
        </div>
        <div class="header-actions">
          <el-button @click="batchImport" icon="Upload" class="action-btn">
            批量导入题库
          </el-button>
          <el-button @click="exportJSON" icon="Download" class="action-btn">
            导出JSON
          </el-button>
        </div>
      </div>
    </div>

    <!-- 主内容区域 -->
    <div class="main-container" v-loading="loading">
      <div class="content-grid">
        <!-- 左侧面板：PDF 预览 -->
        <aside class="left-panel">
          <PaperPreviewPanel
            :file-url="paperFileUrl"
            :file-type="getFileType(paper?.file_key)"
            :upload-time="formatDate(paper?.created_at)"
            :is-image-file="isImageFile"
            :is-pdf-file="isPdfFile"
            :marked-regions="markedRegions"
            @extract-all="handleExtractAll"
            @extract-selection="handleExtractSelection"
            @download="downloadPaper"
            @highlight-question="highlightQuestion"
          />
        </aside>

        <!-- 右侧面板：题目提取与分析 -->
        <section class="right-panel">
          <!-- 题目提取模块 -->
          <QuestionExtractionPanel
            :auto-questions="autoExtractedQuestions"
            :saved-questions="savedQuestions"
            @save-question="handleSaveQuestion"
            @edit-question="handleEditQuestion"
            @delete-question="handleDeleteQuestion"
            @reparse-question="handleReparseQuestion"
            @view-question="handleViewQuestion"
          />

          <!-- AI 分析模块 -->
          <AIAnalysisPanel :questions="allQuestions" />

          <!-- 知识图谱模块 -->
          <KnowledgeTreePanel
            :questions="allQuestions"
            @view-question="handleViewQuestion"
          />
        </section>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { ArrowLeft, Upload, Download } from '@element-plus/icons-vue'
import { useAuthStore } from '../stores/auth'
import { buildFileUrl } from '../config'
import api from '../services/api'
import PaperPreviewPanel from '../components/PaperPreviewPanel.vue'
import QuestionExtractionPanel from '../components/QuestionExtractionPanel.vue'
import AIAnalysisPanel from '../components/AIAnalysisPanel.vue'
import KnowledgeTreePanel from '../components/KnowledgeTreePanel.vue'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const paperId = ref(route.params.id)
const paper = ref(null)
const loading = ref(false)

// 题目数据
const autoExtractedQuestions = ref([]) // AI 自动提取的题目
const savedQuestions = ref([]) // 已保存到题库的题目
const markedRegions = ref([]) // 标注的题目区域

const paperFileUrl = computed(() => {
  if (!paper.value || !authStore.token) return ''
  return buildFileUrl(`papers/${paperId.value}/file`, { access_token: authStore.token })
})

const isImageFile = computed(() => {
  if (!paper.value) return false
  const ext = paper.value.file_key.toLowerCase()
  return ext.includes('.jpg') || ext.includes('.jpeg') || ext.includes('.png')
})

const isPdfFile = computed(() => {
  if (!paper.value) return false
  return paper.value.file_key.toLowerCase().includes('.pdf')
})

const allQuestions = computed(() => {
  return [...autoExtractedQuestions.value, ...savedQuestions.value]
})

const fetchPaper = async () => {
  loading.value = true
  try {
    const response = await api.get(`/papers/${paperId.value}`)
    paper.value = response.data
  } catch (error) {
    ElMessage.error('获取试卷信息失败')
    console.error('fetchPaper error:', error)
  } finally {
    loading.value = false
  }
}

const fetchQuestions = async () => {
  try {
    const response = await api.get('/questions', {
      params: { paper_id: paperId.value }
    })
    savedQuestions.value = response.data
  } catch (error) {
    console.error('fetchQuestions error:', error)
  }
}

const handleExtractAll = async () => {
  try {
    await ElMessageBox.confirm(
      'AI 将自动识别并提取全部题目，此过程可能需要几分钟，确定继续吗？',
      '确认自动提取',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )

    loading.value = true

    const response = await api.post(
      `/papers/${paperId.value}/split`,
      {},
      { timeout: 300000 }
    )

    if (response.data.success) {
      ElMessage.success({
        message: `AI 成功识别 ${response.data.stats.total_questions} 道题目`,
        duration: 3000
      })

      // 模拟 AI 提取结果（实际应从后端获取）
      autoExtractedQuestions.value = response.data.questions || []

      // 更新标注区域
      markedRegions.value = autoExtractedQuestions.value.map((q, index) => ({
        questionId: q.id || index,
        number: index + 1,
        page: q.page || 1,
        x: q.position?.[0] || 100,
        y: q.position?.[1] || 100 + index * 100,
        width: q.position?.[2] - q.position?.[0] || 400,
        height: q.position?.[3] - q.position?.[1] || 80
      }))

      await fetchQuestions()
    } else {
      ElMessage.error(`提取失败: ${response.data.error}`)
    }
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('自动提取失败：' + (error.response?.data?.detail || error.message))
    }
  } finally {
    loading.value = false
  }
}

const handleExtractSelection = (selection) => {
  ElMessage.info('选区提取功能开发中，将调用 OCR + AI 解析该区域')
  console.log('Selection:', selection)
}

const handleSaveQuestion = async (question) => {
  try {
    await api.post('/questions', {
      paper_id: parseInt(paperId.value),
      question_type: question.type || question.question_type,
      subject: paper.value.subject,
      grade: paper.value.grade,
      question_content: question.question,
      options: question.options,
      correct_answer: question.answer,
      knowledge_points: question.knowledge_points || [],
      difficulty: question.difficulty || 3,
      explanation: question.analysis || ''
    })

    ElMessage.success('题目已保存到题库')
    await fetchQuestions()
  } catch (error) {
    ElMessage.error('保存失败：' + (error.response?.data?.detail || error.message))
  }
}

const handleEditQuestion = (question) => {
  ElMessage.info('编辑功能开发中')
}

const handleDeleteQuestion = async (question) => {
  try {
    await ElMessageBox.confirm('确定要删除这道题目吗？', '确认删除', {
      type: 'warning'
    })

    await api.delete(`/questions/${question.id}`)
    ElMessage.success('删除成功')
    await fetchQuestions()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

const handleReparseQuestion = async (question) => {
  ElMessage.info('调用 AI 重新解析题目...')
  // TODO: 调用 AI API 重新解析
}

const handleViewQuestion = (question) => {
  // 高亮对应的 PDF 区域
  const region = markedRegions.value.find(r => r.questionId === question.id)
  if (region) {
    highlightQuestion(question.id)
  }
}

const highlightQuestion = (questionId) => {
  console.log('Highlight question:', questionId)
  // TODO: 实现高亮效果
}

const downloadPaper = () => {
  if (!paper.value || !authStore.token) return
  const url = buildFileUrl(`papers/${paperId.value}/file`, { access_token: authStore.token })
  window.open(url, '_blank')
}

const batchImport = () => {
  ElMessage.info('批量导入功能开发中')
}

const exportJSON = () => {
  const data = {
    paper: paper.value,
    questions: allQuestions.value,
    timestamp: new Date().toISOString()
  }

  const blob = new Blob([JSON.stringify(data, null, 2)], {
    type: 'application/json'
  })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `paper_${paperId.value}_${Date.now()}.json`
  a.click()
  URL.revokeObjectURL(url)

  ElMessage.success('JSON 导出成功')
}

const getFileType = (filename) => {
  if (!filename) return '未知'
  const ext = filename.toLowerCase()
  if (ext.includes('.pdf')) return 'PDF'
  if (ext.includes('.jpg') || ext.includes('.jpeg')) return 'JPEG'
  if (ext.includes('.png')) return 'PNG'
  return '未知'
}

const formatDate = (dateStr) => {
  if (!dateStr) return '未知'
  return new Date(dateStr).toLocaleString('zh-CN')
}

const goBack = () => {
  router.go(-1)
}

onMounted(() => {
  fetchPaper()
  fetchQuestions()
})
</script>

<style scoped>
.paper-viewer-enhanced {
  min-height: 100vh;
  background: linear-gradient(135deg, #2E3340 0%, #3B4252 40%, #485D5B 80%, #3A4750 100%);
  position: relative;
  overflow-x: hidden;
}

.gradient-bg::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(106, 176, 231, 0.1) 0%, transparent 50%);
  animation: rotate 30s linear infinite;
  pointer-events: none;
}

@keyframes rotate {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.top-header {
  position: sticky;
  top: 0;
  z-index: 100;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  padding: 0 30px;
}

.header-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
  max-width: 1800px;
  margin: 0 auto;
  padding: 20px 0;
}

.nav-section {
  display: flex;
  align-items: center;
  gap: 15px;
}

.back-btn {
  color: #B8D4E3;
  font-weight: 600;
}

.back-btn:hover {
  color: white;
}

.separator {
  color: rgba(184, 212, 227, 0.5);
}

.page-title {
  color: white;
  margin: 0;
  font-size: 1.5rem;
  font-weight: 600;
}

.header-actions {
  display: flex;
  gap: 12px;
}

.action-btn {
  background: linear-gradient(135deg, #7AA7FF 0%, #9D6DFF 100%);
  border: none;
  color: white;
  font-weight: 600;
  padding: 10px 20px;
  border-radius: 8px;
  transition: all 0.3s ease;
}

.action-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(122, 167, 255, 0.5);
}

.main-container {
  position: relative;
  z-index: 1;
  padding: 30px;
  max-width: 1800px;
  margin: 0 auto;
}

.content-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 30px;
  align-items: start;
}

.left-panel {
  position: sticky;
  top: 100px;
  max-height: calc(100vh - 120px);
  overflow: hidden;
}

.right-panel {
  display: flex;
  flex-direction: column;
  gap: 0;
}

/* 玻璃效果 */
.glass-effect {
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.1);
}

/* 响应式设计 */
@media (max-width: 1400px) {
  .content-grid {
    grid-template-columns: 1fr;
  }

  .left-panel {
    position: static;
    max-height: none;
  }
}

@media (max-width: 768px) {
  .top-header {
    padding: 0 15px;
  }

  .header-content {
    flex-direction: column;
    gap: 15px;
    align-items: flex-start;
  }

  .header-actions {
    width: 100%;
    flex-wrap: wrap;
  }

  .main-container {
    padding: 15px;
  }

  .content-grid {
    gap: 20px;
  }
}
</style>
