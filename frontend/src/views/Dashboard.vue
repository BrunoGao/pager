<template>
  <div class="gradient-bg">
    <div class="dashboard-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <h1>🧠 WordMaster Pro</h1>
          <el-menu 
            :default-active="$route.name" 
            mode="horizontal" 
            :router="true"
            background-color="transparent"
            text-color="white"
            active-text-color="#00f2fe"
          >
            <el-menu-item index="Dashboard">📊 仪表盘</el-menu-item>
            <el-menu-item index="Learning">🎯 学习</el-menu-item>
            <el-menu-item index="Statistics">📈 统计</el-menu-item>
            <el-menu-item index="WordManagement">📚 词库</el-menu-item>
          </el-menu>
          <el-button @click="logout" type="danger" plain>退出登录</el-button>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content">
        <div class="dashboard-grid">
          <!-- 学习状态卡片 -->
          <el-row :gutter="20" style="margin-bottom: 20px;">
            <el-col :span="6">
              <div class="stats-card">
                <h3>{{ stats.total_words }}</h3>
                <p>总词汇量</p>
              </div>
            </el-col>
            <el-col :span="6">
              <div class="stats-card">
                <h3>{{ stats.due_today }}</h3>
                <p>今日待复习</p>
              </div>
            </el-col>
            <el-col :span="6">
              <div class="stats-card">
                <h3>{{ stats.completed_today }}</h3>
                <p>今日已完成</p>
              </div>
            </el-col>
            <el-col :span="6">
              <div class="stats-card">
                <h3>{{ Math.round(stats.accuracy_rate) }}%</h3>
                <p>准确率</p>
              </div>
            </el-col>
          </el-row>

          <!-- 快速开始 -->
          <el-row :gutter="20">
            <el-col :span="12">
              <el-card class="glass-effect quick-start-card">
                <template #header>
                  <h2>🚀 快速开始</h2>
                </template>
                <div class="quick-actions">
                  <el-button 
                    type="primary" 
                    size="large" 
                    @click="startLearning"
                    :disabled="stats.due_today === 0"
                    class="btn-gradient"
                  >
                    开始学习 ({{ stats.due_today }} 个单词)
                  </el-button>
                  <el-button 
                    size="large" 
                    @click="quickReview"
                    class="btn-gradient"
                  >
                    快速复习 (3分钟)
                  </el-button>
                  <el-button 
                    size="large" 
                    @click="reviewLeechWords"
                    class="btn-gradient"
                  >
                    顽固词汇专练
                  </el-button>
                </div>
              </el-card>
            </el-col>
            
            <el-col :span="12">
              <el-card class="glass-effect">
                <template #header>
                  <h2>📊 学习进度</h2>
                </template>
                <div class="progress-info">
                  <div class="progress-item">
                    <span>今日完成度</span>
                    <el-progress 
                      :percentage="todayProgress" 
                      :color="progressColor"
                    />
                  </div>
                  <div class="progress-item">
                    <span>连续学习天数</span>
                    <div class="streak-days">{{ stats.streak_days }} 天</div>
                  </div>
                </div>
              </el-card>
            </el-col>
          </el-row>

          <!-- 词汇管理 -->
          <el-row :gutter="20" style="margin-top: 20px;">
            <el-col :span="24">
              <el-card class="glass-effect">
                <template #header>
                  <div class="card-header">
                    <h2>📚 词汇管理</h2>
                    <div>
                      <el-upload
                        :before-upload="handleImport"
                        :show-file-list="false"
                        accept=".csv,.json"
                        style="display: inline-block; margin-right: 10px;"
                      >
                        <el-button type="primary" icon="Upload">导入单词</el-button>
                      </el-upload>
                      <el-button @click="showAddWordDialog = true" icon="Plus">添加单词</el-button>
                    </div>
                  </div>
                </template>
                
                <el-alert
                  title="提示"
                  description="支持导入CSV和JSON格式的单词文件。CSV格式：word,meaning,example,phrases,level"
                  type="info"
                  show-icon
                  :closable="false"
                  style="margin-bottom: 20px;"
                />
                
                <div class="recent-words">
                  <h3>最近添加的单词</h3>
                  <el-table :data="recentWords" style="width: 100%">
                    <el-table-column prop="word" label="单词" width="150" />
                    <el-table-column prop="meaning" label="中文意思" width="200" />
                    <el-table-column prop="example" label="例句" />
                    <el-table-column prop="level" label="级别" width="100" />
                  </el-table>
                </div>
              </el-card>
            </el-col>
          </el-row>
        </div>
      </el-main>
    </div>

    <!-- 添加单词对话框 -->
    <el-dialog v-model="showAddWordDialog" title="添加新单词" width="500px">
      <el-form :model="newWord" label-width="80px">
        <el-form-item label="单词" required>
          <el-input v-model="newWord.word" placeholder="请输入英文单词" />
        </el-form-item>
        <el-form-item label="中文意思" required>
          <el-input v-model="newWord.meaning" placeholder="请输入中文意思" />
        </el-form-item>
        <el-form-item label="例句">
          <el-input 
            v-model="newWord.example" 
            type="textarea" 
            placeholder="请输入例句（可选）" 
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
        <el-button @click="showAddWordDialog = false">取消</el-button>
        <el-button type="primary" @click="addWord" :loading="addingWord">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useAuthStore } from '../stores/auth'
import { useWordStore } from '../stores/word'
import api from '../services/api'

const router = useRouter()
const authStore = useAuthStore()
const wordStore = useWordStore()

const stats = ref({
  total_words: 0,
  due_today: 0,
  completed_today: 0,
  accuracy_rate: 0,
  streak_days: 1
})

const recentWords = ref([])
const showAddWordDialog = ref(false)
const addingWord = ref(false)

const newWord = reactive({
  word: '',
  meaning: '',
  example: '',
  level: 'middle_school'
})

const todayProgress = computed(() => {
  if (stats.value.due_today === 0) return 100
  return Math.round((stats.value.completed_today / (stats.value.due_today + stats.value.completed_today)) * 100)
})

const progressColor = computed(() => {
  if (todayProgress.value >= 80) return '#67c23a'
  if (todayProgress.value >= 50) return '#e6a23c'
  return '#f56c6c'
})

const fetchStats = async () => {
  try {
    const response = await api.get('/stats')
    stats.value = response.data
  } catch (error) {
    ElMessage.error('获取统计信息失败')
  }
}

const fetchRecentWords = async () => {
  try {
    const response = await wordStore.fetchWords()
    recentWords.value = response.slice(-5).reverse()
  } catch (error) {
    ElMessage.error('获取单词列表失败')
  }
}

const startLearning = () => {
  router.push('/learning')
}

const quickReview = () => {
  router.push('/learning?mode=quick')
}

const reviewLeechWords = () => {
  router.push('/learning?mode=leech')
}

const handleImport = async (file) => {
  try {
    await wordStore.importWords(file)
    ElMessage.success('导入成功')
    fetchStats()
    fetchRecentWords()
  } catch (error) {
    ElMessage.error(error.message)
  }
  return false // 阻止自动上传
}

const addWord = async () => {
  if (!newWord.word || !newWord.meaning) {
    ElMessage.error('请填写单词和中文意思')
    return
  }
  
  addingWord.value = true
  try {
    await wordStore.createWord(newWord)
    ElMessage.success('添加成功')
    showAddWordDialog.value = false
    Object.assign(newWord, {
      word: '',
      meaning: '',
      example: '',
      level: 'middle_school'
    })
    fetchStats()
    fetchRecentWords()
  } catch (error) {
    ElMessage.error('添加失败')
  } finally {
    addingWord.value = false
  }
}

const logout = () => {
  authStore.logout()
  router.push('/login')
}

onMounted(() => {
  fetchStats()
  fetchRecentWords()
})
</script>

<style scoped>
.dashboard-container {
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

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

.quick-start-card {
  height: 100%;
}

.quick-actions {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.quick-actions .el-button {
  width: 100%;
}

.progress-info {
  height: 100%;
  display: flex;
  flex-direction: column;
  justify-content: space-around;
}

.progress-item {
  margin-bottom: 20px;
}

.progress-item span {
  display: block;
  margin-bottom: 10px;
  color: white;
  font-weight: 500;
}

.streak-days {
  font-size: 2em;
  font-weight: bold;
  color: #00f2fe;
  text-align: center;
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

.recent-words h3 {
  color: white;
  margin-bottom: 15px;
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

:deep(.el-table--border) {
  border: 1px solid rgba(255, 255, 255, 0.2);
}

:deep(.el-menu--horizontal) {
  border-bottom: none;
}

:deep(.el-menu-item) {
  border-bottom: none !important;
}

@media (max-width: 768px) {
  .header-content {
    flex-direction: column;
    gap: 10px;
  }
  
  .dashboard-grid {
    padding: 10px;
  }
  
  .quick-actions {
    gap: 10px;
  }
}
</style>