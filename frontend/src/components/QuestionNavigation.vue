<template>
  <div class="question-navigation">
    <div class="nav-header">
      <div class="nav-title">
        <el-icon><Document /></el-icon>
        <span>题目导航</span>
      </div>
      <div class="nav-stats">
        <el-tag type="primary" size="small">共{{ totalQuestions }}题</el-tag>
        <el-tag v-if="answeredCount > 0" type="success" size="small">
          已答{{ answeredCount }}题
        </el-tag>
      </div>
    </div>

    <div class="nav-content">
      <!-- 搜索框 -->
      <div class="nav-search">
        <el-input
          v-model="searchQuery"
          placeholder="搜索题号..."
          size="small"
          clearable
        >
          <template #prefix>
            <el-icon><Search /></el-icon>
          </template>
        </el-input>
      </div>

      <!-- 题号网格 -->
      <div class="question-grid">
        <div
          v-for="question in filteredQuestions"
          :key="question.id || question.number"
          class="question-item"
          :class="{
            'current': isCurrentQuestion(question),
            'answered': isAnswered(question),
            'wrong': isWrongAnswer(question),
            'flagged': isFlagged(question),
            'has-image': hasImage(question),
            'is-choice': isChoiceQuestion(question)
          }"
          @click="navigateToQuestion(question)"
          :title="getQuestionTooltip(question)"
        >
          <div class="question-number">{{ getQuestionNumber(question) }}</div>
          <div class="question-indicators">
            <el-icon v-if="hasImage(question)" class="image-icon"><Picture /></el-icon>
            <el-icon v-if="isChoiceQuestion(question)" class="choice-icon"><List /></el-icon>
            <el-icon v-if="isFlagged(question)" class="flag-icon"><Star /></el-icon>
          </div>
        </div>
      </div>

      <!-- 快速跳转 -->
      <div class="quick-jump">
        <el-select
          v-model="selectedQuestion"
          placeholder="快速跳转到题目..."
          size="small"
          filterable
          @change="navigateToSelected"
        >
          <el-option
            v-for="question in questions"
            :key="question.id || question.number"
            :label="`题目 ${getQuestionNumber(question)}`"
            :value="question.id || question.number"
          >
            <div class="jump-option">
              <span class="jump-number">{{ getQuestionNumber(question) }}</span>
              <span class="jump-preview">{{ getQuestionPreview(question) }}</span>
              <div class="jump-tags">
                <el-tag v-if="isChoiceQuestion(question)" size="small">选择</el-tag>
                <el-tag v-if="hasImage(question)" size="small" type="warning">图片</el-tag>
              </div>
            </div>
          </el-option>
        </el-select>
      </div>

      <!-- 筛选器 -->
      <div class="nav-filters">
        <el-checkbox-group v-model="selectedFilters" size="small" @change="onFiltersChange">
          <el-checkbox label="answered">已答题</el-checkbox>
          <el-checkbox label="unanswered">未答题</el-checkbox>
          <el-checkbox label="wrong">错题</el-checkbox>
          <el-checkbox label="flagged">标记题</el-checkbox>
          <el-checkbox label="image">有图</el-checkbox>
          <el-checkbox label="choice">选择题</el-checkbox>
        </el-checkbox-group>
      </div>

      <!-- 统计信息 -->
      <div class="nav-statistics">
        <div class="stat-item">
          <div class="stat-label">正确率</div>
          <div class="stat-value">{{ accuracyRate }}%</div>
        </div>
        <div class="stat-item">
          <div class="stat-label">用时</div>
          <div class="stat-value">{{ formatTime(timeSpent) }}</div>
        </div>
      </div>
    </div>

    <!-- 操作按钮 -->
    <div class="nav-actions">
      <el-button size="small" @click="expandAll" :icon="Expand">展开全部</el-button>
      <el-button size="small" @click="collapseAll" :icon="Fold">收起全部</el-button>
      <el-button size="small" @click="resetProgress" :icon="Refresh" type="warning">
        重置进度
      </el-button>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch } from 'vue'
import {
  Document,
  Search,
  Picture,
  List,
  Star,
  Expand,
  Fold,
  Refresh
} from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'

// Props
const props = defineProps({
  questions: {
    type: Array,
    required: true
  },
  currentQuestionId: {
    type: [String, Number],
    default: null
  },
  answeredQuestions: {
    type: Array,
    default: () => []
  },
  wrongQuestions: {
    type: Array,
    default: () => []
  },
  flaggedQuestions: {
    type: Array,
    default: () => []
  },
  timeSpent: {
    type: Number,
    default: 0
  }
})

// Emits
const emit = defineEmits(['navigate', 'expand-all', 'collapse-all', 'reset-progress'])

// 响应式数据
const searchQuery = ref('')
const selectedFilters = ref([])
const selectedQuestion = ref(null)

// 计算属性
const totalQuestions = computed(() => props.questions.length)

const answeredCount = computed(() => {
  return props.answeredQuestions?.length || 0
})

const correctCount = computed(() => {
  const wrongIds = props.wrongQuestions?.map(q => q.id || q.number) || []
  const answeredIds = props.answeredQuestions?.map(q => q.id || q.number) || []
  return answeredIds.filter(id => !wrongIds.includes(id)).length
})

const accuracyRate = computed(() => {
  if (answeredCount.value === 0) return 0
  return Math.round((correctCount.value / answeredCount.value) * 100)
})

const filteredQuestions = computed(() => {
  let filtered = props.questions

  // 应用筛选器
  if (selectedFilters.value.length > 0) {
    filtered = filtered.filter(question => {
      const hasAnswered = isAnswered(question)
      const hasWrong = isWrongAnswer(question)
      const hasFlagged = isFlagged(question)
      const hasImageImg = hasImage(question)
      const isChoice = isChoiceQuestion(question)

      return selectedFilters.value.every(filter => {
        switch (filter) {
          case 'answered': return hasAnswered
          case 'unanswered': return !hasAnswered
          case 'wrong': return hasWrong
          case 'flagged': return hasFlagged
          case 'image': return hasImageImg
          case 'choice': return isChoice
          default: return true
        }
      })
    })
  }

  // 应用搜索
  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase()
    filtered = filtered.filter(question => {
      const number = getQuestionNumber(question)
      const text = (question.question_content || question.text || '').toLowerCase()
      return number.includes(query) || text.includes(query)
    })
  }

  return filtered
})

// 方法
const getQuestionNumber = (question) => {
  return question.question_number || question.number || '1'
}

const isCurrentQuestion = (question) => {
  const currentId = props.currentQuestionId
  const questionId = question.id || question.number
  return questionId === currentId
}

const isAnswered = (question) => {
  const questionId = question.id || question.number
  return props.answeredQuestions?.some(q =>
    (q.id || q.number) === questionId
  ) || false
}

const isWrongAnswer = (question) => {
  const questionId = question.id || question.number
  return props.wrongQuestions?.some(q =>
    (q.id || q.number) === questionId
  ) || false
}

const isFlagged = (question) => {
  const questionId = question.id || question.number
  return props.flaggedQuestions?.some(q =>
    (q.id || q.number) === questionId
  ) || false
}

const hasImage = (question) => {
  return question.images && question.images.length > 0
}

const isChoiceQuestion = (question) => {
  return question.options && Object.keys(question.options).length > 0
}

const getQuestionTooltip = (question) => {
  const number = getQuestionNumber(question)
  const type = isChoiceQuestion(question) ? '选择题' : '解答题'
  const status = isAnswered(question) ? (isWrongAnswer(question) ? '答错' : '答对') : '未答'
  const image = hasImage(question) ? '含图片' : ''

  return `题目${number} - ${type} - ${status}${image ? ' - ' + image : ''}`
}

const getQuestionPreview = (question) => {
  const text = question.question_content || question.text || ''
  return text.length > 30 ? text.substring(0, 30) + '...' : text
}

const navigateToQuestion = (question) => {
  emit('navigate', question)
}

const navigateToSelected = (questionId) => {
  const question = props.questions.find(q =>
    (q.id || q.number) === questionId
  )
  if (question) {
    navigateToQuestion(question)
  }
  selectedQuestion.value = null
}

const onFiltersChange = () => {
  // 筛选逻辑已在计算属性中处理
}

const expandAll = () => {
  emit('expand-all')
}

const collapseAll = () => {
  emit('collapse-all')
}

const resetProgress = async () => {
  try {
    await ElMessageBox.confirm(
      '确定要重置所有答题进度吗？此操作不可恢复。',
      '重置进度',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )

    emit('reset-progress')
    ElMessage.success('进度已重置')
  } catch {
    // 用户取消
  }
}

const formatTime = (seconds) => {
  if (seconds < 60) return `${seconds}秒`
  const minutes = Math.floor(seconds / 60)
  const remainingSeconds = seconds % 60
  return `${minutes}分${remainingSeconds}秒`
}

// 监听器
watch(() => props.currentQuestionId, (newId) => {
  if (newId) {
    // 自动滚动到当前题目
    const element = document.querySelector(`.question-item.current`)
    if (element) {
      element.scrollIntoView({ behavior: 'smooth', block: 'center' })
    }
  }
})
</script>

<style scoped>
.question-navigation {
  background: white;
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
  overflow: hidden;
  border: 1px solid #e4e7ed;
}

/* 导航头部 */
.nav-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px 20px;
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border-bottom: 1px solid #e4e7ed;
}

.nav-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-weight: bold;
  color: #2c3e50;
}

.nav-stats {
  display: flex;
  gap: 8px;
}

/* 导航内容 */
.nav-content {
  padding: 20px;
}

/* 搜索框 */
.nav-search {
  margin-bottom: 16px;
}

/* 题号网格 */
.question-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(50px, 1fr));
  gap: 8px;
  margin-bottom: 20px;
  max-height: 300px;
  overflow-y: auto;
  padding: 2px;
}

.question-item {
  position: relative;
  aspect-ratio: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: #f8f9fa;
  border: 2px solid #e9ecef;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.2s ease;
  font-weight: 500;
  font-size: 0.9em;
  color: #6c757d;
  overflow: hidden;
}

.question-item:hover {
  background: #e3f2fd;
  border-color: #3498db;
  color: #2c3e50;
  transform: translateY(-2px);
}

.question-item.current {
  background: #3498db;
  border-color: #2980b9;
  color: white;
  box-shadow: 0 4px 12px rgba(52, 152, 219, 0.3);
}

.question-item.answered {
  background: #d4edda;
  border-color: #c3e6cb;
  color: #155724;
}

.question-item.wrong {
  background: #f8d7da;
  border-color: #f5c6cb;
  color: #721c24;
}

.question-item.flagged {
  border-color: #ffc107;
  background: #fff3cd;
  color: #856404;
}

.question-item.has-image {
  border-style: dashed;
  border-color: #17a2b8;
}

.question-item.is-choice {
  border-width: 3px;
  border-color: #6f42c1;
}

.question-number {
  font-size: 1.1em;
  font-weight: bold;
  line-height: 1;
}

.question-indicators {
  position: absolute;
  top: 2px;
  right: 2px;
  display: flex;
  gap: 1px;
}

.image-icon, .choice-icon, .flag-icon {
  font-size: 10px;
  color: #6c757d;
}

.current .image-icon,
.current .choice-icon,
.current .flag-icon {
  color: white;
}

/* 快速跳转 */
.quick-jump {
  margin-bottom: 16px;
}

.jump-option {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 0;
}

.jump-number {
  font-weight: bold;
  color: #3498db;
  min-width: 40px;
}

.jump-preview {
  flex: 1;
  color: #6c757d;
  font-size: 0.9em;
}

.jump-tags {
  display: flex;
  gap: 4px;
}

/* 筛选器 */
.nav-filters {
  margin-bottom: 16px;
  padding: 12px;
  background: #f8f9fa;
  border-radius: 8px;
}

/* 统计信息 */
.nav-statistics {
  display: flex;
  gap: 20px;
  padding: 16px;
  background: #f8f9fa;
  border-radius: 8px;
  border-top: 1px solid #e9ecef;
}

.stat-item {
  flex: 1;
  text-align: center;
}

.stat-label {
  font-size: 0.9em;
  color: #6c757d;
  margin-bottom: 4px;
}

.stat-value {
  font-size: 1.2em;
  font-weight: bold;
  color: #2c3e50;
}

/* 操作按钮 */
.nav-actions {
  display: flex;
  gap: 8px;
  padding: 16px 20px;
  background: #f8f9fa;
  border-top: 1px solid #e9ecef;
  justify-content: center;
}

/* 滚动条样式 */
.question-grid::-webkit-scrollbar {
  width: 6px;
}

.question-grid::-webkit-scrollbar-track {
  background: #f1f1f1;
  border-radius: 3px;
}

.question-grid::-webkit-scrollbar-thumb {
  background: #c1c1c1;
  border-radius: 3px;
}

.question-grid::-webkit-scrollbar-thumb:hover {
  background: #a8a8a8;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .nav-header {
    flex-direction: column;
    gap: 12px;
    text-align: center;
  }

  .question-grid {
    grid-template-columns: repeat(auto-fill, minmax(40px, 1fr));
    gap: 6px;
  }

  .nav-statistics {
    flex-direction: column;
    gap: 12px;
  }

  .nav-actions {
    flex-wrap: wrap;
  }
}
</style>