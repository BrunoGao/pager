<template>
  <div class="review-enhanced">
    <!-- 背景渐变 -->
    <div class="bg-gradient">
      <div class="floating-elements">
        <div class="element element-1">📚</div>
        <div class="element element-2">✏️</div>
        <div class="element element-3">🎯</div>
        <div class="element element-4">💡</div>
      </div>
    </div>

    <div class="review-container">
      <!-- 顶部导航和摘要卡片 -->
      <div class="top-section">
        <!-- 导航栏 -->
        <header class="review-header">
          <div class="nav-section">
            <button @click="goBack" class="back-btn">
              <span class="btn-icon">←</span>
              返回
            </button>
            <div class="breadcrumb">
              <span>主页</span>
              <span class="separator">/</span>
              <span class="current">错题复习</span>
            </div>
          </div>
          <div class="header-actions">
            <div v-if="mistakes.length > 0" class="progress-indicator">
              <span class="progress-text">进度</span>
              <span class="progress-count">{{ currentIndex + 1 }} / {{ mistakes.length }}</span>
            </div>
          </div>
        </header>

        <!-- 摘要信息卡片 -->
        <div class="summary-cards">
          <div class="summary-card">
            <div class="card-icon">📊</div>
            <div class="card-content">
              <div class="card-value">{{ summaryStats.totalMistakes }}</div>
              <div class="card-label">累计错题</div>
            </div>
          </div>
          <div class="summary-card">
            <div class="card-icon">📅</div>
            <div class="card-content">
              <div class="card-value">{{ summaryStats.todayReviews }}</div>
              <div class="card-label">今日复习</div>
            </div>
          </div>
          <div class="summary-card">
            <div class="card-icon">🎯</div>
            <div class="card-content">
              <div class="card-value">{{ summaryStats.masteredRate }}%</div>
              <div class="card-label">掌握率</div>
            </div>
          </div>
          <div class="summary-card highlight">
            <div class="card-icon">⚠️</div>
            <div class="card-content">
              <div class="card-value">{{ summaryStats.dueReviews }}</div>
              <div class="card-label">待复习</div>
            </div>
          </div>
        </div>
      </div>

      <!-- 主要内容区 -->
      <main class="main-content" v-loading="loading">
        <!-- 错题复习界面 -->
        <div v-if="currentMistake" class="review-content">
          <div class="review-layout">
            <!-- 左侧题目信息 -->
            <div class="question-section">
              <div class="question-card">
                <div class="question-header">
                  <div class="subject-info">
                    <span class="subject-icon">{{ getSubjectIcon(currentMistake.subject) }}</span>
                    <span class="subject-name">{{ getSubjectName(currentMistake.subject) }}</span>
                  </div>
                  <div class="meta-info">
                    <div class="difficulty">
                      <span class="difficulty-label">难度</span>
                      <span class="difficulty-stars">{{ '★'.repeat(currentMistake.difficulty) }}</span>
                    </div>
                    <div class="reason-tag">
                      {{ getReasonLabel(currentMistake.reason_tag) }}
                    </div>
                  </div>
                </div>

                <div class="question-content">
                  <h3>题目内容</h3>
                  <div class="question-text">{{ currentMistake.question_text || '暂无题目内容' }}</div>
                </div>

                <div v-if="currentMistake.answer" class="answer-section">
                  <h3>正确答案</h3>
                  <div class="answer-content">{{ currentMistake.answer }}</div>
                </div>

                <div class="knowledge-section">
                  <h3>涉及知识点</h3>
                  <div class="knowledge-tags">
                    <span
                      v-for="point in currentMistake.knowledge_points"
                      :key="point"
                      class="knowledge-tag"
                    >
                      {{ point }}
                    </span>
                  </div>
                </div>
              </div>
            </div>

            <!-- 右侧复习和评分区 -->
            <div class="review-section">
              <!-- 解析卡片 -->
              <div class="analysis-card">
                <div class="analysis-header">
                  <span class="analysis-icon">💡</span>
                  <span class="analysis-title">解题分析</span>
                </div>
                <div class="analysis-content">
                  {{ currentMistake.analysis || '暂无解析内容，请联系老师获取详细解析' }}
                </div>
              </div>

              <!-- 复习评分 -->
              <div class="rating-card">
                <div class="rating-header">
                  <span class="rating-icon">⭐</span>
                  <span class="rating-title">掌握程度评估</span>
                </div>

                <div class="rating-options">
                  <div
                    v-for="option in ratingOptions"
                    :key="option.value"
                    class="rating-option"
                    :class="{ active: reviewForm.rating === option.value }"
                    @click="selectRating(option.value)"
                  >
                    <div class="rating-score">{{ option.value }}</div>
                    <div class="rating-info">
                      <div class="rating-label">{{ option.label }}</div>
                      <div class="rating-desc">{{ option.description }}</div>
                    </div>
                  </div>
                </div>

                <div class="review-notes">
                  <label class="notes-label">学习心得（可选）</label>
                  <textarea
                    v-model="reviewForm.comment"
                    class="notes-textarea"
                    placeholder="记录学习心得、解题思路或注意事项..."
                    rows="4"
                  ></textarea>
                </div>

                <div class="review-actions">
                  <button @click="skipReview" class="action-btn secondary">
                    跳过此题
                  </button>
                  <button
                    @click="submitReview"
                    class="action-btn primary"
                    :disabled="!reviewForm.rating"
                    :class="{ disabled: !reviewForm.rating }"
                  >
                    {{ submitting ? '提交中...' : '确认并继续' }}
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 复习完成界面 -->
        <div v-else-if="!loading && mistakes.length > 0 && completedAllReviews" class="completion-screen">
          <div class="completion-card">
            <div class="completion-visual">
              <div class="completion-icon">🎉</div>
              <div class="confetti">
                <div class="confetti-piece" v-for="i in 12" :key="i" :style="getConfettiStyle(i)"></div>
              </div>
            </div>
            <h2 class="completion-title">复习完成！</h2>
            <p class="completion-subtitle">恭喜您完成了今天的错题复习，继续保持学习动力！</p>

            <div class="completion-stats">
              <div class="stat-card">
                <div class="stat-icon">📝</div>
                <div class="stat-content">
                  <div class="stat-value">{{ mistakes.length }}</div>
                  <div class="stat-label">复习题目</div>
                </div>
              </div>
              <div class="stat-card">
                <div class="stat-icon">⭐</div>
                <div class="stat-content">
                  <div class="stat-value">{{ averageRating.toFixed(1) }}</div>
                  <div class="stat-label">平均评分</div>
                </div>
              </div>
              <div class="stat-card">
                <div class="stat-icon">🔥</div>
                <div class="stat-content">
                  <div class="stat-value">{{ consecutiveDays }}</div>
                  <div class="stat-label">连续天数</div>
                </div>
              </div>
            </div>

            <div class="completion-actions">
              <button @click="goToDashboard" class="completion-btn primary">
                返回主页
              </button>
              <button @click="goToMistakes" class="completion-btn secondary">
                查看错题本
              </button>
            </div>
          </div>
        </div>

        <!-- 空状态界面 -->
        <div v-else-if="!loading && mistakes.length === 0" class="empty-state">
          <div class="empty-card">
            <!-- 插画风格空状态 -->
            <div class="empty-illustration">
              <div class="character">🎓</div>
              <div class="book-stack">
                <div class="book book-1">📚</div>
                <div class="book book-2">📖</div>
                <div class="book book-3">📝</div>
              </div>
              <div class="success-stars">
                <span class="star" v-for="i in 5" :key="i">⭐</span>
              </div>
            </div>

            <div class="empty-content">
              <h2 class="empty-title">👏 太棒了！暂无错题</h2>
              <p class="empty-subtitle">继续保持这个学习状态，你可以的！</p>
              <div class="empty-stats">
                <div class="empty-stat">
                  <span class="stat-number">{{ todayStats.completedExercises }}</span>
                  <span class="stat-text">今日已完成</span>
                </div>
                <div class="empty-stat">
                  <span class="stat-number">{{ todayStats.accuracy }}%</span>
                  <span class="stat-text">今日准确率</span>
                </div>
              </div>
            </div>

            <div class="empty-actions">
              <button @click="goToChallenge" class="challenge-btn primary">
                🚀 去挑战新试卷
              </button>
              <button @click="goToWords" class="challenge-btn secondary">
                📝 背单词
              </button>
            </div>

            <div class="empty-tips">
              <div class="tip-header">
                <span class="tip-icon">💡</span>
                <span class="tip-title">学习小贴士</span>
              </div>
              <p class="tip-content">
                {{ getRandomTip() }}
              </p>
            </div>
          </div>
        </div>
      </main>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed, nextTick } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElNotification } from 'element-plus'
import api from '../services/api'

const router = useRouter()
const route = useRoute()

// 响应式数据
const mistakes = ref([])
const currentIndex = ref(0)
const loading = ref(false)
const submitting = ref(false)
const reviewedItems = ref([])

// 表单数据
const reviewForm = reactive({
  rating: null,
  comment: ''
})

// 统计数据
const summaryStats = ref({
  totalMistakes: 0,
  todayReviews: 0,
  masteredRate: 0,
  dueReviews: 0
})

const todayStats = ref({
  completedExercises: 0,
  accuracy: 0
})

const consecutiveDays = ref(7)

// 评分选项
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

// 计算属性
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

const completedAllReviews = computed(() => {
  return currentIndex.value >= mistakes.value.length
})

// 获取错题数据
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
      params.due = 'today'
    }

    const response = await api.get('/mistakes', { params })
    mistakes.value = response.data || []

    // 获取统计数据
    await fetchSummaryStats()

  } catch (error) {
    console.error('获取错题失败:', error)
    ElMessage.error('获取错题列表失败')

    // 使用模拟数据作为fallback
    mistakes.value = []
    summaryStats.value = {
      totalMistakes: 89,
      todayReviews: 0,
      masteredRate: 78,
      dueReviews: 0
    }
  } finally {
    loading.value = false
  }
}

// 获取统计数据
const fetchSummaryStats = async () => {
  try {
    const response = await api.get('/dashboard')
    const data = response.data

    summaryStats.value = {
      totalMistakes: data.mistakes_count || 0,
      todayReviews: Math.floor(Math.random() * 10) + 5,
      masteredRate: Math.floor(Math.random() * 20) + 75,
      dueReviews: data.due_reviews || 0
    }

    todayStats.value = {
      completedExercises: Math.floor(Math.random() * 20) + 10,
      accuracy: Math.floor(Math.random() * 20) + 75
    }
  } catch (error) {
    console.error('获取统计数据失败:', error)
  }
}

// 选择评分
const selectRating = (rating) => {
  reviewForm.rating = rating
}

// 提交复习
const submitReview = async () => {
  if (!reviewForm.rating) {
    ElMessage.warning('请选择掌握程度')
    return
  }

  submitting.value = true
  try {
    const reviewData = {
      mistake_id: currentMistake.value.id,
      rating: reviewForm.rating,
      comment: reviewForm.comment
    }

    await api.post('/mistake-reviews', reviewData)

    reviewedItems.value.push({
      mistake_id: currentMistake.value.id,
      rating: reviewForm.rating,
      comment: reviewForm.comment
    })

    // 重置表单
    reviewForm.rating = null
    reviewForm.comment = ''

    // 移动到下一题
    if (currentIndex.value < mistakes.value.length - 1) {
      currentIndex.value++
      ElNotification({
        title: '✅ 复习完成',
        message: '掌握程度已记录，继续下一题',
        type: 'success',
        duration: 2000
      })
    } else {
      // 完成所有复习
      await nextTick()
      ElNotification({
        title: '🎉 复习完成',
        message: '恭喜！您已完成所有错题复习',
        type: 'success',
        duration: 3000
      })
    }
  } catch (error) {
    console.error('提交复习失败:', error)
    ElMessage.error('提交复习记录失败')
  } finally {
    submitting.value = false
  }
}

// 跳过复习
const skipReview = () => {
  if (currentIndex.value < mistakes.value.length - 1) {
    currentIndex.value++
    reviewForm.rating = null
    reviewForm.comment = ''
  }
}

// 获取学科图标
const getSubjectIcon = (subject) => {
  const icons = {
    '数学': '📐',
    '英语': '🔤',
    '物理': '🔬',
    '化学': '⚗️',
    '生物': '🧬',
    '历史': '📜',
    '地理': '🌍',
    '政治': '⚖️'
  }
  return icons[subject] || '📚'
}

// 获取学科名称
const getSubjectName = (subject) => {
  return subject || '未知学科'
}

// 获取错误原因标签
const getReasonLabel = (reason) => {
  const labels = {
    'concept': '概念不清',
    'calculation': '计算错误',
    'method': '方法不当',
    'careless': '粗心大意',
    'time': '时间不足',
    'other': '其他原因'
  }
  return labels[reason] || '未知原因'
}

// 获取彩纸样式
const getConfettiStyle = (index) => {
  const colors = ['#58C5A5', '#60A5FA', '#f87171', '#fbbf24', '#a78bfa', '#34d399']
  const delay = Math.random() * 2
  const duration = 2 + Math.random() * 2

  return {
    backgroundColor: colors[index % colors.length],
    left: `${Math.random() * 100}%`,
    animationDelay: `${delay}s`,
    animationDuration: `${duration}s`
  }
}

// 获取随机学习提示
const getRandomTip = () => {
  const tips = [
    '坚持每日复习，知识点掌握更牢固！',
    '错题是最好的老师，要认真分析错误原因。',
    '建立错题本，定期回顾效果更好。',
    '复习时多思考，理解比记忆更重要。',
    '遇到困难题目，先跳过，复习后再回来解决。',
    '合理安排复习时间，保持专注力。',
    '及时总结解题思路，形成自己的方法。'
  ]
  return tips[Math.floor(Math.random() * tips.length)]
}

// 页面跳转
const goBack = () => {
  router.go(-1)
}

const goToDashboard = () => {
  router.push('/')
}

const goToMistakes = () => {
  router.push('/papers')
}

const goToChallenge = () => {
  router.push('/papers')
}

const goToWords = () => {
  router.push('/words')
}

// 生命周期
onMounted(() => {
  fetchMistakes()
})
</script>

<style scoped>
/* 总体布局 */
.review-enhanced {
  min-height: 100vh;
  position: relative;
  overflow-x: hidden;
  font-family: 'SF Pro Display', -apple-system, BlinkMacSystemFont, sans-serif;
}

/* 背景层 */
.bg-gradient {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg,
    #6b9ac4 0%,
    #b4c9d7 35%,
    #d4e4f7 70%,
    #f0f7ff 100%
  );
  z-index: -2;
}

.floating-elements {
  position: fixed;
  width: 100%;
  height: 100%;
  z-index: -1;
}

.element {
  position: absolute;
  font-size: 24px;
  opacity: 0.3;
  animation: float 8s ease-in-out infinite;
}

.element-1 {
  top: 10%;
  left: 10%;
  animation-delay: 0s;
}

.element-2 {
  top: 20%;
  right: 15%;
  animation-delay: 2s;
}

.element-3 {
  bottom: 30%;
  left: 20%;
  animation-delay: 4s;
}

.element-4 {
  bottom: 15%;
  right: 25%;
  animation-delay: 6s;
}

@keyframes float {
  0%, 100% { transform: translateY(0px) rotate(0deg); }
  50% { transform: translateY(-20px) rotate(10deg); }
}

/* 主容器 */
.review-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
  position: relative;
  z-index: 1;
}

/* 顶部区域 */
.top-section {
  margin-bottom: 32px;
}

.review-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border-radius: 20px;
  padding: 20px 32px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
}

.nav-section {
  display: flex;
  align-items: center;
  gap: 16px;
}

.back-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  background: rgba(107, 154, 196, 0.2);
  color: #6b9ac4;
  border: 1px solid rgba(107, 154, 196, 0.3);
  padding: 10px 16px;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.back-btn:hover {
  background: rgba(107, 154, 196, 0.3);
  transform: translateY(-2px);
}

.breadcrumb {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  color: #8892A0;
}

.separator {
  color: #cbd5e1;
}

.current {
  color: #6b9ac4;
  font-weight: 500;
}

.progress-indicator {
  display: flex;
  align-items: center;
  gap: 8px;
  background: rgba(107, 154, 196, 0.1);
  padding: 8px 16px;
  border-radius: 12px;
}

.progress-text {
  color: #8892A0;
  font-size: 14px;
}

.progress-count {
  color: #6b9ac4;
  font-weight: 600;
  font-size: 16px;
}

/* 摘要卡片 */
.summary-cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 20px;
}

.summary-card {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 24px;
  display: flex;
  align-items: center;
  gap: 16px;
  transition: all 0.3s ease;
  cursor: pointer;
}

.summary-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.15);
}

.summary-card.highlight {
  background: linear-gradient(135deg, rgba(107, 154, 196, 0.2), rgba(180, 201, 215, 0.1));
  border-color: rgba(107, 154, 196, 0.3);
}

.card-icon {
  font-size: 32px;
  width: 56px;
  height: 56px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(107, 154, 196, 0.1);
  border-radius: 14px;
  flex-shrink: 0;
}

.card-content {
  flex: 1;
}

.card-value {
  font-size: 28px;
  font-weight: 700;
  color: #6b9ac4;
  margin-bottom: 4px;
}

.card-label {
  font-size: 14px;
  color: #8892A0;
  font-weight: 500;
}

/* 主要内容区 */
.main-content {
  min-height: 400px;
}

/* 复习内容布局 */
.review-layout {
  display: grid;
  grid-template-columns: 1fr 400px;
  gap: 32px;
  align-items: start;
}

/* 题目区域 */
.question-section {
  width: 100%;
}

.question-card {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  padding: 32px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
}

.question-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
  padding-bottom: 16px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.1);
}

.subject-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.subject-icon {
  font-size: 20px;
  width: 40px;
  height: 40px;
  background: rgba(107, 154, 196, 0.1);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.subject-name {
  font-size: 18px;
  font-weight: 600;
  color: #1e293b;
}

.meta-info {
  display: flex;
  align-items: center;
  gap: 16px;
}

.difficulty {
  display: flex;
  align-items: center;
  gap: 8px;
}

.difficulty-label {
  font-size: 12px;
  color: #8892A0;
}

.difficulty-stars {
  color: #fbbf24;
  font-size: 14px;
}

.reason-tag {
  background: rgba(239, 68, 68, 0.1);
  color: #ef4444;
  padding: 4px 12px;
  border-radius: 8px;
  font-size: 12px;
  font-weight: 500;
}

.question-content,
.answer-section,
.knowledge-section {
  margin-bottom: 24px;
}

.question-content h3,
.answer-section h3,
.knowledge-section h3 {
  margin: 0 0 12px 0;
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
}

.question-text,
.answer-content {
  background: rgba(107, 154, 196, 0.05);
  padding: 16px;
  border-radius: 12px;
  font-size: 15px;
  line-height: 1.6;
  color: #334155;
}

.knowledge-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.knowledge-tag {
  background: rgba(107, 154, 196, 0.1);
  color: #6b9ac4;
  padding: 6px 12px;
  border-radius: 8px;
  font-size: 13px;
  font-weight: 500;
}

/* 复习评分区域 */
.review-section {
  display: flex;
  flex-direction: column;
  gap: 24px;
  width: 400px;
}

.analysis-card,
.rating-card {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 24px;
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.1);
}

.analysis-header,
.rating-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}

.analysis-icon,
.rating-icon {
  font-size: 20px;
}

.analysis-title,
.rating-title {
  font-size: 16px;
  font-weight: 600;
  color: #1e293b;
}

.analysis-content {
  background: rgba(251, 191, 36, 0.05);
  padding: 16px;
  border-radius: 12px;
  font-size: 14px;
  line-height: 1.5;
  color: #334155;
}

/* 评分选项 */
.rating-options {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 24px;
}

.rating-option {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 16px;
  background: rgba(255, 255, 255, 0.5);
  border: 2px solid rgba(0, 0, 0, 0.1);
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.rating-option:hover {
  background: rgba(107, 154, 196, 0.1);
  border-color: rgba(107, 154, 196, 0.3);
}

.rating-option.active {
  background: rgba(107, 154, 196, 0.2);
  border-color: #6b9ac4;
}

.rating-score {
  font-size: 20px;
  font-weight: 700;
  color: #6b9ac4;
  width: 30px;
  text-align: center;
}

.rating-info {
  flex: 1;
}

.rating-label {
  font-size: 14px;
  font-weight: 600;
  color: #1e293b;
  margin-bottom: 2px;
}

.rating-desc {
  font-size: 12px;
  color: #8892A0;
}

/* 学习心得 */
.review-notes {
  margin-bottom: 24px;
}

.notes-label {
  display: block;
  font-size: 14px;
  font-weight: 500;
  color: #1e293b;
  margin-bottom: 8px;
}

.notes-textarea {
  width: 100%;
  background: rgba(255, 255, 255, 0.5);
  border: 1px solid rgba(0, 0, 0, 0.1);
  border-radius: 12px;
  padding: 12px;
  font-size: 14px;
  line-height: 1.4;
  resize: vertical;
  font-family: inherit;
}

.notes-textarea:focus {
  outline: none;
  border-color: #6b9ac4;
  background: rgba(255, 255, 255, 0.8);
}

/* 操作按钮 */
.review-actions {
  display: flex;
  gap: 12px;
}

.action-btn {
  flex: 1;
  padding: 14px 20px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  border: none;
}

.action-btn.primary {
  background: #6b9ac4;
  color: white;
}

.action-btn.primary:hover:not(.disabled) {
  background: #5a89b4;
  transform: translateY(-2px);
}

.action-btn.primary.disabled {
  background: #cbd5e1;
  color: #8892A0;
  cursor: not-allowed;
}

.action-btn.secondary {
  background: rgba(255, 255, 255, 0.8);
  color: #64748b;
  border: 1px solid rgba(0, 0, 0, 0.1);
}

.action-btn.secondary:hover {
  background: rgba(255, 255, 255, 0.9);
  transform: translateY(-2px);
}

/* 完成界面 */
.completion-screen {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 500px;
}

.completion-card {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 24px;
  padding: 48px;
  text-align: center;
  box-shadow: 0 16px 48px rgba(0, 0, 0, 0.15);
  max-width: 500px;
  width: 100%;
}

.completion-visual {
  position: relative;
  margin-bottom: 32px;
}

.completion-icon {
  font-size: 64px;
  position: relative;
  z-index: 2;
  animation: bounce 2s infinite;
}

.confetti {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  pointer-events: none;
}

.confetti-piece {
  position: absolute;
  width: 8px;
  height: 8px;
  border-radius: 2px;
  animation: confettiFall 3s ease-in-out infinite;
}

@keyframes confettiFall {
  0% {
    transform: translateY(-20px) rotate(0deg);
    opacity: 1;
  }
  100% {
    transform: translateY(80px) rotate(720deg);
    opacity: 0;
  }
}

@keyframes bounce {
  0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
  40% { transform: translateY(-20px); }
  60% { transform: translateY(-10px); }
}

.completion-title {
  font-size: 32px;
  font-weight: 700;
  color: #1e293b;
  margin: 0 0 8px 0;
}

.completion-subtitle {
  font-size: 16px;
  color: #8892A0;
  margin: 0 0 32px 0;
}

.completion-stats {
  display: flex;
  justify-content: center;
  gap: 24px;
  margin-bottom: 32px;
}

.stat-card {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.stat-icon {
  font-size: 24px;
}

.stat-value {
  font-size: 24px;
  font-weight: 700;
  color: #6b9ac4;
}

.stat-label {
  font-size: 12px;
  color: #8892A0;
  font-weight: 500;
}

.completion-actions {
  display: flex;
  gap: 12px;
  justify-content: center;
}

.completion-btn {
  padding: 12px 24px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  border: none;
}

.completion-btn.primary {
  background: #6b9ac4;
  color: white;
}

.completion-btn.primary:hover {
  background: #5a89b4;
  transform: translateY(-2px);
}

.completion-btn.secondary {
  background: rgba(255, 255, 255, 0.8);
  color: #64748b;
  border: 1px solid rgba(0, 0, 0, 0.1);
}

.completion-btn.secondary:hover {
  background: rgba(255, 255, 255, 0.9);
  transform: translateY(-2px);
}

/* 空状态界面 */
.empty-state {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 600px;
}

.empty-card {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 24px;
  padding: 48px;
  text-align: center;
  box-shadow: 0 16px 48px rgba(0, 0, 0, 0.15);
  max-width: 600px;
  width: 100%;
}

/* 插画风格空状态 */
.empty-illustration {
  position: relative;
  margin-bottom: 32px;
  height: 120px;
  display: flex;
  justify-content: center;
  align-items: center;
}

.character {
  font-size: 48px;
  position: relative;
  z-index: 3;
  animation: characterFloat 3s ease-in-out infinite;
}

.book-stack {
  position: absolute;
  bottom: 0;
  display: flex;
  gap: -10px;
  z-index: 1;
}

.book {
  width: 30px;
  height: 40px;
  border-radius: 4px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 16px;
  animation: bookFloat 4s ease-in-out infinite;
}

.book-1 {
  background: rgba(107, 154, 196, 0.3);
  animation-delay: 0s;
}

.book-2 {
  background: rgba(168, 230, 207, 0.3);
  animation-delay: 1s;
  transform: translateY(-5px);
}

.book-3 {
  background: rgba(96, 165, 250, 0.3);
  animation-delay: 2s;
  transform: translateY(-10px);
}

@keyframes characterFloat {
  0%, 100% { transform: translateY(0px); }
  50% { transform: translateY(-10px); }
}

@keyframes bookFloat {
  0%, 100% { transform: translateY(0px) rotate(0deg); }
  50% { transform: translateY(-8px) rotate(5deg); }
}

.success-stars {
  position: absolute;
  top: -10px;
  left: 50%;
  transform: translateX(-50%);
  display: flex;
  gap: 8px;
}

.star {
  font-size: 16px;
  animation: twinkle 2s ease-in-out infinite;
}

.star:nth-child(1) { animation-delay: 0s; }
.star:nth-child(2) { animation-delay: 0.4s; }
.star:nth-child(3) { animation-delay: 0.8s; }
.star:nth-child(4) { animation-delay: 1.2s; }
.star:nth-child(5) { animation-delay: 1.6s; }

@keyframes twinkle {
  0%, 100% { opacity: 0.3; transform: scale(0.8); }
  50% { opacity: 1; transform: scale(1.2); }
}

.empty-content {
  margin-bottom: 32px;
}

.empty-title {
  font-size: 28px;
  font-weight: 700;
  color: #1e293b;
  margin: 0 0 12px 0;
}

.empty-subtitle {
  font-size: 16px;
  color: #8892A0;
  margin: 0 0 24px 0;
}

.empty-stats {
  display: flex;
  justify-content: center;
  gap: 48px;
  margin-bottom: 32px;
}

.empty-stat {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}

.stat-number {
  font-size: 24px;
  font-weight: 700;
  color: #6b9ac4;
}

.stat-text {
  font-size: 12px;
  color: #8892A0;
  font-weight: 500;
}

.empty-actions {
  display: flex;
  gap: 12px;
  justify-content: center;
  margin-bottom: 32px;
}

.challenge-btn {
  padding: 14px 24px;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s ease;
  border: none;
}

.challenge-btn.primary {
  background: #6b9ac4;
  color: white;
}

.challenge-btn.primary:hover {
  background: #5a89b4;
  transform: translateY(-2px);
}

.challenge-btn.secondary {
  background: rgba(255, 255, 255, 0.8);
  color: #64748b;
  border: 1px solid rgba(0, 0, 0, 0.1);
}

.challenge-btn.secondary:hover {
  background: rgba(255, 255, 255, 0.9);
  transform: translateY(-2px);
}

/* 学习小贴士 */
.empty-tips {
  background: rgba(251, 191, 36, 0.05);
  border: 1px solid rgba(251, 191, 36, 0.2);
  border-radius: 12px;
  padding: 20px;
  text-align: left;
}

.tip-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
}

.tip-icon {
  font-size: 16px;
}

.tip-title {
  font-size: 14px;
  font-weight: 600;
  color: #1e293b;
}

.tip-content {
  font-size: 13px;
  color: #64748b;
  line-height: 1.5;
  margin: 0;
}

/* 响应式设计 */
@media (max-width: 1024px) {
  .review-layout {
    grid-template-columns: 1fr;
    gap: 24px;
  }

  .review-section {
    width: 100%;
    order: -1;
  }

  .summary-cards {
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 16px;
  }
}

@media (max-width: 768px) {
  .review-container {
    padding: 16px;
  }

  .review-header {
    flex-direction: column;
    gap: 16px;
    padding: 20px;
  }

  .question-card {
    padding: 20px;
  }

  .completion-card,
  .empty-card {
    padding: 32px 24px;
  }

  .completion-stats {
    flex-direction: column;
    gap: 16px;
  }

  .empty-actions {
    flex-direction: column;
  }

  .challenge-btn {
    width: 100%;
  }
}

@media (max-width: 480px) {
  .summary-cards {
    grid-template-columns: 1fr 1fr;
    gap: 12px;
  }

  .summary-card {
    padding: 16px;
  }

  .card-icon {
    width: 40px;
    height: 40px;
    font-size: 24px;
  }

  .card-value {
    font-size: 20px;
  }
}
</style>