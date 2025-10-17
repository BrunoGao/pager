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
                  <!-- 学而思风格的题目卡片 -->
                  <div class="xueersi-question-card">
                    <!-- 题目头部：编号 + 分值 -->
                    <div class="xueersi-header">
                      <div class="xueersi-number">
                        <div class="number-circle">{{ getQuestionNumber(question) }}</div>
                      </div>
                      <div class="xueersi-score">
                        <span class="score-badge">{{ extractScore(question) }}</span>
                      </div>
                    </div>

                    <!-- 题目内容区域 -->
                    <div class="xueersi-content">
                      <div class="xueersi-text" v-html="formatQuestionTextXueersi(question.question_content)"></div>

                      <!-- 题目图片 -->
                      <div v-if="question.images && question.images.length > 0" class="xueersi-images">
                        <div v-for="(image, index) in question.images" :key="getImageKey(image, index)" class="xueersi-image-container">
                          <img
                            :src="getImageUrl(image, question.id, index)"
                            :alt="`题目${question.id || index + 1}的图片`"
                            class="xueersi-image"
                            @error="onImageError"
                            @click="openImageModal(image)"
                          />
                        </div>
                      </div>
                    </div>

                    <!-- 选项区域 -->
                    <div v-if="(question.question_type === 'choice' || question.question_type === 'single_choice' || question.question_type === 'multiple_choice') && question.options" class="xueersi-options">
                      <div
                        v-for="(option, key) in question.options"
                        :key="key"
                        class="xueersi-option"
                        :class="{ selected: isOptionSelected(question, key) }"
                        @click="selectOption(question, key)"
                      >
                        <div class="option-circle">{{ key }}</div>
                        <div class="option-text">{{ option }}</div>
                      </div>
                    </div>

                    <!-- 答案区域 -->
                    <div class="xueersi-answer-section">
                      <div class="xueersi-answer-toggle" @click="toggleAnswer(question.id)">
                        <span class="toggle-icon">{{ showAnswers[question.id] ? '📖' : '📕' }}</span>
                        <span class="toggle-text">{{ showAnswers[question.id] ? '收起解析' : '展开解析' }}</span>
                        <span class="toggle-arrow">{{ showAnswers[question.id] ? '▲' : '▼' }}</span>
                      </div>

                      <div v-show="showAnswers[question.id]" class="xueersi-answer-content">
                        <div class="xueersi-answer-item">
                          <div class="answer-label">【答案】</div>
                          <div class="answer-text">{{ question.correct_answer }}</div>
                        </div>
                        <div v-if="question.explanation" class="xueersi-explanation-item">
                          <div class="explanation-label">【解析】</div>
                          <div class="explanation-text">{{ question.explanation }}</div>
                        </div>
                      </div>
                    </div>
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
import { buildFileUrl, appConfig } from '../config'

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
const showAnswers = ref({}) // 控制答案显示状态
const selectedOptions = ref({}) // 选中选项状态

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

// 计算选项是否被选中
const isOptionSelected = (question, optionKey) => {
  const questionId = question.id || questions.value.indexOf(question)
  const selected = selectedOptions.value[questionId] || []
  return selected.includes(optionKey)
}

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
    console.error('fetchQuestions error:', error)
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

const getImageUrl = (image, questionId, index) => {
  // 构建图片URL，支持多种数据格式
  // 检测当前环境并设置正确的后端地址
  let baseUrl = 'http://localhost:8888'  // 默认后端地址

  // 根据当前主机动态调整后端地址（后端固定在8888端口）
  const currentHost = window.location.hostname
  if (currentHost !== 'localhost' && currentHost !== '127.0.0.1') {
    // 如果前端不在本地，使用相同的主机地址但端口固定为8888
    baseUrl = `http://${currentHost}:8888`
  }

  // 尝试从配置中获取，但确保格式正确
  if (appConfig.FILE_BASE_URL && appConfig.FILE_BASE_URL.includes('://')) {
    // 如果FILE_BASE_URL是完整的URL格式，提取基础部分
    const url = new URL(appConfig.FILE_BASE_URL)
    // 确保端口是8888
    if (url.port !== '8888') {
      baseUrl = `${url.protocol}//${url.hostname}:8888`
    } else {
      baseUrl = `${url.protocol}//${url.host}`
    }
  }

  // 检查image是否为有效
  if (!image) {
    return 'https://via.placeholder.com/300x200?text=No+Image+Data'
  }

  // *** 优先处理字符串格式 ***
  if (typeof image === 'string') {
    if (image.startsWith('http')) {
      return image
    } else if (image.startsWith('/images/')) {
      // 如果是完整的图片路径
      return `${baseUrl}${image}`
    } else if (image.includes('.')) {
      // 如果是文件名格式
      return `${baseUrl}/images/${image}`
    } else {
      return `${baseUrl}/${image.replace(/^\/+/, '')}`
    }
  }

  // *** 兼容对象格式 ***
  if (typeof image === 'object') {
    // v3提取器返回的图片对象
    if (image.uri) {
      return `${baseUrl}${image.uri}`
    }

    // 兼容旧格式
    if (image.path) {
      return `${baseUrl}/${image.path.replace(/^\/+/, '')}`
    }

    // 兼容其他可能的字段名
    if (image.filename) {
      return `${baseUrl}/images/${image.filename}`
    }

    if (image.key) {
      // 新的格式：图片文件名在 key 字段中
      return `${baseUrl}/images/${image.key}`
    }

    if (image.url) {
      return image.url.startsWith('http') ? image.url : `${baseUrl}${image.url}`
    }
  }

  // 默认占位图片
  return 'https://via.placeholder.com/300x200?text=Invalid+Image+Format'
}

const onImageError = (event) => {
  console.error('图片加载失败:', event.target.src)

  // 显示友好的错误提示
  const imageContainer = event.target.closest('.image-container')
  if (imageContainer) {
    const errorDiv = document.createElement('div')
    errorDiv.className = 'image-error-placeholder'
    errorDiv.innerHTML = `
      <div class="error-content">
        <div class="error-icon">🖼️</div>
        <div class="error-text">图片加载失败</div>
      </div>
    `
    event.target.parentNode.replaceChild(errorDiv, event.target)
  }
}

const getImageKey = (image, index) => {
  // 生成唯一的key用于v-for
  if (typeof image === 'string') {
    return image
  }
  if (image && image.uri) {
    return image.uri
  }
  if (image && image.key) {
    return image.key
  }
  if (image && image.filename) {
    return image.filename
  }
  return index
}

const extractFilename = (path) => {
  // 从路径中提取文件名
  if (!path) return ''
  const parts = path.split('/')
  return parts[parts.length - 1]
}

const openImageModal = (image) => {
  // 打开图片模态框或灯箱
  const url = getImageUrl(image)
  window.open(url, '_blank')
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

const getQuestionNumber = (question) => {
  // 获取题目编号，优先使用question_number字段，然后使用ID
  const baseNumber = question.question_number || questions.value.indexOf(question) + 1
  return baseNumber.toString()
}

const toggleAnswer = (questionId) => {
  showAnswers.value[questionId] = !showAnswers.value[questionId]
}

const selectOption = (question, optionKey) => {
  const questionId = question.id || questions.value.indexOf(question)
  if (!selectedOptions.value[questionId]) {
    selectedOptions.value[questionId] = []
  }

  const selected = selectedOptions.value[questionId]
  const index = selected.indexOf(optionKey)

  if (question.question_type === 'multiple_choice') {
    // 多选题：切换选择状态
    if (index > -1) {
      selected.splice(index, 1)
    } else {
      selected.push(optionKey)
    }
  } else {
    // 单选题：只能选择一个
    selectedOptions.value[questionId] = [optionKey]
  }
}

const formatQuestionText = (text) => {
  if (!text) return ''

  let formatted = text

  // 1. 先处理题目开头部分（在第一个子题之前）
  formatted = formatted.replace(/^([^()]+?)(?=\(\d+\))/, (match, prefix) => {
    return `<div class="question-prefix">${prefix.trim()}</div>`
  })

  // 2. 处理坐标点格式 A(0,1), B(2,0) → A(0, 1), B(2, 0)
  formatted = formatted.replace(/([A-Z])\(([^)]+)\)/g, (match, letter, coords) => {
    const formattedCoords = coords.replace(/,/g, ', ')
    return `<span class="coordinate">${letter}(${formattedCoords})</span>`
  })

  // 3. 处理数学符号 △ABC, ∠ABC 等
  formatted = formatted.replace(/[△∠⊙⊥∥∠∝∞∑∏∫√±×÷][A-Z]+/g, (match) => {
    return `<span class="math-symbol">${match}</span>`
  })

  // 4. 处理分数形式 (1/2), (3/4) 等
  formatted = formatted.replace(/\((\d+)\/(\d+)\)/g, '<span class="math-symbol">$1/$2</span>')

  // 5. 处理子题 (1), (2), (3) → 换行并缩进
  formatted = formatted.replace(/\((\d+)\)([^()]*?)(?=\(\d+\)|$)/g, (match, num, content) => {
    // 清理内容，处理标点符号
    content = content.trim()
      .replace(/；/g, '；<br>')  // 分号后换行
      .replace(/，(?=[^，]*[。；？])/, '，<br>')  // 在某些逗号后换行
      .replace(/\.\s*(?=[^。]*\(\d+\))/, '。<br>')  // 句号后如果有子题就换行

    return `<div class="sub-question"><span class="question-number">(${num})</span>${content}</div>`
  })

  // 6. 处理题目前缀的特殊格式（如分值等）
  formatted = formatted.replace(/(\d+\.?\d*\s*分)/g, '<span class="score-text">$1</span>')

  // 7. 处理特殊的数学术语
  formatted = formatted.replace(/(直角坐标系|对称|面积|坐标)/g, '<span class="math-term">$1</span>')

  return formatted
}

const extractScore = (question) => {
  // 从题目内容中提取分值
  const text = question.question_content || ''
  const scoreMatch = text.match(/(\d+\.?\d*)\s*分/)
  return scoreMatch ? `${scoreMatch[1]}分` : '未标分'
}

const formatQuestionTextXueersi = (text) => {
  if (!text) return ''

  let formatted = text

  // 1. 移除分值信息，因为我们在头部显示
  formatted = formatted.replace(/^\d+\.?\d*\s*分[：:]\s*/, '')

  // 2. 处理数学符号 - 使用更专业的格式
  formatted = formatted.replace(/[△∠⊙⊥∥∠∝∞∑∏∫√±×÷][A-Z]+/g, (match) => {
    return `<span class="xueersi-math">${match}</span>`
  })

  // 3. 处理坐标点 - 学而思风格
  formatted = formatted.replace(/([A-Z])([A-Z]?\(([^)]+)\))/g, (match, firstLetter, rest, coords) => {
    const formattedCoords = coords.replace(/,/g, ', ')
    return `<span class="xueersi-coordinate">${firstLetter}${rest.includes('(') ? rest : `(${formattedCoords})`}</span>`
  })

  // 4. 处理子题 - 更清晰的分隔
  formatted = formatted.replace(/\((\d+)\)([^()]*?)(?=\(\d+\)|$)/g, (match, num, content) => {
    return `<div class="xueersi-subquestion">
      <div class="subquestion-number">(${num})</div>
      <div class="subquestion-content">${content.trim()}</div>
    </div>`
  })

  // 5. 处理分数
  formatted = formatted.replace(/(\d+)\/(\d+)/g, '<span class="xueersi-fraction">$1<span class="fraction-line">/</span>$2</span>')

  // 6. 处理重要的数学术语
  formatted = formatted.replace(/(直角坐标系|对称|面积|坐标|函数|图像|距离)/g, '<span class="xueersi-term">$1</span>')

  return formatted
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

/* === 题目内容区域优化 === */
.question-content {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* === 学而思风格题目卡片 === */
.xueersi-question-card {
  background: white;
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  overflow: hidden;
  border: 1px solid rgba(0, 0, 0, 0.06);
  margin-bottom: 24px;
  transition: all 0.3s ease;
}

.xueersi-question-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 40px rgba(0, 0, 0, 0.18);
}

/* 题目头部 */
.xueersi-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 15px 20px;
}

.xueersi-number .number-circle {
  background: rgba(255, 255, 255, 0.2);
  color: white;
  font-weight: bold;
  font-size: 1.1em;
  padding: 8px 16px;
  border-radius: 20px;
  min-width: 80px;
  text-align: center;
  backdrop-filter: blur(10px);
}

.xueersi-score .score-badge {
  background: #ff4757;
  color: white;
  font-weight: 600;
  font-size: 0.9em;
  padding: 6px 12px;
  border-radius: 15px;
  box-shadow: 0 2px 8px rgba(255, 71, 87, 0.3);
}

/* 题目内容 */
.xueersi-content {
  padding: 20px;
  background: white;
}

.xueersi-text {
  color: #2c3e50;
  font-size: 1.1em;
  line-height: 1.7;
  margin-bottom: 15px;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
}

/* 学而思数学格式 */
.xueersi-text :deep(.xueersi-math) {
  font-family: 'Cambria Math', 'Times New Roman', serif;
  color: #3498db;
  font-weight: 500;
  margin: 0 2px;
}

.xueersi-text :deep(.xueersi-coordinate) {
  font-family: 'Courier New', monospace;
  background: #e8f4fd;
  color: #2980b9;
  padding: 2px 6px;
  border-radius: 4px;
  margin: 0 3px;
  font-weight: 500;
  border: 1px solid #bee5eb;
}

.xueersi-text :deep(.xueersi-term) {
  color: #27ae60;
  font-weight: 500;
  margin: 0 2px;
}

.xueersi-text :deep(.xueersi-fraction) {
  display: inline-block;
  text-align: center;
  margin: 0 2px;
  font-family: 'Cambria Math', serif;
  color: #2c3e50;
}

.xueersi-text :deep(.fraction-line) {
  display: block;
  border-bottom: 1px solid #2c3e50;
  margin: 1px 0;
  font-size: 0.8em;
}

/* 子题样式 */
.xueersi-text :deep(.xueersi-subquestion) {
  display: flex;
  margin: 15px 0;
  padding: 15px;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #3498db;
  align-items: flex-start;
}

.xueersi-text :deep(.subquestion-number) {
  color: #3498db;
  font-weight: bold;
  font-size: 1.1em;
  margin-right: 12px;
  min-width: 30px;
  flex-shrink: 0;
}

.xueersi-text :deep(.subquestion-content) {
  flex: 1;
  line-height: 1.6;
  color: #34495e;
}

/* 图片样式 */
.xueersi-images {
  margin: 15px 0;
  display: flex;
  flex-wrap: wrap;
  gap: 15px;
  justify-content: center;
}

.xueersi-image-container {
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  border: 2px solid #e1e8ed;
  background: white;
  transition: all 0.3s ease;
  max-width: 280px;
}

.xueersi-image-container:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
  border-color: #3498db;
}

.xueersi-image {
  max-width: 100%;
  max-height: 220px;
  width: auto;
  height: auto;
  display: block;
  cursor: pointer;
  transition: transform 0.3s ease;
}

.xueersi-image:hover {
  transform: scale(1.02);
}

/* 选项样式 */
.xueersi-options {
  padding: 0 20px 20px;
  background: white;
}

.xueersi-option {
  display: flex;
  align-items: center;
  padding: 15px;
  margin: 10px 0;
  background: #f8f9fa;
  border: 2px solid #e9ecef;
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
}

.xueersi-option:hover {
  background: #e3f2fd;
  border-color: #3498db;
  transform: translateX(5px);
}

.xueersi-option.selected {
  background: #e3f2fd;
  border-color: #2196f3;
  box-shadow: 0 0 20px rgba(33, 150, 243, 0.2);
}

.xueersi-option.selected::before {
  content: '✓';
  position: absolute;
  top: 8px;
  right: 8px;
  background: #2196f3;
  color: white;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: bold;
}

.option-circle {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  font-weight: bold;
  font-size: 1.1em;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 15px;
  flex-shrink: 0;
  box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
}

.option-text {
  color: #2c3e50;
  font-size: 1em;
  line-height: 1.5;
  flex: 1;
}

/* 答案区域 */
.xueersi-answer-section {
  background: #f8f9fa;
  border-top: 1px solid #e9ecef;
}

.xueersi-answer-toggle {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 15px;
  cursor: pointer;
  color: #6c757d;
  font-weight: 500;
  transition: all 0.3s ease;
  user-select: none;
}

.xueersi-answer-toggle:hover {
  background: #e9ecef;
  color: #495057;
}

.toggle-icon {
  font-size: 1.2em;
}

.toggle-text {
  font-size: 0.95em;
}

.toggle-arrow {
  font-size: 0.8em;
  transition: transform 0.3s ease;
}

.xueersi-answer-content {
  padding: 0 20px 20px;
  background: white;
}

.xueersi-answer-item {
  display: flex;
  margin-bottom: 15px;
  padding: 15px;
  background: #d4edda;
  border-radius: 8px;
  border-left: 4px solid #28a745;
}

.xueersi-explanation-item {
  display: flex;
  padding: 15px;
  background: #fff3cd;
  border-radius: 8px;
  border-left: 4px solid #ffc107;
}

.answer-label, .explanation-label {
  font-weight: bold;
  color: #495057;
  margin-right: 10px;
  min-width: 60px;
  flex-shrink: 0;
}

.answer-text {
  color: #155724;
  font-weight: 500;
  flex: 1;
}

.explanation-text {
  color: #856404;
  line-height: 1.6;
  flex: 1;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .xueersi-header {
    flex-direction: column;
    gap: 10px;
    text-align: center;
  }

  .xueersi-content {
    padding: 15px;
  }

  .xueersi-text :deep(.xueersi-subquestion) {
    flex-direction: column;
    gap: 8px;
  }

  .xueersi-text :deep(.subquestion-number) {
    margin-right: 0;
    margin-bottom: 5px;
  }

  .xueersi-images {
    flex-direction: column;
    align-items: center;
  }

  .xueersi-image-container {
    max-width: 100%;
  }

  .xueersi-answer-item,
  .xueersi-explanation-item {
    flex-direction: column;
    gap: 8px;
  }

  .answer-label, .explanation-label {
    margin-right: 0;
    margin-bottom: 5px;
  }
}

/* 题目主体区域 */
.question-main {
  background: rgba(255, 255, 255, 0.08);
  border-radius: 12px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.15);
}

.question-stem {
  display: flex;
  gap: 15px;
  margin-bottom: 15px;
}

.question-number {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  font-weight: bold;
  font-size: 1.1em;
  padding: 8px 15px;
  border-radius: 8px;
  min-width: 80px;
  text-align: center;
  flex-shrink: 0;
}

.question-text {
  color: white;
  font-size: 1.1em;
  line-height: 1.8;
  flex: 1;
  padding: 8px 0;
  white-space: pre-wrap;
  word-wrap: break-word;
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

/* 题目文本格式化 */
.question-text :deep(.math-symbol) {
  font-family: 'Cambria Math', 'Times New Roman', serif;
  font-style: italic;
  margin: 0 2px;
  color: #87ceeb; /* 天蓝色，突出数学符号 */
}

.question-text :deep(.coordinate) {
  font-family: 'Courier New', monospace;
  background: rgba(255, 255, 255, 0.15);
  padding: 2px 6px;
  border-radius: 4px;
  margin: 0 3px;
  color: #90ee90; /* 浅绿色，突出坐标 */
  font-weight: 500;
}

.question-text :deep(.sub-question) {
  display: block;
  margin: 12px 0 12px 25px;
  padding: 12px 16px;
  background: rgba(255, 255, 255, 0.08);
  border-left: 4px solid rgba(255, 215, 0, 0.6);
  border-radius: 0 8px 8px 0;
  line-height: 1.6;
  transition: all 0.3s ease;
}

.question-text :deep(.sub-question:hover) {
  background: rgba(255, 255, 255, 0.12);
  border-left-color: rgba(255, 215, 0, 0.9);
}

.question-text :deep(.question-number) {
  color: #ffd700;
  font-weight: bold;
  margin-right: 8px;
  font-size: 1.1em;
}

.question-text :deep(.question-prefix) {
  font-size: 1.05em;
  margin-bottom: 15px;
  line-height: 1.6;
  color: rgba(255, 255, 255, 0.95);
}

.question-text :deep(.score-text) {
  color: #ff6b6b;
  font-weight: 600;
  margin: 0 3px;
  background: rgba(255, 107, 107, 0.1);
  padding: 2px 6px;
  border-radius: 4px;
}

.question-text :deep(.math-term) {
  color: #4ecdc4;
  font-weight: 500;
  margin: 0 2px;
}

/* 处理文本段落和换行 */
.question-text br {
  line-height: 1.4;
}

.question-text div {
  margin: 8px 0;
}

/* 内联图片显示 */
.inline-images {
  margin-left: 95px;
  display: flex;
  flex-wrap: wrap;
  gap: 15px;
}

.inline-image-container {
  position: relative;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
  background: rgba(255, 255, 255, 0.05);
  border: 2px solid rgba(255, 255, 255, 0.2);
  transition: all 0.3s ease;
  max-width: 300px;
}

.inline-image-container:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.3);
  border-color: rgba(255, 255, 255, 0.4);
}

.inline-question-image {
  max-width: 100%;
  max-height: 200px;
  width: auto;
  height: auto;
  display: block;
  cursor: pointer;
  transition: transform 0.3s ease;
}

.inline-question-image:hover {
  transform: scale(1.02);
}

/* 选项区域 */
.options-section {
  background: rgba(255, 255, 255, 0.05);
  border-radius: 12px;
  padding: 20px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.options-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 12px;
}

.option-card {
  background: rgba(255, 255, 255, 0.08);
  border: 2px solid rgba(255, 255, 255, 0.15);
  border-radius: 10px;
  padding: 15px;
  display: flex;
  align-items: center;
  gap: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
}

.option-card:hover {
  background: rgba(255, 255, 255, 0.12);
  border-color: rgba(255, 255, 255, 0.3);
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.2);
}

.option-card.selected {
  background: rgba(64, 158, 255, 0.2);
  border-color: #409eff;
  box-shadow: 0 0 20px rgba(64, 158, 255, 0.3);
}

.option-card.selected::before {
  content: '✓';
  position: absolute;
  top: 5px;
  right: 5px;
  background: #409eff;
  color: white;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: bold;
}

.option-label {
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
  color: white;
  font-weight: bold;
  font-size: 1.2em;
  width: 30px;
  height: 30px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.option-content {
  color: rgba(255, 255, 255, 0.9);
  font-size: 1em;
  line-height: 1.4;
  flex: 1;
}

/* 答案区域 */
.answer-section {
  background: rgba(255, 255, 255, 0.03);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  overflow: hidden;
}

.answer-reveal {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 15px 20px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 10px;
  transition: all 0.3s ease;
  user-select: none;
}

.answer-reveal:hover {
  background: linear-gradient(135deg, #5a6fd8 0%, #6a4190 100%);
}

.answer-icon {
  font-size: 1.2em;
  transition: transform 0.3s ease;
}

.answer-label {
  font-weight: 500;
  font-size: 1em;
}

.answer-content {
  background: rgba(255, 255, 255, 0.05);
  padding: 20px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.answer-item {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 15px;
  padding: 12px 15px;
  background: rgba(103, 194, 58, 0.1);
  border: 1px solid rgba(103, 194, 58, 0.3);
  border-radius: 8px;
}

.answer-item .answer-label {
  background: #67c23a;
  color: white;
  padding: 5px 12px;
  border-radius: 15px;
  font-weight: 500;
  font-size: 0.9em;
}

.answer-text {
  color: white;
  font-weight: 500;
  font-size: 1.1em;
}

.explanation-item {
  display: flex;
  gap: 10px;
  padding: 12px 15px;
  background: rgba(144, 147, 153, 0.1);
  border: 1px solid rgba(144, 147, 153, 0.3);
  border-radius: 8px;
}

.explanation-label {
  background: #909399;
  color: white;
  padding: 5px 12px;
  border-radius: 15px;
  font-weight: 500;
  font-size: 0.9em;
  flex-shrink: 0;
  align-self: flex-start;
}

.explanation-text {
  color: rgba(255, 255, 255, 0.9);
  line-height: 1.6;
  flex: 1;
}

/* 保留原有的图片网格样式（用于模态框等） */
.question-images {
  margin: 15px 0;
}

.question-images h4 {
  color: white;
  margin: 0 0 15px 0;
  font-size: 1em;
}

.images-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
  gap: 15px;
  margin-top: 10px;
}

.image-container {
  position: relative;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  transition: all 0.3s ease;
}

.image-container:hover {
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.25);
  border-color: rgba(255, 255, 255, 0.3);
  transform: translateY(-2px);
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

.image-error-placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 200px;
  background: rgba(255, 0, 0, 0.1);
  border: 2px dashed rgba(255, 255, 255, 0.3);
  border-radius: 8px;
  color: rgba(255, 255, 255, 0.7);
  font-size: 14px;
}

.error-content {
  text-align: center;
}

.error-icon {
  font-size: 2em;
  margin-bottom: 8px;
}

.error-text {
  font-weight: 500;
}

/* 响应式优化 */
@media (max-width: 768px) {
  .question-stem {
    flex-direction: column;
    gap: 10px;
  }

  .question-number {
    min-width: auto;
    align-self: flex-start;
  }

  .inline-images {
    margin-left: 0;
  }

  .options-grid {
    grid-template-columns: 1fr;
    gap: 10px;
  }

  .option-card {
    padding: 12px;
  }

  .answer-item,
  .explanation-item {
    flex-direction: column;
    gap: 8px;
    text-align: left;
  }

  .answer-item .answer-label,
  .explanation-label {
    align-self: flex-start;
  }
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

  .images-grid {
    grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
    gap: 10px;
  }

  .question-image {
    max-height: 250px;
  }

  .image-info {
    font-size: 10px;
    padding: 6px;
  }

  .image-error-placeholder {
    min-height: 150px;
    font-size: 12px;
  }

  .error-icon {
    font-size: 1.5em;
    margin-bottom: 6px;
  }
}
</style>