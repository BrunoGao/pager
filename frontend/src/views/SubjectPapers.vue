<template>
  <div class="gradient-bg">
    <div class="subject-papers-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <div class="nav-breadcrumb">
            <el-button @click="goBack" icon="ArrowLeft" text>返回</el-button>
            <span class="separator">/</span>
            <h1>{{ subjectInfo.name }} - 试卷管理</h1>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content">
        <!-- 操作工具栏 -->
        <div class="toolbar glass-effect">
          <div class="toolbar-left">
            <el-input
              v-model="searchQuery"
              placeholder="搜索试卷..."
              style="width: 300px;"
              clearable
              @input="handleSearch"
            >
              <template #prefix>
                <el-icon><Search /></el-icon>
              </template>
            </el-input>
            <el-select v-model="filterGrade" placeholder="年级" style="width: 120px;" @change="handleFilter">
              <el-option label="全部" value="" />
              <el-option label="七年级" value="grade7" />
              <el-option label="八年级" value="grade8" />
              <el-option label="九年级" value="grade9" />
              <el-option label="高一" value="grade10" />
              <el-option label="高二" value="grade11" />
              <el-option label="高三" value="grade12" />
            </el-select>
            <el-select v-model="filterExamType" placeholder="考试类型" style="width: 120px;" @change="handleFilter">
              <el-option label="全部" value="" />
              <el-option label="期中考试" value="midterm" />
              <el-option label="期末考试" value="final" />
              <el-option label="月考" value="monthly" />
              <el-option label="单元测试" value="unit" />
              <el-option label="练习题" value="practice" />
            </el-select>
          </div>
          <div class="toolbar-right">
            <el-button @click="showUploadDialog = true" type="primary" icon="Upload">
              上传试卷
            </el-button>
          </div>
        </div>

        <!-- 试卷列表 -->
        <div class="papers-grid" v-loading="loading">
          <div 
            class="paper-card glass-effect" 
            v-for="paper in filteredPapers" 
            :key="paper.id"
            @click="viewPaper(paper)"
          >
            <div class="paper-header">
              <div class="paper-title">{{ paper.title }}</div>
              <div class="paper-score" v-if="paper.achieved_score">
                {{ paper.achieved_score }}/{{ paper.total_score }}
              </div>
            </div>
            
            <div class="paper-info">
              <div class="info-row">
                <span class="label">年级:</span>
                <span class="value">{{ getGradeLabel(paper.grade) }}</span>
              </div>
              <div class="info-row">
                <span class="label">类型:</span>
                <span class="value">{{ getExamTypeLabel(paper.exam_type) }}</span>
              </div>
              <div class="info-row">
                <span class="label">考试日期:</span>
                <span class="value">{{ formatDate(paper.exam_date) }}</span>
              </div>
            </div>

            <div class="paper-tags" v-if="paper.tags && paper.tags.length">
              <el-tag v-for="tag in paper.tags" :key="tag" size="small">{{ tag }}</el-tag>
            </div>

            <div class="paper-actions">
              <el-button @click.stop="viewPaper(paper)" size="small" icon="View">
                查看详情
              </el-button>
              <el-button @click.stop="extractMistakes(paper)" size="small" type="primary" icon="DocumentAdd">
                提取错题
              </el-button>
            </div>
          </div>

          <!-- 空状态 -->
          <div v-if="!loading && filteredPapers.length === 0" class="empty-state">
            <div class="empty-icon">📄</div>
            <p>暂无试卷，点击上传按钮添加试卷</p>
          </div>
        </div>
      </el-main>
    </div>

    <!-- 上传试卷对话框 -->
    <el-dialog v-model="showUploadDialog" title="上传试卷" width="600px">
      <el-form :model="uploadForm" label-width="100px">
        <el-form-item label="试卷标题" required>
          <el-input v-model="uploadForm.title" placeholder="请输入试卷标题" />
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
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import { UploadFilled, Search, ArrowLeft, View, DocumentAdd } from '@element-plus/icons-vue'
import { useAuthStore } from '../stores/auth'
import api from '../services/api'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const subject = ref(route.params.subject)
const papers = ref([])
const loading = ref(false)
const searchQuery = ref('')
const filterGrade = ref('')
const filterExamType = ref('')

const showUploadDialog = ref(false)
const uploading = ref(false)
const selectedFile = ref(null)

const uploadForm = reactive({
  title: '',
  grade: '',
  exam_type: '',
  exam_date: null,
  total_score: 100,
  achieved_score: null
})

const subjectInfo = computed(() => {
  const subjects = {
    math: { name: '数学', icon: '📐' },
    chemistry: { name: '化学', icon: '🧪' },
    physics: { name: '物理', icon: '⚡' },
    english: { name: '英语', icon: '📚' }
  }
  return subjects[subject.value] || { name: '未知学科', icon: '📖' }
})

const filteredPapers = computed(() => {
  return papers.value.filter(paper => {
    const matchesSearch = !searchQuery.value || 
      paper.title.toLowerCase().includes(searchQuery.value.toLowerCase())
    const matchesGrade = !filterGrade.value || paper.grade === filterGrade.value
    const matchesExamType = !filterExamType.value || paper.exam_type === filterExamType.value
    
    return matchesSearch && matchesGrade && matchesExamType
  })
})

const fetchPapers = async () => {
  loading.value = true
  try {
    const response = await api.get('/papers', {
      params: { subject: subject.value }
    })
    papers.value = response.data
  } catch (error) {
    ElMessage.error('获取试卷列表失败')
  } finally {
    loading.value = false
  }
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

const formatDate = (dateStr) => {
  return new Date(dateStr).toLocaleDateString('zh-CN')
}

const handleSearch = () => {
  // 搜索逻辑已在computed中处理
}

const handleFilter = () => {
  // 过滤逻辑已在computed中处理
}

const goBack = () => {
  router.push('/')
}

const viewPaper = (paper) => {
  router.push(`/papers/${paper.id}`)
}

const extractMistakes = (paper) => {
  router.push(`/papers/${paper.id}/mistakes`)
}

const handleFileChange = (file) => {
  selectedFile.value = file.raw
}

const submitUpload = async () => {
  if (!selectedFile.value) {
    ElMessage.error('请选择要上传的文件')
    return
  }
  
  if (!uploadForm.title || !uploadForm.grade || !uploadForm.exam_type || !uploadForm.exam_date) {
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
      subject: subject.value,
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
      grade: '',
      exam_type: '',
      exam_date: null,
      total_score: 100,
      achieved_score: null
    })
    selectedFile.value = null
    
    // 刷新试卷列表
    fetchPapers()
  } catch (error) {
    ElMessage.error('上传失败：' + (error.response?.data?.detail || error.message))
  } finally {
    uploading.value = false
  }
}

onMounted(() => {
  fetchPapers()
})
</script>

<style scoped>
.subject-papers-container {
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

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
  margin-bottom: 20px;
  border-radius: 15px;
}

.toolbar-left {
  display: flex;
  gap: 15px;
  align-items: center;
}

.papers-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
  gap: 20px;
}

.paper-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 15px;
  padding: 20px;
  cursor: pointer;
  transition: all 0.3s ease;
  color: white;
}

.paper-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 15px 35px rgba(0,0,0,0.2);
  border-color: rgba(255, 255, 255, 0.4);
}

.paper-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 15px;
}

.paper-title {
  font-size: 1.2em;
  font-weight: bold;
  flex: 1;
}

.paper-score {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 5px 10px;
  border-radius: 8px;
  font-size: 0.9em;
  font-weight: bold;
}

.paper-info {
  margin-bottom: 15px;
}

.info-row {
  display: flex;
  justify-content: space-between;
  margin-bottom: 8px;
}

.label {
  opacity: 0.8;
  font-size: 0.9em;
}

.value {
  font-weight: 500;
}

.paper-tags {
  margin-bottom: 15px;
  display: flex;
  gap: 5px;
  flex-wrap: wrap;
}

.paper-actions {
  display: flex;
  gap: 10px;
  justify-content: flex-end;
}

.empty-state {
  grid-column: 1 / -1;
  text-align: center;
  padding: 60px 20px;
  color: rgba(255, 255, 255, 0.8);
}

.empty-icon {
  font-size: 4em;
  margin-bottom: 20px;
}

@media (max-width: 768px) {
  .papers-grid {
    grid-template-columns: 1fr;
  }
  
  .toolbar {
    flex-direction: column;
    gap: 15px;
  }
  
  .toolbar-left {
    flex-direction: column;
    width: 100%;
  }
  
  .toolbar-left > * {
    width: 100%;
  }
}
</style>