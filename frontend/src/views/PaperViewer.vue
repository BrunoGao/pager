<template>
  <div class="gradient-bg">
    <div class="paper-viewer-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <div class="nav-breadcrumb">
            <el-button @click="goBack" icon="ArrowLeft" text>返回</el-button>
            <span class="separator">/</span>
            <h1>{{ paper?.title || '加载中...' }}</h1>
          </div>
          <div class="header-actions" v-if="paper">
            <el-button @click="splitPaper" icon="Scissor" type="info" :loading="splitting">
              拆分题目
            </el-button>
            <el-button @click="showQuestionBank = true" icon="Collection" type="primary">
              题库管理
            </el-button>
            <el-button @click="addQuestionMode = true" icon="Plus" type="success">
              添加题目
            </el-button>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content" v-loading="loading">
        <div v-if="paper" class="paper-content">
          <!-- 试卷预览和题目提取 -->
          <el-row :gutter="20">
            <!-- 左侧：试卷预览 -->
            <el-col :span="12">
              <el-card class="glass-effect paper-preview-card">
                <template #header>
                  <div class="card-header">
                    <h2>📄 试卷预览</h2>
                    <el-button @click="downloadPaper" icon="Download" size="small">
                      下载原文件
                    </el-button>
                  </div>
                </template>
                
                <div class="paper-preview">
                  <!-- 如果是图片格式 -->
                  <div v-if="isImageFile" class="image-preview">
                    <img :src="paperFileUrl" alt="试卷预览" @load="onImageLoad" />
                  </div>
                  
                  <!-- 如果是PDF格式 -->
                  <div v-else-if="isPdfFile" class="pdf-preview">
                    <div class="pdf-container">
                      <div class="pdf-options">
                        <el-button @click="openInNewTab" type="primary" icon="View">在新标签页中打开</el-button>
                        <el-button @click="downloadPaper" type="success" icon="Download">下载文件</el-button>
                      </div>
                      <iframe 
                        :src="paperFileUrl" 
                        width="100%" 
                        height="600px"
                        frameborder="0"
                        @load="onPdfLoad"
                        @error="onPdfError"
                      ></iframe>
                      <div v-if="pdfError" class="pdf-error">
                        <p>PDF预览失败，这可能是由于浏览器安全限制</p>
                        <p>请尝试以下方案：</p>
                        <el-button @click="openInNewTab" type="primary">在新标签页中打开</el-button>
                        <el-button @click="downloadPaper" type="success">下载到本地</el-button>
                      </div>
                    </div>
                  </div>
                  
                  <!-- 文件信息 -->
                  <div class="file-info">
                    <p><strong>文件类型:</strong> {{ getFileType(paper.file_key) }}</p>
                    <p><strong>上传时间:</strong> {{ formatDate(paper.created_at) }}</p>
                  </div>
                </div>
              </el-card>
            </el-col>

            <!-- 右侧：题目提取 -->
            <el-col :span="12">
              <el-card class="glass-effect question-extract-card">
                <template #header>
                  <h2>🎯 题目提取</h2>
                </template>
                
                <!-- 快速添加题目 -->
                <div v-if="addQuestionMode" class="quick-add-question">
                  <el-form :model="newQuestion" label-width="80px" size="small">
                    <el-form-item label="题目类型">
                      <el-select v-model="newQuestion.question_type" placeholder="选择题目类型">
                        <el-option label="选择题" value="choice" />
                        <el-option label="填空题" value="fill_blank" />
                        <el-option label="计算题" value="calculation" />
                        <el-option label="问答题" value="essay" />
                      </el-select>
                    </el-form-item>
                    
                    <el-form-item label="题目内容">
                      <el-input 
                        v-model="newQuestion.question_content"
                        type="textarea"
                        :rows="3"
                        placeholder="输入题目内容..."
                      />
                    </el-form-item>

                    <!-- 选择题选项 -->
                    <div v-if="newQuestion.question_type === 'choice'" class="choice-options">
                      <el-form-item label="选项A">
                        <el-input v-model="newQuestion.options.A" placeholder="选项A内容" />
                      </el-form-item>
                      <el-form-item label="选项B">
                        <el-input v-model="newQuestion.options.B" placeholder="选项B内容" />
                      </el-form-item>
                      <el-form-item label="选项C">
                        <el-input v-model="newQuestion.options.C" placeholder="选项C内容" />
                      </el-form-item>
                      <el-form-item label="选项D">
                        <el-input v-model="newQuestion.options.D" placeholder="选项D内容" />
                      </el-form-item>
                    </div>

                    <el-form-item label="正确答案">
                      <el-input v-model="newQuestion.correct_answer" placeholder="输入正确答案" />
                    </el-form-item>

                    <el-form-item label="知识点">
                      <el-select 
                        v-model="newQuestion.knowledge_points" 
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

                    <el-form-item label="难度等级">
                      <el-rate v-model="newQuestion.difficulty" :max="5" />
                    </el-form-item>

                    <el-form-item label="解析">
                      <el-input 
                        v-model="newQuestion.explanation"
                        type="textarea"
                        :rows="2"
                        placeholder="题目解析（可选）"
                      />
                    </el-form-item>

                    <div class="question-actions">
                      <el-button @click="cancelAddQuestion" size="small">取消</el-button>
                      <el-button @click="saveQuestion" type="primary" size="small" :loading="saving">
                        保存到题库
                      </el-button>
                    </div>
                  </el-form>
                </div>

                <!-- 题目提取提示 -->
                <div v-else class="extract-tips">
                  <div class="tip-item">
                    <el-icon class="tip-icon"><Document /></el-icon>
                    <div class="tip-content">
                      <h4>📝 手动提取题目</h4>
                      <p>点击"添加题目"按钮，手动输入试卷中的题目内容，建立个人题库</p>
                    </div>
                  </div>
                  
                  <div class="tip-item">
                    <el-icon class="tip-icon"><Search /></el-icon>
                    <div class="tip-content">
                      <h4>🔍 题目搜索</h4>
                      <p>支持按学科、难度、知识点等条件搜索和筛选题目</p>
                    </div>
                  </div>
                  
                  <div class="tip-item">
                    <el-icon class="tip-icon"><Collection /></el-icon>
                    <div class="tip-content">
                      <h4>📚 题库管理</h4>
                      <p>创建题目集合，分类管理题目，方便复习和练习</p>
                    </div>
                  </div>
                </div>
              </el-card>
            </el-col>
          </el-row>

          <!-- 已提取的题目列表 -->
          <el-card class="glass-effect questions-list-card" style="margin-top: 20px;">
            <template #header>
              <div class="card-header">
                <h2>📋 试卷题目 ({{ questions.length }})</h2>
                <div class="search-controls">
                  <el-input
                    v-model="searchQuery"
                    placeholder="搜索题目..."
                    style="width: 200px; margin-right: 10px;"
                    clearable
                    @input="handleSearch"
                  >
                    <template #prefix>
                      <el-icon><Search /></el-icon>
                    </template>
                  </el-input>
                  <el-select v-model="filterDifficulty" placeholder="难度" style="width: 100px;" @change="handleFilter">
                    <el-option label="全部" value="" />
                    <el-option label="1星" :value="1" />
                    <el-option label="2星" :value="2" />
                    <el-option label="3星" :value="3" />
                    <el-option label="4星" :value="4" />
                    <el-option label="5星" :value="5" />
                  </el-select>
                </div>
              </div>
            </template>

            <div v-if="filteredQuestions.length === 0" class="empty-questions">
              <div class="empty-icon">📝</div>
              <p>暂无题目，点击"添加题目"开始提取</p>
            </div>

            <div v-else class="questions-list">
              <div 
                class="question-item" 
                v-for="question in filteredQuestions" 
                :key="question.id"
              >
                <div class="question-header">
                  <div class="question-meta">
                    <el-tag :type="getQuestionTypeColor(question.question_type)">
                      {{ getQuestionTypeLabel(question.question_type) }}
                    </el-tag>
                    <span class="difficulty">
                      难度: {{ '★'.repeat(question.difficulty) }}
                    </span>
                  </div>
                  <div class="question-actions">
                    <el-button @click="editQuestion(question)" size="small" icon="Edit">编辑</el-button>
                    <el-button @click="deleteQuestion(question.id)" size="small" type="danger" icon="Delete">删除</el-button>
                  </div>
                </div>

                <div class="question-content">
                  <div class="question-text">{{ question.question_content }}</div>
                  
                  <!-- 题目图片 -->
                  <div v-if="question.images && question.images.length > 0" class="question-images">
                    <div v-for="image in question.images" :key="image.filename" class="image-container">
                      <img 
                        :src="getImageUrl(image.path)" 
                        :alt="`题目${question.question_content.substring(0, 20)}的图片`"
                        class="question-image"
                        @error="onImageError"
                      />
                      <div class="image-info">
                        <small>{{ image.width }}×{{ image.height }} {{ image.format }}</small>
                      </div>
                    </div>
                  </div>

                  <!-- 选择题选项 -->
                  <div v-if="(question.question_type === 'choice' || question.question_type === 'single_choice' || question.question_type === 'multiple_choice') && question.options" class="choice-options-display">
                    <div v-for="(option, key) in question.options" :key="key" class="option-item">
                      <strong>{{ key }}.</strong> {{ option }}
                    </div>
                  </div>
                  
                  <div class="question-answer">
                    <strong>答案:</strong> {{ question.correct_answer }}
                  </div>
                  
                  <div v-if="question.explanation" class="question-explanation">
                    <strong>解析:</strong> {{ question.explanation }}
                  </div>
                </div>

                <div class="question-footer">
                  <div class="knowledge-points">
                    <el-tag 
                      v-for="point in question.knowledge_points" 
                      :key="point" 
                      size="small"
                      type="info"
                    >
                      {{ point }}
                    </el-tag>
                  </div>
                  <span class="created-time">{{ formatDate(question.created_at) }}</span>
                </div>
              </div>
            </div>
          </el-card>
        </div>
      </el-main>
    </div>

    <!-- 题库管理对话框 -->
    <el-dialog v-model="showQuestionBank" title="题库管理" width="800px">
      <div class="question-bank-content">
        <el-tabs v-model="activeTab">
          <el-tab-pane label="我的题库" name="mybank">
            <div class="my-questions">
              <p>题库功能开发中，敬请期待...</p>
            </div>
          </el-tab-pane>
          <el-tab-pane label="题目搜索" name="search">
            <div class="question-search">
              <p>搜索功能开发中，敬请期待...</p>
            </div>
          </el-tab-pane>
        </el-tabs>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox, ElNotification } from 'element-plus'
import { ArrowLeft, Download, Document, Search, Collection, Edit, Delete, Plus, Scissor } from '@element-plus/icons-vue'
import api from '../services/api'
import { useAuthStore } from '../stores/auth'
import { buildFileUrl, getConfig } from '../config'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const paperId = ref(route.params.id)
const paper = ref(null)
const questions = ref([])
const loading = ref(false)
const saving = ref(false)
const splitting = ref(false)
const addQuestionMode = ref(false)
const showQuestionBank = ref(false)
const activeTab = ref('mybank')
const pdfError = ref(false)

const searchQuery = ref('')
const filterDifficulty = ref('')

const newQuestion = reactive({
  question_type: 'choice',
  question_content: '',
  options: { A: '', B: '', C: '', D: '' },
  correct_answer: '',
  knowledge_points: [],
  difficulty: 3,
  explanation: ''
})

const knowledgePointOptions = ref([
  '函数图像', '二次函数', '一元二次方程', '几何证明', '三角形',
  '化学方程式', '酸碱反应', '氧化还原', '有机化合物', '元素周期表',
  '牛顿定律', '电路分析', '光学', '热力学', '波动',
  '语法', '词汇', '阅读理解', '写作', '听力'
])

const paperFileUrl = computed(() => {
  if (!paper.value || !authStore.token) {
    console.log('paperFileUrl: Missing paper or token', { paper: !!paper.value, token: !!authStore.token })
    return ''
  }
  const url = buildFileUrl(`papers/${paperId.value}/file`, { access_token: authStore.token })
  console.log('paperFileUrl generated:', url)
  return url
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

const filteredQuestions = computed(() => {
  return questions.value.filter(question => {
    const matchesSearch = !searchQuery.value || 
      question.question_content.toLowerCase().includes(searchQuery.value.toLowerCase())
    const matchesDifficulty = !filterDifficulty.value || question.difficulty === filterDifficulty.value
    
    return matchesSearch && matchesDifficulty
  })
})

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

const fetchQuestions = async () => {
  try {
    const response = await api.get('/questions', {
      params: { paper_id: paperId.value }
    })
    questions.value = response.data
  } catch (error) {
    ElMessage.error('获取题目列表失败')
  }
}

const getFileType = (filename) => {
  const ext = filename.toLowerCase()
  if (ext.includes('.pdf')) return 'PDF'
  if (ext.includes('.jpg') || ext.includes('.jpeg')) return 'JPEG图片'
  if (ext.includes('.png')) return 'PNG图片'
  return '未知'
}

const getQuestionTypeLabel = (type) => {
  const labels = {
    choice: '选择题',
    single_choice: '选择题',
    multiple_choice: '多选题',
    fill_blank: '填空题',
    calculation: '计算题',
    essay: '问答题',
    solve: '解答题',
    true_false: '判断题',
    subjective: '主观题'
  }
  return labels[type] || type
}

const getQuestionTypeColor = (type) => {
  const colors = {
    choice: 'primary',
    single_choice: 'primary',
    multiple_choice: 'primary',
    fill_blank: 'success',
    calculation: 'warning',
    essay: 'info',
    solve: 'warning',
    true_false: 'success',
    subjective: 'info'
  }
  return colors[type] || 'info'
}

const formatDate = (dateStr) => {
  return new Date(dateStr).toLocaleString('zh-CN')
}

const getImageUrl = (imagePath) => {
  // 构建图片URL，使用配置系统
  const config = getConfig()
  // 图片静态文件不需要/api前缀
  const baseUrl = config.FILE_BASE_URL.replace('/api', '') || 'http://192.168.1.83:8888'
  return `${baseUrl}/${imagePath}`
}

const onImageError = (event) => {
  console.error('图片加载失败:', event.target.src)
  // 可以设置默认图片或隐藏图片
  event.target.style.display = 'none'
}

const saveQuestion = async () => {
  if (!newQuestion.question_content || !newQuestion.correct_answer) {
    ElMessage.error('请填写题目内容和正确答案')
    return
  }
  
  saving.value = true
  try {
    await api.post('/questions', {
      paper_id: parseInt(paperId.value),
      question_type: newQuestion.question_type,
      subject: paper.value.subject,
      grade: paper.value.grade,
      question_content: newQuestion.question_content,
      options: newQuestion.question_type === 'choice' ? newQuestion.options : null,
      correct_answer: newQuestion.correct_answer,
      knowledge_points: newQuestion.knowledge_points,
      difficulty: newQuestion.difficulty,
      explanation: newQuestion.explanation
    })
    
    ElMessage.success('题目保存成功')
    cancelAddQuestion()
    fetchQuestions()
  } catch (error) {
    ElMessage.error('保存失败：' + (error.response?.data?.detail || error.message))
  } finally {
    saving.value = false
  }
}

const cancelAddQuestion = () => {
  addQuestionMode.value = false
  Object.assign(newQuestion, {
    question_type: 'choice',
    question_content: '',
    options: { A: '', B: '', C: '', D: '' },
    correct_answer: '',
    knowledge_points: [],
    difficulty: 3,
    explanation: ''
  })
}

const editQuestion = (question) => {
  ElMessage.info('编辑功能开发中...')
}

const deleteQuestion = async (questionId) => {
  try {
    await ElMessageBox.confirm('确定要删除这个题目吗？', '确认删除', {
      type: 'warning'
    })
    
    await api.delete(`/questions/${questionId}`)
    ElMessage.success('删除成功')
    fetchQuestions()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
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
    const response = await api.post(`/papers/${paperId.value}/split`, {}, { timeout: 300000 })
    
    if (response.data.success) {
      ElNotification.success({
        title: '拆分成功',
        message: `成功识别 ${response.data.stats.total_questions} 道题目`,
        duration: 3000
      })
      // 刷新题目列表
      fetchQuestions()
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

const downloadPaper = () => {
  if (!paper.value || !authStore.token) return
  const url = buildFileUrl(`papers/${paperId.value}/file`, { access_token: authStore.token })
  window.open(url, '_blank')
}

const openInNewTab = () => {
  if (!paper.value || !authStore.token) return
  const url = buildFileUrl(`papers/${paperId.value}/file`, { access_token: authStore.token })
  window.open(url, '_blank')
}

const handleSearch = () => {
  // 搜索逻辑已在computed中处理
}

const handleFilter = () => {
  // 过滤逻辑已在computed中处理
}

const onImageLoad = () => {
  // 图片加载完成
}

const onPdfLoad = () => {
  console.log('PDF loaded successfully')
  pdfError.value = false
}

const onPdfError = (error) => {
  console.error('PDF load error:', error)
  pdfError.value = true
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
.paper-viewer-container {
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
  max-width: 1400px;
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
  max-width: 1400px;
  margin: 0 auto;
  width: 100%;
}

.paper-preview img {
  width: 100%;
  max-height: 600px;
  object-fit: contain;
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.1);
}

.file-info {
  margin-top: 15px;
  padding: 10px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  color: rgba(255, 255, 255, 0.9);
}

.pdf-options {
  margin-bottom: 15px;
  display: flex;
  gap: 10px;
  justify-content: center;
}

.pdf-error {
  margin-top: 15px;
  padding: 20px;
  background: rgba(255, 193, 7, 0.1);
  border: 1px solid rgba(255, 193, 7, 0.3);
  border-radius: 8px;
  text-align: center;
  color: rgba(255, 255, 255, 0.9);
}

.pdf-error p {
  margin-bottom: 15px;
}

.pdf-error .el-button {
  margin: 0 5px;
}

.extract-tips {
  padding: 20px 0;
}

.tip-item {
  display: flex;
  align-items: flex-start;
  margin-bottom: 20px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 10px;
}

.tip-icon {
  font-size: 24px;
  color: #409eff;
  margin-right: 15px;
  margin-top: 5px;
}

.tip-content h4 {
  margin: 0 0 8px 0;
  color: white;
  font-size: 1.1em;
}

.tip-content p {
  margin: 0;
  color: rgba(255, 255, 255, 0.8);
  line-height: 1.5;
}

.quick-add-question {
  padding: 20px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 10px;
}

.choice-options {
  margin: 10px 0;
}

.question-actions {
  display: flex;
  gap: 10px;
  justify-content: flex-end;
  margin-top: 15px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin: 0;
}

.search-controls {
  display: flex;
  align-items: center;
}

.empty-questions {
  text-align: center;
  padding: 60px 20px;
  color: rgba(255, 255, 255, 0.8);
}

.empty-icon {
  font-size: 4em;
  margin-bottom: 20px;
}

.questions-list {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.question-item {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 20px;
  transition: all 0.3s ease;
}

.question-item:hover {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.3);
}

.question-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.question-meta {
  display: flex;
  align-items: center;
  gap: 15px;
}

.difficulty {
  color: #ffd700;
  font-size: 0.9em;
}

.question-content {
  margin-bottom: 15px;
}

.question-text {
  color: white;
  font-size: 1.1em;
  line-height: 1.6;
  margin-bottom: 10px;
}

.question-images {
  margin: 15px 0;
  display: flex;
  flex-wrap: wrap;
  gap: 15px;
}

.image-container {
  position: relative;
  max-width: 100%;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.question-image {
  max-width: 100%;
  max-height: 400px;
  width: auto;
  height: auto;
  display: block;
  border-radius: 8px;
  transition: transform 0.3s ease;
}

.question-image:hover {
  transform: scale(1.05);
  cursor: pointer;
}

.image-info {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  background: linear-gradient(transparent, rgba(0, 0, 0, 0.7));
  color: white;
  padding: 8px;
  font-size: 12px;
  text-align: center;
}

.choice-options-display {
  margin: 10px 0;
  padding-left: 20px;
}

.option-item {
  color: rgba(255, 255, 255, 0.9);
  margin-bottom: 5px;
}

.question-answer {
  color: #67c23a;
  font-weight: 500;
  margin-bottom: 8px;
}

.question-explanation {
  color: rgba(255, 255, 255, 0.8);
  font-style: italic;
}

.question-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 15px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.knowledge-points {
  display: flex;
  gap: 5px;
  flex-wrap: wrap;
}

.created-time {
  color: rgba(255, 255, 255, 0.6);
  font-size: 0.9em;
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
  
  .question-header {
    flex-direction: column;
    gap: 10px;
    align-items: flex-start;
  }
  
  .question-footer {
    flex-direction: column;
    gap: 10px;
    align-items: flex-start;
  }
}
</style>