<template>
  <div class="enhanced-question-card" :id="`question-${questionNumber}`">
    <!-- 题目头部 -->
    <div class="question-header">
      <div class="question-number">
        <div class="number-badge">
          <span class="number-text">{{ questionNumber }}</span>
        </div>
        <div class="question-type-badge">
          <el-tag :type="getTypeColor()" size="small">
            {{ getTypeLabel() }}
          </el-tag>
        </div>
      </div>
      <div class="question-meta">
        <div class="score-badge" v-if="score">
          <span class="score-text">{{ score }}</span>
        </div>
        <div class="difficulty-badge">
          <el-rate
            v-model="question.difficulty"
            :max="5"
            size="small"
            disabled
            show-score
            text-color="#ff9900"
          />
        </div>
      </div>
    </div>

    <!-- 题目内容 -->
    <div class="question-content">
      <!-- 题干 -->
      <div class="question-stem" v-html="formattedQuestionText"></div>

      <!-- 题目图片 -->
      <div v-if="hasImages" class="question-images">
        <div
          v-for="(image, index) in questionImages"
          :key="`image-${index}`"
          class="image-container"
          @click="openImageModal(image)"
        >
          <img
            :src="getImageUrl(image)"
            :alt="`题目图片${index + 1}`"
            class="question-image"
            @error="onImageError"
          />
          <div class="image-overlay">
            <el-icon><ZoomIn /></el-icon>
          </div>
        </div>
      </div>

      <!-- 选项区域 -->
      <div v-if="isChoiceQuestion" class="options-container">
        <div class="options-grid">
          <div
            v-for="(option, key) in question.options"
            :key="key"
            class="option-item"
            :class="{
              'selected': isOptionSelected(key),
              'correct': isCorrectOption(key),
              'wrong': isWrongOption(key)
            }"
            @click="selectOption(key)"
          >
            <div class="option-label">
              <span class="label-text">{{ key }}</span>
            </div>
            <div class="option-content" v-html="formatOptionText(option)"></div>
            <div class="option-indicator">
              <el-icon v-if="isCorrectOption(key)" class="correct-icon"><Check /></el-icon>
              <el-icon v-else-if="isWrongOption(key)" class="wrong-icon"><Close /></el-icon>
            </div>
          </div>
        </div>
      </div>

      <!-- 答案区域 -->
      <div class="answer-section">
        <div class="answer-toggle" @click="toggleAnswer">
          <span class="toggle-icon">
            <el-icon>
              <component :is="showAnswer ? 'Hide' : 'View'" />
            </el-icon>
          </span>
          <span class="toggle-text">
            {{ showAnswer ? '收起解析' : '展开解析' }}
          </span>
          <el-icon class="toggle-arrow" :class="{ 'expanded': showAnswer }">
            <ArrowDown />
          </el-icon>
        </div>

        <transition name="slide-down">
          <div v-show="showAnswer" class="answer-content">
            <!-- 正确答案 -->
            <div class="answer-item">
              <div class="answer-label">
                <el-icon><Check /></el-icon>
                <span>正确答案</span>
              </div>
              <div class="answer-text">{{ question.correct_answer || '暂无答案' }}</div>
            </div>

            <!-- 解析 -->
            <div v-if="question.explanation" class="explanation-item">
              <div class="explanation-label">
                <el-icon><Document /></el-icon>
                <span>题目解析</span>
              </div>
              <div class="explanation-text" v-html="formatExplanation(question.explanation)"></div>
            </div>

            <!-- 知识点 -->
            <div v-if="hasKnowledgePoints" class="knowledge-points-item">
              <div class="knowledge-label">
                <el-icon><Collection /></el-icon>
                <span>知识点</span>
              </div>
              <div class="knowledge-tags">
                <el-tag
                  v-for="point in knowledgePoints"
                  :key="point"
                  size="small"
                  type="warning"
                  effect="light"
                >
                  {{ point }}
                </el-tag>
              </div>
            </div>
          </div>
        </transition>
      </div>
    </div>

    <!-- 题目操作 -->
    <div class="question-actions">
      <el-button-group>
        <el-button size="small" @click="editQuestion" icon="Edit">编辑</el-button>
        <el-button size="small" @click="addToFavorites" icon="Star">收藏</el-button>
        <el-button size="small" @click="reportError" icon="Warning">纠错</el-button>
        <el-button size="small" type="danger" @click="deleteQuestion" icon="Delete">删除</el-button>
      </el-button-group>
    </div>

    <!-- 图片预览模态框 -->
    <el-dialog v-model="imageModalVisible" title="图片预览" width="80%">
      <img :src="modalImageUrl" class="modal-image" />
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import {
  Check,
  Close,
  Document,
  Collection,
  Edit,
  Star,
  Warning,
  Delete,
  ZoomIn,
  View,
  Hide,
  ArrowDown
} from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { formatQuestionText } from '../utils/mathRenderer'

// Props
const props = defineProps({
  question: {
    type: Object,
    required: true
  },
  showAnswerInitially: {
    type: Boolean,
    default: false
  },
  index: {
    type: String,
    default: null
  }
})

// Emits
const emit = defineEmits(['edit', 'delete', 'favorite', 'report-error'])

// 响应式数据
const showAnswer = ref(props.showAnswerInitially)
const selectedOptions = ref([])
const imageModalVisible = ref(false)
const modalImageUrl = ref('')

// 计算属性
const questionNumber = computed(() => {
  // 处理题号显示逻辑
  const qn = props.question.question_number
  if (qn && qn !== 'None' && qn !== 'null' && qn !== null && qn !== '') {
    return qn
  }
  // 如果没有有效题号，使用传入的index或者fallback
  return props.index || props.question.id?.toString() || '1'
})

const score = computed(() => {
  // 从题目内容中提取分值
  const text = props.question.question_content || props.question.text || ''
  const match = text.match(/(\d+\.?\d*)\s*分/)
  return match ? `${match[1]}分` : null
})

const isChoiceQuestion = computed(() => {
  return props.question.options && Object.keys(props.question.options).length > 0
})

const hasImages = computed(() => {
  return props.question.images && props.question.images.length > 0
})

const questionImages = computed(() => {
  return props.question.images || []
})

const hasKnowledgePoints = computed(() => {
  return props.question.knowledge_points && props.question.knowledge_points.length > 0
})

const knowledgePoints = computed(() => {
  return props.question.knowledge_points || []
})

const formattedQuestionText = computed(() => {
  return formatQuestionText(props.question.question_content || props.question.text || '')
})

// 方法
const getTypeLabel = () => {
  const typeMap = {
    'choice': '选择题',
    'single_choice': '单选题',
    'multiple_choice': '多选题',
    'fill_blank': '填空题',
    'calculation': '计算题',
    'essay': '问答题',
    'solve': '解答题',
    'prove': '证明题',
    'general': '综合题'
  }
  return typeMap[props.question.question_type] || typeMap['general']
}

const getTypeColor = () => {
  const colorMap = {
    'choice': 'primary',
    'single_choice': 'primary',
    'multiple_choice': 'primary',
    'fill_blank': 'success',
    'calculation': 'warning',
    'essay': 'info',
    'solve': 'warning',
    'prove': 'success',
    'general': 'info'
  }
  return colorMap[props.question.question_type] || colorMap['general']
}

const formatOptionText = (text) => {
  return formatQuestionText(text)
}

const formatExplanation = (text) => {
  return formatQuestionText(text)
}

const isOptionSelected = (key) => {
  return selectedOptions.value.includes(key)
}

const isCorrectOption = (key) => {
  return props.question.correct_answer === key
}

const isWrongOption = (key) => {
  return isOptionSelected(key) && !isCorrectOption(key)
}

const selectOption = (key) => {
  if (props.question.question_type === 'multiple_choice') {
    const index = selectedOptions.value.indexOf(key)
    if (index > -1) {
      selectedOptions.value.splice(index, 1)
    } else {
      selectedOptions.value.push(key)
    }
  } else {
    selectedOptions.value = [key]
  }
}

const toggleAnswer = () => {
  showAnswer.value = !showAnswer.value
}

const getImageUrl = (image) => {
  // 根据图片数据格式生成URL
  if (typeof image === 'string') {
    if (image.startsWith('http')) {
      return image
    }
    return `/api/images/${image}`
  }

  if (typeof image === 'object') {
    // 处理后端返回的图片对象格式
    if (image.url) {
      return image.url
    }
    if (image.path) {
      // 如果是相对路径，转换为绝对路径
      if (image.path.startsWith('uploads/')) {
        return `/api/${image.path}`
      }
      return image.path
    }
    if (image.filename) {
      return `/api/images/${image.filename}`
    }
  }

  return '/placeholder-image.jpg'
}

const onImageError = (event) => {
  event.target.src = '/placeholder-image.jpg'
}

const openImageModal = (image) => {
  modalImageUrl.value = getImageUrl(image)
  imageModalVisible.value = true
}

const editQuestion = () => {
  emit('edit', props.question)
}

const deleteQuestion = () => {
  emit('delete', props.question)
}

const addToFavorites = () => {
  emit('favorite', props.question)
  ElMessage.success('已添加到收藏')
}

const reportError = () => {
  emit('report-error', props.question)
  ElMessage.info('感谢您的反馈，我们会尽快处理')
}

// 生命周期
onMounted(() => {
  // 可以在这里添加初始化逻辑
})
</script>

<style scoped>
.enhanced-question-card {
  background: white;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  margin-bottom: 24px;
  overflow: hidden;
  border: 1px solid #e8eaed;
  transition: all 0.3s ease;
}

.enhanced-question-card:hover {
  box-shadow: 0 8px 30px rgba(0, 0, 0, 0.12);
  transform: translateY(-2px);
}

/* 题目头部 */
.question-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 16px 20px;
  color: white;
}

.question-number {
  display: flex;
  align-items: center;
  gap: 12px;
}

.number-badge {
  background: rgba(255, 255, 255, 0.2);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  padding: 8px 16px;
  min-width: 60px;
  text-align: center;
}

.number-text {
  font-size: 1.2em;
  font-weight: bold;
}

.question-type-badge {
  background: rgba(255, 255, 255, 0.15);
  border-radius: 20px;
  padding: 4px 12px;
}

.question-meta {
  display: flex;
  align-items: center;
  gap: 16px;
}

.score-badge {
  background: #ff4757;
  color: white;
  padding: 6px 12px;
  border-radius: 16px;
  font-weight: 600;
  font-size: 0.9em;
  box-shadow: 0 2px 8px rgba(255, 71, 87, 0.3);
}

/* 题目内容 */
.question-content {
  padding: 24px;
}

.question-stem {
  font-size: 1.1em;
  line-height: 1.7;
  color: #2c3e50;
  margin-bottom: 20px;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
}

/* 数学公式样式 */
:deep(.math-symbol) {
  font-family: 'Cambria Math', 'Times New Roman', serif;
  color: #3498db;
  font-weight: 500;
  margin: 0 2px;
}

:deep(.math-term) {
  color: #27ae60;
  font-weight: 500;
  margin: 0 2px;
}

:deep(.coordinate-point) {
  background: #e8f4fd;
  border: 1px solid #bee5eb;
  border-radius: 4px;
  padding: 2px 6px;
  margin: 0 3px;
  font-family: 'Courier New', monospace;
}

.point-label {
  color: #2980b9;
  font-weight: bold;
}

.point-coords {
  color: #2980b9;
}

:deep(.fraction) {
  display: inline-block;
  vertical-align: middle;
  text-align: center;
  margin: 0 4px;
}

:deep(.numerator) {
  display: block;
  border-bottom: 1px solid #2c3e50;
  padding: 2px 4px;
}

:deep(.fraction-bar) {
  height: 1px;
  background: #2c3e50;
}

:deep(.denominator) {
  display: block;
  padding: 2px 4px;
}

:deep(.superscript) {
  vertical-align: super;
  font-size: 0.8em;
  color: #e74c3c;
}

:deep(.subscript) {
  vertical-align: sub;
  font-size: 0.8em;
  color: #e74c3c;
}

/* 子题样式 */
:deep(.sub-question) {
  margin: 16px 0;
  padding: 16px;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #3498db;
}

:deep(.sub-question-number) {
  color: #3498db;
  font-weight: bold;
  font-size: 1.1em;
  margin-bottom: 8px;
}

:deep(.sub-question-content) {
  color: #34495e;
  line-height: 1.6;
}

/* 题目图片 */
.question-images {
  margin: 20px 0;
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 16px;
}

.image-container {
  position: relative;
  border-radius: 8px;
  overflow: hidden;
  border: 2px solid #e1e8ed;
  background: white;
  cursor: pointer;
  transition: all 0.3s ease;
}

.image-container:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
  border-color: #3498db;
}

.question-image {
  width: 100%;
  height: auto;
  max-height: 300px;
  object-fit: contain;
  display: block;
}

.image-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  opacity: 0;
  transition: opacity 0.3s ease;
  color: white;
  font-size: 24px;
}

.image-container:hover .image-overlay {
  opacity: 1;
}

/* 选项区域 */
.options-container {
  margin: 24px 0;
}

.options-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 12px;
}

.option-item {
  display: flex;
  align-items: center;
  padding: 16px;
  background: #f8f9fa;
  border: 2px solid #e9ecef;
  border-radius: 12px;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
}

.option-item:hover {
  background: #e3f2fd;
  border-color: #3498db;
  transform: translateX(4px);
}

.option-item.selected {
  background: #e3f2fd;
  border-color: #2196f3;
  box-shadow: 0 0 16px rgba(33, 150, 243, 0.2);
}

.option-item.correct {
  background: #e8f5e8;
  border-color: #4caf50;
}

.option-item.wrong {
  background: #ffebee;
  border-color: #f44336;
}

.option-label {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: bold;
  font-size: 1.1em;
  margin-right: 16px;
  flex-shrink: 0;
  box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
}

.option-content {
  flex: 1;
  line-height: 1.5;
  color: #2c3e50;
}

.option-indicator {
  margin-left: 12px;
  flex-shrink: 0;
}

.correct-icon {
  color: #4caf50;
  font-size: 20px;
}

.wrong-icon {
  color: #f44336;
  font-size: 20px;
}

/* 答案区域 */
.answer-section {
  border-top: 1px solid #e9ecef;
  background: #fafbfc;
}

.answer-toggle {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 16px;
  cursor: pointer;
  color: #6c757d;
  font-weight: 500;
  transition: all 0.3s ease;
  user-select: none;
}

.answer-toggle:hover {
  background: #f0f2f5;
  color: #495057;
}

.toggle-arrow {
  transition: transform 0.3s ease;
}

.toggle-arrow.expanded {
  transform: rotate(180deg);
}

.answer-content {
  padding: 0 24px 24px;
}

.answer-item, .explanation-item, .knowledge-points-item {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  margin-bottom: 16px;
  padding: 16px;
  border-radius: 8px;
}

.answer-item {
  background: #d4edda;
  border-left: 4px solid #28a745;
}

.explanation-item {
  background: #fff3cd;
  border-left: 4px solid #ffc107;
}

.knowledge-points-item {
  background: #f8f9fa;
  border-left: 4px solid #17a2b8;
}

.answer-label, .explanation-label, .knowledge-label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-weight: bold;
  color: #495057;
  min-width: 100px;
  flex-shrink: 0;
}

.answer-text, .explanation-text {
  flex: 1;
  line-height: 1.6;
}

.answer-text {
  color: #155724;
  font-weight: 500;
}

.explanation-text {
  color: #856404;
}

.knowledge-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  flex: 1;
}

/* 题目操作 */
.question-actions {
  padding: 16px 24px;
  border-top: 1px solid #e9ecef;
  background: #fafbfc;
}

/* 动画效果 */
.slide-down-enter-active,
.slide-down-leave-active {
  transition: all 0.3s ease;
  overflow: hidden;
}

.slide-down-enter-from,
.slide-down-leave-to {
  max-height: 0;
  opacity: 0;
  padding-top: 0;
  padding-bottom: 0;
}

.slide-down-enter-to,
.slide-down-leave-from {
  max-height: 500px;
  opacity: 1;
  padding-top: 24px;
  padding-bottom: 24px;
}

/* 图片模态框 */
.modal-image {
  width: 100%;
  height: auto;
  max-height: 70vh;
  object-fit: contain;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .question-header {
    flex-direction: column;
    gap: 12px;
    text-align: center;
  }

  .question-content {
    padding: 16px;
  }

  .options-grid {
    grid-template-columns: 1fr;
  }

  .question-images {
    grid-template-columns: 1fr;
  }

  .answer-item, .explanation-item, .knowledge-points-item {
    flex-direction: column;
    gap: 8px;
  }

  .answer-label, .explanation-label, .knowledge-label {
    min-width: auto;
    margin-bottom: 8px;
  }
}
</style>