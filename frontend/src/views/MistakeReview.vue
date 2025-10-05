<template>
  <div class="gradient-bg">
    <div class="review-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <div class="nav-breadcrumb">
            <el-button @click="goBack" icon="ArrowLeft" text>返回</el-button>
            <span class="separator">/</span>
            <h1>错题复习</h1>
          </div>
          <div class="progress-info">
            <span>进度: {{ currentIndex + 1 }} / {{ mistakes.length }}</span>
          </div>
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content" v-loading="loading">
        <div v-if="currentMistake" class="review-content">
          <!-- 错题信息卡片 -->
          <el-card class="glass-effect mistake-card">
            <template #header>
              <div class="mistake-header">
                <h2>{{ getSubjectName(currentMistake.subject) }} - 第{{ currentMistake.page }}页</h2>
                <div class="mistake-meta">
                  <el-tag type="info">{{ getReasonLabel(currentMistake.reason_tag) }}</el-tag>
                  <span class="difficulty">难度: {{ '★'.repeat(currentMistake.difficulty) }}</span>
                </div>
              </div>
            </template>

            <!-- 知识点 -->
            <div class="knowledge-section">
              <h3>涉及知识点:</h3>
              <div class="knowledge-points">
                <el-tag 
                  v-for="point in currentMistake.knowledge_points" 
                  :key="point" 
                  size="small"
                  type="primary"
                >
                  {{ point }}
                </el-tag>
              </div>
            </div>

            <!-- 题目答案 -->
            <div v-if="currentMistake.answer" class="answer-section">
              <h3>正确答案:</h3>
              <div class="answer-content">{{ currentMistake.answer }}</div>
            </div>

            <!-- 题目解析 -->
            <div v-if="currentMistake.analysis" class="analysis-section">
              <h3>解题分析:</h3>
              <div class="analysis-content">{{ currentMistake.analysis }}</div>
            </div>

            <!-- 备注 -->
            <div v-if="currentMistake.notes" class="notes-section">
              <h3>备注:</h3>
              <div class="notes-content">{{ currentMistake.notes }}</div>
            </div>
          </el-card>

          <!-- 复习评分 -->
          <el-card class="glass-effect rating-card">
            <template #header>
              <h2>复习评分</h2>
            </template>
            
            <div class="rating-content">
              <p class="rating-instruction">请根据您的掌握程度进行评分：</p>
              
              <div class="rating-options">
                <div 
                  class="rating-option" 
                  v-for="option in ratingOptions" 
                  :key="option.value"
                  :class="{ active: reviewForm.rating === option.value }"
                  @click="reviewForm.rating = option.value"
                >
                  <div class="option-score">{{ option.value }}</div>
                  <div class="option-label">{{ option.label }}</div>
                  <div class="option-description">{{ option.description }}</div>
                </div>
              </div>

              <el-form :model="reviewForm" style="margin-top: 20px;">
                <el-form-item label="学习心得">
                  <el-input 
                    v-model="reviewForm.comment"
                    type="textarea"
                    :rows="3"
                    placeholder="记录学习心得或总结..."
                  />
                </el-form-item>
              </el-form>

              <div class="review-actions">
                <el-button @click="skipReview" size="large" plain>
                  跳过
                </el-button>
                <el-button 
                  @click="submitReview" 
                  type="primary" 
                  size="large"
                  :disabled="!reviewForm.rating"
                  :loading="submitting"
                >
                  确认并继续
                </el-button>
              </div>
            </div>
          </el-card>
        </div>

        <!-- 复习完成 -->
        <div v-else-if="!loading && mistakes.length > 0" class="completion-screen">
          <div class="completion-content glass-effect">
            <div class="completion-icon">🎉</div>
            <h1>复习完成！</h1>
            <p>恭喜您完成了今天的错题复习</p>
            
            <div class="completion-stats">
              <div class="stat-item">
                <div class="stat-number">{{ mistakes.length }}</div>
                <div class="stat-label">已复习题目</div>
              </div>
              <div class="stat-item">
                <div class="stat-number">{{ completedReviews }}</div>
                <div class="stat-label">评分题目</div>
              </div>
              <div class="stat-item">
                <div class="stat-number">{{ Math.round(averageRating * 100) / 100 }}</div>
                <div class="stat-label">平均评分</div>
              </div>
            </div>

            <div class="completion-actions">
              <el-button @click="goToDashboard" type="primary" size="large">
                返回主页
              </el-button>
              <el-button @click="goToMistakes" size="large">
                查看错题本
              </el-button>
            </div>
          </div>
        </div>

        <!-- 空状态 -->
        <div v-else-if="!loading && mistakes.length === 0" class="empty-state">
          <div class="empty-icon">📝</div>
          <h2>暂无待复习错题</h2>
          <p>恭喜您，目前没有需要复习的错题！</p>
          <el-button @click="goToDashboard" type="primary" size="large">
            返回主页
          </el-button>
        </div>
      </el-main>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import { ArrowLeft } from '@element-plus/icons-vue'
import api from '../services/api'

const router = useRouter()
const route = useRoute()

const mistakes = ref([])
const currentIndex = ref(0)
const loading = ref(false)
const submitting = ref(false)
const reviewedItems = ref([])

const reviewForm = reactive({
  rating: null,
  comment: ''
})

const ratingOptions = [
  {
    value: 1,
    label: '完全不会',
    description: '需要重新学习基础概念'
  },
  {
    value: 2,
    label: '基本不会',
    description: '有一定印象但掌握不牢'
  },
  {
    value: 3,
    label: '一般掌握',
    description: '基本理解但仍有疑惑'
  },
  {
    value: 4,
    label: '较好掌握',
    description: '理解较好，少量错误'
  },
  {
    value: 5,
    label: '完全掌握',
    description: '完全理解，能够灵活运用'
  }
]

const currentMistake = computed(() => {
  return mistakes.value[currentIndex.value] || null
})

const completedReviews = computed(() => {
  return reviewedItems.value.filter(item => item.rating).length
})

const averageRating = computed(() => {
  const ratedItems = reviewedItems.value.filter(item => item.rating)
  if (ratedItems.length === 0) return 0
  return ratedItems.reduce((sum, item) => sum + item.rating, 0) / ratedItems.length
})

const fetchMistakes = async () => {
  loading.value = true
  try {
    const params = {}
    
    // 从路由参数获取过滤条件
    if (route.query.paper_id) {
      params.paper_id = route.query.paper_id
    }
    if (route.query.subject) {
      params.subject = route.query.subject
    }
    if (route.query.due) {
      params.due = route.query.due
    } else {
      params.due = 'today' // 默认获取今日待复习
    }
    
    const response = await api.get('/mistakes', { params })
    mistakes.value = response.data
  } catch (error) {
    ElMessage.error('获取错题失败')
  } finally {
    loading.value = false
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

const submitReview = async () => {
  if (!reviewForm.rating) {
    ElMessage.warning('请选择评分')
    return
  }
  
  submitting.value = true
  try {
    await api.post(`/mistakes/${currentMistake.value.id}/review`, {
      mistake_id: currentMistake.value.id,
      rating: reviewForm.rating,
      comment: reviewForm.comment,
      time_spent: Math.floor(Math.random() * 300) + 60 // 模拟学习时间
    })
    
    // 记录复习结果
    reviewedItems.value.push({
      mistake_id: currentMistake.value.id,
      rating: reviewForm.rating,
      comment: reviewForm.comment
    })
    
    nextMistake()
  } catch (error) {
    ElMessage.error('提交复习失败')
  } finally {
    submitting.value = false
  }
}

const skipReview = () => {
  // 记录跳过
  reviewedItems.value.push({
    mistake_id: currentMistake.value.id,
    rating: null,
    comment: '跳过'
  })
  
  nextMistake()
}

const nextMistake = () => {
  // 重置表单
  reviewForm.rating = null
  reviewForm.comment = ''
  
  // 移动到下一题
  currentIndex.value++
  
  if (currentIndex.value >= mistakes.value.length) {
    // 复习完成
    ElMessage.success('恭喜您完成了所有错题复习！')
  }
}

const goBack = () => {
  router.go(-1)
}

const goToDashboard = () => {
  router.push('/')
}

const goToMistakes = () => {
  router.push('/mistakes')
}

onMounted(() => {
  fetchMistakes()
})
</script>

<style scoped>
.review-container {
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
  max-width: 1000px;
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

.progress-info {
  color: white;
  font-weight: 500;
}

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 1000px;
  margin: 0 auto;
  width: 100%;
}

.review-content {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.mistake-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.mistake-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 10px;
}

.mistake-meta {
  display: flex;
  align-items: center;
  gap: 15px;
}

.difficulty {
  color: #ffd700;
  font-weight: 500;
}

.knowledge-section,
.answer-section,
.analysis-section,
.notes-section {
  margin-bottom: 20px;
}

.knowledge-section h3,
.answer-section h3,
.analysis-section h3,
.notes-section h3 {
  color: white;
  margin-bottom: 10px;
  font-size: 1.1em;
}

.knowledge-points {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.answer-content,
.analysis-content,
.notes-content {
  background: rgba(255, 255, 255, 0.05);
  padding: 15px;
  border-radius: 8px;
  color: rgba(255, 255, 255, 0.9);
  line-height: 1.6;
  white-space: pre-wrap;
}

.rating-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.rating-instruction {
  color: rgba(255, 255, 255, 0.9);
  margin-bottom: 20px;
  font-size: 1.1em;
}

.rating-options {
  display: flex;
  gap: 15px;
  margin-bottom: 20px;
  flex-wrap: wrap;
}

.rating-option {
  flex: 1;
  min-width: 150px;
  background: rgba(255, 255, 255, 0.05);
  border: 2px solid rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  padding: 15px;
  text-align: center;
  cursor: pointer;
  transition: all 0.3s ease;
}

.rating-option:hover {
  border-color: rgba(255, 255, 255, 0.3);
  background: rgba(255, 255, 255, 0.1);
}

.rating-option.active {
  border-color: #409eff;
  background: rgba(64, 158, 255, 0.1);
}

.option-score {
  font-size: 2em;
  font-weight: bold;
  color: #409eff;
  margin-bottom: 5px;
}

.option-label {
  font-weight: 500;
  color: white;
  margin-bottom: 5px;
}

.option-description {
  font-size: 0.9em;
  color: rgba(255, 255, 255, 0.7);
  line-height: 1.4;
}

.review-actions {
  display: flex;
  gap: 15px;
  justify-content: center;
  margin-top: 20px;
}

.completion-screen,
.empty-state {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 60vh;
}

.completion-content {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 40px;
  text-align: center;
  max-width: 500px;
}

.completion-icon,
.empty-icon {
  font-size: 4em;
  margin-bottom: 20px;
}

.completion-content h1,
.empty-state h2 {
  color: white;
  margin-bottom: 15px;
}

.completion-content p,
.empty-state p {
  color: rgba(255, 255, 255, 0.8);
  margin-bottom: 30px;
  font-size: 1.1em;
}

.completion-stats {
  display: flex;
  justify-content: space-around;
  margin: 30px 0;
  padding: 20px 0;
  border-top: 1px solid rgba(255, 255, 255, 0.2);
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
}

.stat-item {
  text-align: center;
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

.completion-actions {
  display: flex;
  gap: 15px;
  justify-content: center;
  flex-wrap: wrap;
}

.empty-state {
  color: rgba(255, 255, 255, 0.8);
  text-align: center;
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
    gap: 10px;
  }
  
  .mistake-header {
    flex-direction: column;
    align-items: flex-start;
  }
  
  .rating-options {
    flex-direction: column;
  }
  
  .rating-option {
    min-width: auto;
  }
  
  .review-actions {
    flex-direction: column;
  }
  
  .completion-stats {
    flex-direction: column;
    gap: 20px;
  }
  
  .completion-actions {
    flex-direction: column;
  }
}
</style>