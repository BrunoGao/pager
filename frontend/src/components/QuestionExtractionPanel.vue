<template>
  <div class="question-extraction-panel glass-card">
    <div class="panel-header">
      <h3 class="panel-title">🎯 题目提取与识别</h3>
      <el-tag type="success" size="small">{{ extractedCount }} 题</el-tag>
    </div>

    <el-tabs v-model="activeTab" class="extraction-tabs">
      <!-- Tab 1: AI 自动提取 -->
      <el-tab-pane label="AI 自动提取" name="auto">
        <div class="tab-content">
          <div v-if="autoQuestions.length === 0" class="empty-state">
            <div class="empty-icon">🤖</div>
            <h4>AI 自动题目识别</h4>
            <p>点击左侧"AI 自动识别全部题目"按钮开始智能提取</p>
            <div class="feature-tips">
              <div class="tip-item">
                <el-icon class="tip-icon"><Check /></el-icon>
                <span>自动识别题干、选项、答案</span>
              </div>
              <div class="tip-item">
                <el-icon class="tip-icon"><Check /></el-icon>
                <span>AI 分析知识点和难度</span>
              </div>
              <div class="tip-item">
                <el-icon class="tip-icon"><Check /></el-icon>
                <span>支持 LaTeX 数学公式渲染</span>
              </div>
            </div>
          </div>

          <div v-else class="questions-list">
            <div
              v-for="(question, index) in autoQuestions"
              :key="question.id"
              class="question-card"
              :class="{ 'low-confidence': question.confidence < 0.8 }"
            >
              <div class="question-header">
                <div class="question-number">题目 {{ index + 1 }}</div>
                <div class="question-meta">
                  <el-tag :type="getTypeColor(question.type)" size="small">
                    {{ question.type }}
                  </el-tag>
                  <el-tag type="warning" size="small">
                    {{ getDifficultyLabel(question.difficulty) }}
                  </el-tag>
                  <el-tag
                    v-if="question.confidence < 0.8"
                    type="danger"
                    size="small"
                  >
                    置信度: {{ Math.round(question.confidence * 100) }}%
                  </el-tag>
                </div>
              </div>

              <div class="question-content">
                <div class="question-stem" v-html="formatQuestionText(question.question)"></div>

                <div v-if="question.options" class="question-options">
                  <div
                    v-for="(option, key) in question.options"
                    :key="key"
                    class="option-item"
                  >
                    <span class="option-label">{{ key }}.</span>
                    <span class="option-text">{{ option }}</span>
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
                    class="knowledge-tag"
                  >
                    {{ point }}
                  </el-tag>
                </div>
                <div class="question-actions">
                  <el-button @click="editQuestion(question)" size="small" icon="Edit">
                    修正
                  </el-button>
                  <el-button
                    @click="saveQuestion(question)"
                    type="primary"
                    size="small"
                    icon="Check"
                  >
                    保存到题库
                  </el-button>
                </div>
              </div>

              <!-- AI 低置信度提示 -->
              <div v-if="question.confidence < 0.8" class="ai-warning">
                <el-icon><Warning /></el-icon>
                <span>识别不完整，建议人工修正或</span>
                <el-button
                  @click="reparse(question)"
                  type="text"
                  size="small"
                  class="reparse-btn"
                >
                  调用 AI 重新解析
                </el-button>
              </div>
            </div>
          </div>
        </div>
      </el-tab-pane>

      <!-- Tab 2: 手动添加 -->
      <el-tab-pane label="手动添加" name="manual">
        <div class="tab-content">
          <el-form :model="manualForm" label-width="80px" class="manual-form">
            <el-form-item label="题目类型">
              <el-select v-model="manualForm.type" placeholder="选择题目类型">
                <el-option label="选择题" value="choice" />
                <el-option label="填空题" value="fill_blank" />
                <el-option label="计算题" value="calculation" />
                <el-option label="问答题" value="essay" />
              </el-select>
            </el-form-item>

            <el-form-item label="题目内容">
              <el-input
                v-model="manualForm.question"
                type="textarea"
                :rows="4"
                placeholder="输入题目内容（支持 LaTeX 公式）"
              />
            </el-form-item>

            <div v-if="manualForm.type === 'choice'" class="options-input">
              <el-form-item label="选项 A">
                <el-input v-model="manualForm.options.A" />
              </el-form-item>
              <el-form-item label="选项 B">
                <el-input v-model="manualForm.options.B" />
              </el-form-item>
              <el-form-item label="选项 C">
                <el-input v-model="manualForm.options.C" />
              </el-form-item>
              <el-form-item label="选项 D">
                <el-input v-model="manualForm.options.D" />
              </el-form-item>
            </div>

            <el-form-item label="正确答案">
              <el-input v-model="manualForm.answer" placeholder="输入正确答案" />
            </el-form-item>

            <el-form-item label="知识点">
              <el-select
                v-model="manualForm.knowledge_points"
                multiple
                filterable
                allow-create
                placeholder="选择或输入知识点"
                style="width: 100%"
              >
                <el-option
                  v-for="point in knowledgePointOptions"
                  :key="point"
                  :label="point"
                  :value="point"
                />
              </el-select>
            </el-form-item>

            <el-form-item label="难度">
              <el-rate v-model="manualForm.difficulty" :max="5" />
            </el-form-item>

            <el-form-item label="解析">
              <el-input
                v-model="manualForm.analysis"
                type="textarea"
                :rows="3"
                placeholder="题目解析（可选）"
              />
            </el-form-item>

            <el-form-item>
              <el-button @click="resetManualForm">重置</el-button>
              <el-button
                @click="submitManualQuestion"
                type="primary"
                :loading="submitting"
              >
                保存题目
              </el-button>
            </el-form-item>
          </el-form>
        </div>
      </el-tab-pane>

      <!-- Tab 3: 已保存题库 -->
      <el-tab-pane label="已保存题库" name="saved">
        <div class="tab-content">
          <div v-if="savedQuestions.length === 0" class="empty-state">
            <div class="empty-icon">📚</div>
            <h4>暂无已保存题目</h4>
            <p>提取或手动添加题目后即可在此查看</p>
          </div>

          <div v-else class="saved-list">
            <div
              v-for="(question, index) in savedQuestions"
              :key="question.id"
              class="saved-item"
              @click="viewQuestion(question)"
            >
              <div class="saved-number">{{ index + 1 }}</div>
              <div class="saved-info">
                <div class="saved-title">{{ getTruncatedText(question.question, 50) }}</div>
                <div class="saved-tags">
                  <el-tag size="small" :type="getTypeColor(question.type)">
                    {{ question.type }}
                  </el-tag>
                  <el-tag
                    v-for="point in question.knowledge_points.slice(0, 2)"
                    :key="point"
                    size="small"
                    type="info"
                  >
                    {{ point }}
                  </el-tag>
                </div>
              </div>
              <div class="saved-actions">
                <el-button @click.stop="editQuestion(question)" size="small" icon="Edit" />
                <el-button
                  @click.stop="deleteQuestion(question)"
                  size="small"
                  icon="Delete"
                  type="danger"
                />
              </div>
            </div>
          </div>
        </div>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script setup>
import { ref, reactive, computed } from 'vue'
import { Check, Edit, Delete, Warning } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'

const props = defineProps({
  autoQuestions: {
    type: Array,
    default: () => []
  },
  savedQuestions: {
    type: Array,
    default: () => []
  }
})

const emit = defineEmits([
  'save-question',
  'edit-question',
  'delete-question',
  'reparse-question',
  'view-question'
])

const activeTab = ref('auto')
const submitting = ref(false)

const manualForm = reactive({
  type: 'choice',
  question: '',
  options: { A: '', B: '', C: '', D: '' },
  answer: '',
  knowledge_points: [],
  difficulty: 3,
  analysis: ''
})

const knowledgePointOptions = ref([
  '函数图像', '二次函数', '一元二次方程', '几何证明', '三角形',
  '化学方程式', '酸碱反应', '氧化还原', '有机化合物',
  '牛顿定律', '电路分析', '光学', '热力学'
])

const extractedCount = computed(() => {
  return props.autoQuestions.length + props.savedQuestions.length
})

const getTypeColor = (type) => {
  const colors = {
    choice: 'primary',
    fill_blank: 'success',
    calculation: 'warning',
    essay: 'info'
  }
  return colors[type] || 'info'
}

const getDifficultyLabel = (difficulty) => {
  const labels = ['简单', '较易', '中等', '较难', '困难']
  return labels[difficulty - 1] || '中等'
}

const formatQuestionText = (text) => {
  // 简单的文本格式化，实际可以集成 MathJax
  return text.replace(/\n/g, '<br>')
}

const getTruncatedText = (text, maxLength) => {
  if (text.length <= maxLength) return text
  return text.substring(0, maxLength) + '...'
}

const saveQuestion = (question) => {
  emit('save-question', question)
}

const editQuestion = (question) => {
  emit('edit-question', question)
}

const deleteQuestion = (question) => {
  emit('delete-question', question)
}

const reparse = (question) => {
  emit('reparse-question', question)
}

const viewQuestion = (question) => {
  emit('view-question', question)
}

const submitManualQuestion = () => {
  if (!manualForm.question || !manualForm.answer) {
    ElMessage.error('请填写题目内容和正确答案')
    return
  }

  submitting.value = true
  emit('save-question', { ...manualForm })

  setTimeout(() => {
    submitting.value = false
    resetManualForm()
    ElMessage.success('题目已保存')
  }, 500)
}

const resetManualForm = () => {
  Object.assign(manualForm, {
    type: 'choice',
    question: '',
    options: { A: '', B: '', C: '', D: '' },
    answer: '',
    knowledge_points: [],
    difficulty: 3,
    analysis: ''
  })
}
</script>

<style scoped>
.question-extraction-panel {
  height: 100%;
  display: flex;
  flex-direction: column;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.panel-title {
  color: white;
  margin: 0;
  font-size: 1.2rem;
  font-weight: 600;
}

.extraction-tabs {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

:deep(.el-tabs__header) {
  background: rgba(255, 255, 255, 0.03);
  padding: 0 20px;
  margin: 0;
}

:deep(.el-tabs__nav-wrap::after) {
  background: rgba(255, 255, 255, 0.1);
}

:deep(.el-tabs__item) {
  color: rgba(255, 255, 255, 0.7);
  font-weight: 500;
}

:deep(.el-tabs__item.is-active) {
  color: #58C5A5;
}

:deep(.el-tabs__active-bar) {
  background: #58C5A5;
}

:deep(.el-tabs__content) {
  flex: 1;
  overflow: auto;
  padding: 0;
}

.tab-content {
  padding: 20px;
  height: 100%;
  overflow: auto;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: rgba(255, 255, 255, 0.8);
}

.empty-icon {
  font-size: 4rem;
  margin-bottom: 20px;
}

.empty-state h4 {
  color: white;
  margin: 0 0 10px;
  font-size: 1.3rem;
}

.empty-state p {
  color: rgba(184, 212, 227, 0.8);
  margin: 0 0 25px;
}

.feature-tips {
  display: flex;
  flex-direction: column;
  gap: 12px;
  align-items: flex-start;
  max-width: 300px;
  margin: 0 auto;
}

.tip-item {
  display: flex;
  align-items: center;
  gap: 10px;
  color: rgba(184, 212, 227, 0.9);
}

.tip-icon {
  color: #58C5A5;
  font-size: 1.2rem;
}

.questions-list {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.question-card {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  padding: 20px;
  transition: all 0.3s ease;
}

.question-card:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateY(-2px);
}

.question-card.low-confidence {
  border-color: rgba(255, 193, 7, 0.5);
}

.question-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.question-number {
  background: linear-gradient(135deg, #6AB0E7, #4FC3F7);
  color: white;
  padding: 6px 15px;
  border-radius: 8px;
  font-weight: 600;
}

.question-meta {
  display: flex;
  gap: 8px;
}

.question-content {
  margin-bottom: 15px;
}

.question-stem {
  color: white;
  font-size: 1.05rem;
  line-height: 1.7;
  margin-bottom: 15px;
}

.question-options {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.option-item {
  display: flex;
  gap: 10px;
  padding: 10px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
}

.option-label {
  color: #6AB0E7;
  font-weight: 600;
  min-width: 25px;
}

.option-text {
  color: rgba(255, 255, 255, 0.9);
  flex: 1;
}

.question-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 15px;
  padding-top: 15px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.knowledge-points {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  flex: 1;
}

.knowledge-tag {
  background: rgba(106, 176, 231, 0.2);
  border-color: rgba(106, 176, 231, 0.4);
  color: #B8D4E3;
}

.question-actions {
  display: flex;
  gap: 8px;
}

.ai-warning {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 15px;
  padding: 12px;
  background: rgba(255, 193, 7, 0.1);
  border: 1px solid rgba(255, 193, 7, 0.3);
  border-radius: 8px;
  color: #FFC107;
  font-size: 0.9rem;
}

.reparse-btn {
  color: #58C5A5;
  font-weight: 600;
}

.manual-form {
  max-width: 600px;
}

:deep(.manual-form .el-form-item__label) {
  color: rgba(184, 212, 227, 0.9);
}

.saved-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.saved-item {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.saved-item:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateX(5px);
}

.saved-number {
  background: linear-gradient(135deg, #667eea, #764ba2);
  color: white;
  width: 35px;
  height: 35px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: bold;
  flex-shrink: 0;
}

.saved-info {
  flex: 1;
}

.saved-title {
  color: white;
  font-size: 1rem;
  margin-bottom: 8px;
}

.saved-tags {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.saved-actions {
  display: flex;
  gap: 8px;
}
</style>
