<template>
  <div class="gradient-bg">
    <div class="word-management-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <el-button @click="$router.back()" icon="ArrowLeft" circle />
          <h1>📚 词库管理</h1>
          <div class="header-actions">
            <el-button @click="showImportDialog = true" type="primary" icon="Upload">
              导入单词
            </el-button>
            <el-button @click="exportWords" icon="Download">
              导出单词
            </el-button>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content">
        <!-- 操作栏 -->
        <div class="action-bar">
          <div class="search-area">
            <el-input
              v-model="searchQuery"
              placeholder="搜索单词或中文意思..."
              prefix-icon="Search"
              size="large"
              style="width: 400px;"
              @input="handleSearch"
            />
            <el-select
              v-model="selectedLevel"
              placeholder="选择级别"
              size="large"
              style="width: 150px; margin-left: 15px;"
              @change="handleLevelFilter"
            >
              <el-option label="全部" value="" />
              <el-option label="小学" value="elementary" />
              <el-option label="初中" value="middle_school" />
              <el-option label="高中" value="high_school" />
            </el-select>
          </div>
          
          <el-button @click="showAddDialog = true" type="primary" icon="Plus" size="large">
            添加单词
          </el-button>
        </div>

        <!-- 统计信息 -->
        <el-row :gutter="20" style="margin-bottom: 30px;">
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ totalWords }}</h3>
              <p>总单词数</p>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ filteredWords.length }}</h3>
              <p>当前显示</p>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ leechCount }}</h3>
              <p>顽固词汇</p>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ recentCount }}</h3>
              <p>最近添加</p>
            </div>
          </el-col>
        </el-row>

        <!-- 单词列表 -->
        <el-card class="glass-effect word-list-card">
          <template #header>
            <div class="card-header">
              <h2>单词列表</h2>
              <div class="list-actions">
                <el-button @click="selectAll" :disabled="filteredWords.length === 0">
                  {{ isAllSelected ? '取消全选' : '全选' }}
                </el-button>
                <el-button 
                  @click="batchDelete" 
                  type="danger" 
                  :disabled="selectedWords.length === 0"
                >
                  批量删除 ({{ selectedWords.length }})
                </el-button>
              </div>
            </div>
          </template>

          <el-table 
            :data="paginatedWords" 
            style="width: 100%"
            @selection-change="handleSelectionChange"
            v-loading="loading"
          >
            <el-table-column type="selection" width="55" />
            <el-table-column prop="word" label="单词" width="200" sortable>
              <template #default="scope">
                <div class="word-cell">
                  <strong>{{ scope.row.word }}</strong>
                  <el-button 
                    @click="speakWord(scope.row.word)" 
                    icon="VideoPlay" 
                    size="small" 
                    circle 
                    style="margin-left: 10px;"
                  />
                </div>
              </template>
            </el-table-column>
            <el-table-column prop="meaning" label="中文意思" width="250" />
            <el-table-column prop="example" label="例句" min-width="300">
              <template #default="scope">
                <div class="example-cell">
                  {{ scope.row.example || '暂无例句' }}
                </div>
              </template>
            </el-table-column>
            <el-table-column prop="level" label="级别" width="100">
              <template #default="scope">
                <el-tag :type="getLevelType(scope.row.level)">
                  {{ getLevelText(scope.row.level) }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="phrases" label="短语" width="200">
              <template #default="scope">
                <div class="phrases-cell">
                  <el-tag 
                    v-for="phrase in (scope.row.phrases || []).slice(0, 2)" 
                    :key="phrase"
                    size="small"
                    style="margin: 2px;"
                  >
                    {{ phrase }}
                  </el-tag>
                  <span v-if="(scope.row.phrases || []).length > 2" class="more-phrases">
                    +{{ (scope.row.phrases || []).length - 2 }}
                  </span>
                </div>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="150">
              <template #default="scope">
                <el-button @click="editWord(scope.row)" icon="Edit" size="small" />
                <el-button @click="deleteWord(scope.row)" type="danger" icon="Delete" size="small" />
              </template>
            </el-table-column>
          </el-table>

          <!-- 分页 -->
          <div class="pagination-container">
            <el-pagination
              v-model:current-page="currentPage"
              v-model:page-size="pageSize"
              :page-sizes="[10, 20, 50, 100]"
              :total="filteredWords.length"
              layout="total, sizes, prev, pager, next, jumper"
              @size-change="handleSizeChange"
              @current-change="handleCurrentChange"
            />
          </div>
        </el-card>
      </el-main>
    </div>

    <!-- 添加单词对话框 -->
    <el-dialog v-model="showAddDialog" title="添加新单词" width="600px">
      <el-form :model="newWord" :rules="wordRules" ref="addFormRef" label-width="100px">
        <el-form-item label="英文单词" prop="word">
          <el-input v-model="newWord.word" placeholder="请输入英文单词" />
        </el-form-item>
        <el-form-item label="中文意思" prop="meaning">
          <el-input v-model="newWord.meaning" placeholder="请输入中文意思" />
        </el-form-item>
        <el-form-item label="例句">
          <el-input 
            v-model="newWord.example" 
            type="textarea" 
            :rows="3"
            placeholder="请输入例句（可选）" 
          />
        </el-form-item>
        <el-form-item label="常用短语">
          <el-input 
            v-model="phrasesInput" 
            type="textarea" 
            :rows="2"
            placeholder="请输入常用短语，用分号分隔（可选）" 
          />
        </el-form-item>
        <el-form-item label="级别">
          <el-select v-model="newWord.level" placeholder="请选择级别">
            <el-option label="小学" value="elementary" />
            <el-option label="初中" value="middle_school" />
            <el-option label="高中" value="high_school" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showAddDialog = false">取消</el-button>
        <el-button type="primary" @click="addWord" :loading="submitting">确定</el-button>
      </template>
    </el-dialog>

    <!-- 编辑单词对话框 -->
    <el-dialog v-model="showEditDialog" title="编辑单词" width="600px">
      <el-form :model="editingWord" :rules="wordRules" ref="editFormRef" label-width="100px">
        <el-form-item label="英文单词" prop="word">
          <el-input v-model="editingWord.word" placeholder="请输入英文单词" />
        </el-form-item>
        <el-form-item label="中文意思" prop="meaning">
          <el-input v-model="editingWord.meaning" placeholder="请输入中文意思" />
        </el-form-item>
        <el-form-item label="例句">
          <el-input 
            v-model="editingWord.example" 
            type="textarea" 
            :rows="3"
            placeholder="请输入例句（可选）" 
          />
        </el-form-item>
        <el-form-item label="常用短语">
          <el-input 
            v-model="editPhrasesInput" 
            type="textarea" 
            :rows="2"
            placeholder="请输入常用短语，用分号分隔（可选）" 
          />
        </el-form-item>
        <el-form-item label="级别">
          <el-select v-model="editingWord.level" placeholder="请选择级别">
            <el-option label="小学" value="elementary" />
            <el-option label="初中" value="middle_school" />
            <el-option label="高中" value="high_school" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showEditDialog = false">取消</el-button>
        <el-button type="primary" @click="updateWord" :loading="submitting">保存</el-button>
      </template>
    </el-dialog>

    <!-- 导入对话框 -->
    <el-dialog v-model="showImportDialog" title="导入单词" width="500px">
      <div class="import-content">
        <el-alert
          title="导入说明"
          type="info"
          :closable="false"
          style="margin-bottom: 20px;"
        >
          <template #default>
            <p>支持 CSV 和 JSON 格式文件</p>
            <p><strong>CSV 格式：</strong>word,meaning,example,phrases,level</p>
            <p><strong>短语分隔：</strong>多个短语用分号(;)分隔</p>
          </template>
        </el-alert>
        
        <el-upload
          ref="uploadRef"
          :auto-upload="false"
          :on-change="handleFileChange"
          :before-remove="handleFileRemove"
          accept=".csv,.json"
          drag
        >
          <el-icon class="el-icon--upload"><upload-filled /></el-icon>
          <div class="el-upload__text">
            将文件拖到此处，或<em>点击上传</em>
          </div>
          <template #tip>
            <div class="el-upload__tip">
              只能上传 CSV/JSON 文件，且不超过 10MB
            </div>
          </template>
        </el-upload>
      </div>
      <template #footer>
        <el-button @click="showImportDialog = false">取消</el-button>
        <el-button type="primary" @click="importWords" :loading="importing" :disabled="!selectedFile">
          导入
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { UploadFilled } from '@element-plus/icons-vue'
import { useWordStore } from '../stores/word'
import api from '../services/api'

const router = useRouter()
const wordStore = useWordStore()

// 响应式数据
const words = ref([])
const loading = ref(false)
const searchQuery = ref('')
const selectedLevel = ref('')
const currentPage = ref(1)
const pageSize = ref(20)
const selectedWords = ref([])
const showAddDialog = ref(false)
const showEditDialog = ref(false)
const showImportDialog = ref(false)
const submitting = ref(false)
const importing = ref(false)
const selectedFile = ref(null)

const newWord = reactive({
  word: '',
  meaning: '',
  example: '',
  level: 'middle_school'
})

const editingWord = reactive({
  id: null,
  word: '',
  meaning: '',
  example: '',
  level: 'middle_school'
})

const phrasesInput = ref('')
const editPhrasesInput = ref('')

// 表单验证规则
const wordRules = {
  word: [
    { required: true, message: '请输入英文单词', trigger: 'blur' },
    { min: 1, max: 50, message: '单词长度应在1-50字符', trigger: 'blur' }
  ],
  meaning: [
    { required: true, message: '请输入中文意思', trigger: 'blur' },
    { min: 1, max: 100, message: '意思长度应在1-100字符', trigger: 'blur' }
  ]
}

// 计算属性
const filteredWords = computed(() => {
  let result = words.value

  // 级别过滤
  if (selectedLevel.value) {
    result = result.filter(word => word.level === selectedLevel.value)
  }

  // 搜索过滤
  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase()
    result = result.filter(word => 
      word.word.toLowerCase().includes(query) || 
      word.meaning.toLowerCase().includes(query)
    )
  }

  return result
})

const paginatedWords = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value
  const end = start + pageSize.value
  return filteredWords.value.slice(start, end)
})

const totalWords = computed(() => words.value.length)
const leechCount = computed(() => words.value.filter(w => w.leech).length)
const recentCount = computed(() => {
  const oneWeekAgo = Date.now() - 7 * 24 * 3600 * 1000
  return words.value.filter(w => new Date(w.created_at || 0).getTime() > oneWeekAgo).length
})

const isAllSelected = computed(() => {
  return paginatedWords.value.length > 0 && selectedWords.value.length === paginatedWords.value.length
})

// 方法
const fetchWords = async () => {
  loading.value = true
  try {
    const response = await wordStore.fetchWords()
    words.value = response
  } catch (error) {
    ElMessage.error('获取单词列表失败')
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  currentPage.value = 1
}

const handleLevelFilter = () => {
  currentPage.value = 1
}

const handleSizeChange = (val) => {
  pageSize.value = val
  currentPage.value = 1
}

const handleCurrentChange = (val) => {
  currentPage.value = val
}

const handleSelectionChange = (selection) => {
  selectedWords.value = selection
}

const selectAll = () => {
  // 这里需要通过表格引用来实现全选/取消全选
  // 简化实现
  if (isAllSelected.value) {
    selectedWords.value = []
  } else {
    selectedWords.value = [...paginatedWords.value]
  }
}

const getLevelType = (level) => {
  const types = {
    elementary: 'success',
    middle_school: 'warning',
    high_school: 'danger'
  }
  return types[level] || 'info'
}

const getLevelText = (level) => {
  const texts = {
    elementary: '小学',
    middle_school: '初中',
    high_school: '高中'
  }
  return texts[level] || '未知'
}

const speakWord = (word) => {
  const utterance = new SpeechSynthesisUtterance(word)
  utterance.lang = 'en-US'
  speechSynthesis.speak(utterance)
}

const addWord = async () => {
  const addFormRef = ref()
  if (!addFormRef.value) return

  await addFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        const wordData = {
          ...newWord,
          phrases: phrasesInput.value ? phrasesInput.value.split(';').map(p => p.trim()).filter(p => p) : []
        }
        
        await wordStore.createWord(wordData)
        ElMessage.success('添加成功')
        showAddDialog.value = false
        
        // 重置表单
        Object.assign(newWord, {
          word: '',
          meaning: '',
          example: '',
          level: 'middle_school'
        })
        phrasesInput.value = ''
        
        // 刷新列表
        await fetchWords()
      } catch (error) {
        ElMessage.error('添加失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const editWord = (word) => {
  Object.assign(editingWord, {
    id: word.id,
    word: word.word,
    meaning: word.meaning,
    example: word.example || '',
    level: word.level
  })
  editPhrasesInput.value = (word.phrases || []).join('; ')
  showEditDialog.value = true
}

const updateWord = async () => {
  const editFormRef = ref()
  if (!editFormRef.value) return

  await editFormRef.value.validate(async (valid) => {
    if (valid) {
      submitting.value = true
      try {
        const wordData = {
          ...editingWord,
          phrases: editPhrasesInput.value ? editPhrasesInput.value.split(';').map(p => p.trim()).filter(p => p) : []
        }
        
        // 这里需要实现更新API
        await api.put(`/words/${editingWord.id}`, wordData)
        ElMessage.success('更新成功')
        showEditDialog.value = false
        
        // 刷新列表
        await fetchWords()
      } catch (error) {
        ElMessage.error('更新失败')
      } finally {
        submitting.value = false
      }
    }
  })
}

const deleteWord = async (word) => {
  try {
    await ElMessageBox.confirm(`确定要删除单词 "${word.word}" 吗？`, '确认删除', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    
    // 这里需要实现删除API
    await api.delete(`/words/${word.id}`)
    ElMessage.success('删除成功')
    
    // 刷新列表
    await fetchWords()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

const batchDelete = async () => {
  try {
    await ElMessageBox.confirm(`确定要删除选中的 ${selectedWords.value.length} 个单词吗？`, '批量删除', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    
    // 这里需要实现批量删除API
    const promises = selectedWords.value.map(word => api.delete(`/words/${word.id}`))
    await Promise.all(promises)
    
    ElMessage.success(`成功删除 ${selectedWords.value.length} 个单词`)
    selectedWords.value = []
    
    // 刷新列表
    await fetchWords()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('批量删除失败')
    }
  }
}

const handleFileChange = (file) => {
  selectedFile.value = file.raw
}

const handleFileRemove = () => {
  selectedFile.value = null
}

const importWords = async () => {
  if (!selectedFile.value) {
    ElMessage.error('请选择要导入的文件')
    return
  }
  
  importing.value = true
  try {
    await wordStore.importWords(selectedFile.value)
    ElMessage.success('导入成功')
    showImportDialog.value = false
    selectedFile.value = null
    
    // 刷新列表
    await fetchWords()
  } catch (error) {
    ElMessage.error(error.message || '导入失败')
  } finally {
    importing.value = false
  }
}

const exportWords = () => {
  const csvContent = [
    'word,meaning,example,phrases,level',
    ...words.value.map(w => `"${w.word}","${w.meaning}","${w.example || ''}","${(w.phrases || []).join(';')}","${w.level}"`)
  ].join('\n')
  
  const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' })
  const link = document.createElement('a')
  link.href = URL.createObjectURL(blob)
  link.download = `wordmaster_export_${new Date().toISOString().slice(0, 10)}.csv`
  link.click()
  
  ElMessage.success('导出成功')
}

// 生命周期
onMounted(() => {
  fetchWords()
})

// 监听搜索和过滤变化
watch([searchQuery, selectedLevel], () => {
  currentPage.value = 1
})
</script>

<style scoped>
.word-management-container {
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
  font-size: 1.5em;
  text-shadow: 0 2px 10px rgba(0,0,0,0.3);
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

.action-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  background: rgba(255, 255, 255, 0.1);
  padding: 20px;
  border-radius: 15px;
  backdrop-filter: blur(10px);
}

.search-area {
  display: flex;
  align-items: center;
}

.stats-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 20px;
  border-radius: 15px;
  text-align: center;
  box-shadow: 0 10px 25px rgba(0,0,0,0.1);
}

.stats-card h3 {
  font-size: 2em;
  margin: 0 0 10px 0;
  font-weight: bold;
}

.stats-card p {
  margin: 0;
  opacity: 0.9;
}

.word-list-card {
  min-height: 500px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header h2 {
  margin: 0;
  color: white;
}

.list-actions {
  display: flex;
  gap: 10px;
}

.word-cell {
  display: flex;
  align-items: center;
}

.example-cell {
  max-width: 300px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.phrases-cell {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px;
}

.more-phrases {
  color: #909399;
  font-size: 0.8em;
}

.pagination-container {
  display: flex;
  justify-content: center;
  margin-top: 20px;
}

.import-content {
  padding: 20px 0;
}

:deep(.el-card__header) {
  background: rgba(255, 255, 255, 0.1);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
}

:deep(.el-card__body) {
  background: rgba(255, 255, 255, 0.05);
}

:deep(.el-table) {
  background: transparent;
}

:deep(.el-table th) {
  background: rgba(255, 255, 255, 0.1);
  color: white;
  border: none;
}

:deep(.el-table td) {
  background: transparent;
  color: white;
  border: none;
}

:deep(.el-table tr) {
  background: transparent;
}

:deep(.el-input__wrapper) {
  background-color: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.3);
}

:deep(.el-input__inner) {
  color: white;
}

:deep(.el-input__inner::placeholder) {
  color: rgba(255, 255, 255, 0.7);
}

:deep(.el-select .el-input.is-focus .el-input__wrapper) {
  border-color: #409eff;
}

@media (max-width: 768px) {
  .header-content {
    flex-direction: column;
    gap: 10px;
  }
  
  .header-actions {
    width: 100%;
    justify-content: center;
  }
  
  .action-bar {
    flex-direction: column;
    gap: 15px;
  }
  
  .search-area {
    width: 100%;
    justify-content: center;
  }
  
  .search-area .el-input {
    width: 100% !important;
  }
  
  .search-area .el-select {
    margin-left: 0 !important;
    margin-top: 10px;
  }
}
</style>