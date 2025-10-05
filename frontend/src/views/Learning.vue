<template>
  <div class="gradient-bg">
    <div class="learning-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <el-button @click="$router.back()" icon="ArrowLeft" circle />
          <h1>🎯 单词学习</h1>
          <div class="header-actions">
            <el-button @click="toggleDirection" icon="Refresh">
              {{ direction === 'en2zh' ? '英→中' : '中→英' }}
            </el-button>
            <el-button @click="speakWord" icon="VideoPlay" circle v-if="currentWord" />
          </div>
        </div>
      </el-header>

      <!-- 学习模式选择 -->
      <div class="mode-selector">
        <el-button-group>
          <el-button 
            :type="learningMode === 'flashcard' ? 'primary' : ''"
            @click="setLearningMode('flashcard')"
          >
            🃏 抽认卡
          </el-button>
          <el-button 
            :type="learningMode === 'typing' ? 'primary' : ''"
            @click="setLearningMode('typing')"
          >
            ⌨️ 输入
          </el-button>
          <el-button 
            :type="learningMode === 'choice' ? 'primary' : ''"
            @click="setLearningMode('choice')"
          >
            🎯 选择
          </el-button>
          <el-button 
            :type="learningMode === 'cloze' ? 'primary' : ''"
            @click="setLearningMode('cloze')"
          >
            📝 完形填空
          </el-button>
        </el-button-group>
      </div>

      <!-- 学习卡片 -->
      <div class="learning-content">
        <div v-if="!currentWord" class="learning-card">
          <div class="content">
            <div class="word-display">准备开始学习</div>
            <div class="meaning-display">点击开始按钮开始学习之旅</div>
            <el-button 
              type="primary" 
              size="large" 
              @click="startLearning"
              class="btn-gradient"
            >
              🚀 开始学习
            </el-button>
          </div>
        </div>

        <div v-else class="learning-card">
          <div class="content">
            <!-- 抽认卡模式 -->
            <div v-if="learningMode === 'flashcard'">
              <div class="word-display">{{ displayWord }}</div>
              <div class="meaning-display">{{ displayMeaning }}</div>
              <div class="example-display" v-if="currentWord.example">
                {{ currentWord.example }}
              </div>
              
              <!-- SM-2评分按钮 -->
              <div class="rating-buttons">
                <el-button 
                  v-for="(rating, index) in ratings" 
                  :key="index"
                  :type="getRatingType(index)"
                  @click="rateWord(index)"
                  size="large"
                  round
                >
                  {{ index }}
                </el-button>
              </div>
              <div class="rating-labels">
                <span v-for="(rating, index) in ratings" :key="index">
                  {{ rating }}
                </span>
              </div>
            </div>

            <!-- 输入模式 -->
            <div v-if="learningMode === 'typing'">
              <div class="word-display">{{ direction === 'en2zh' ? currentWord.word : currentWord.meaning }}</div>
              <div class="meaning-display">
                请输入{{ direction === 'en2zh' ? '中文意思' : '英文单词' }}：
              </div>
              <div class="example-display" v-if="currentWord.example">
                {{ currentWord.example }}
              </div>
              
              <div class="input-area">
                <el-input 
                  v-model="userInput"
                  size="large"
                  placeholder="请输入答案..."
                  @keyup.enter="checkAnswer"
                  ref="inputRef"
                />
                <el-button 
                  type="primary" 
                  size="large" 
                  @click="checkAnswer"
                  :disabled="!userInput.trim()"
                  style="margin-top: 15px;"
                >
                  检查答案
                </el-button>
              </div>

              <!-- 答案反馈 -->
              <div v-if="showResult" class="result-feedback">
                <div :class="['result-text', isCorrect ? 'correct' : 'incorrect']">
                  {{ isCorrect ? '✓ 正确！' : '✗ 错误！' }}
                </div>
                <div class="correct-answer" v-if="!isCorrect">
                  正确答案：{{ correctAnswer }}
                </div>
              </div>
            </div>

            <!-- 选择模式 -->
            <div v-if="learningMode === 'choice'">
              <div class="word-display">{{ direction === 'en2zh' ? currentWord.word : currentWord.meaning }}</div>
              <div class="meaning-display">
                请选择正确的{{ direction === 'en2zh' ? '中文意思' : '英文单词' }}：
              </div>
              
              <div class="choices">
                <el-button 
                  v-for="(choice, index) in choices" 
                  :key="index"
                  size="large"
                  @click="selectChoice(choice, index)"
                  :disabled="choiceSelected"
                  :type="getChoiceType(choice, index)"
                  style="margin: 5px; width: 45%;"
                >
                  {{ direction === 'en2zh' ? choice.meaning : choice.word }}
                </el-button>
              </div>
            </div>

            <!-- 完形填空模式 -->
            <div v-if="learningMode === 'cloze'">
              <div class="word-display">完形填空</div>
              <div class="meaning-display">{{ currentWord.meaning }}</div>
              <div class="cloze-sentence">{{ clozeText }}</div>
              
              <div class="input-area">
                <el-input 
                  v-model="userInput"
                  size="large"
                  placeholder="请填入空缺的单词..."
                  @keyup.enter="checkAnswer"
                  ref="inputRef"
                />
                <el-button 
                  type="primary" 
                  size="large" 
                  @click="checkAnswer"
                  :disabled="!userInput.trim()"
                  style="margin-top: 15px;"
                >
                  检查答案
                </el-button>
              </div>

              <!-- 答案反馈 -->
              <div v-if="showResult" class="result-feedback">
                <div :class="['result-text', isCorrect ? 'correct' : 'incorrect']">
                  {{ isCorrect ? '✓ 正确！' : '✗ 错误！' }}
                </div>
                <div class="correct-answer" v-if="!isCorrect">
                  正确答案：{{ currentWord.word }}
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 进度条 -->
        <div class="progress-area" v-if="sessionWords.length > 0">
          <el-progress 
            :percentage="sessionProgress" 
            :color="progressColor"
            :stroke-width="8"
          />
          <div class="progress-text">
            进度：{{ currentIndex }} / {{ sessionWords.length }}
          </div>
        </div>

        <!-- 控制按钮 -->
        <div class="controls">
          <el-button @click="nextWord" size="large" :disabled="!currentWord">
            ⏭️ 下一个
          </el-button>
          <el-button @click="skipWord" size="large" :disabled="!currentWord">
            ⏩ 跳过
          </el-button>
          <el-button @click="endSession" size="large" type="danger">
            🛑 结束学习
          </el-button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, nextTick, watch } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useWordStore } from '../stores/word'

const router = useRouter()
const route = useRoute()
const wordStore = useWordStore()

// 响应式数据
const currentWord = ref(null)
const sessionWords = ref([])
const currentIndex = ref(0)
const learningMode = ref('flashcard')
const direction = ref('en2zh')
const userInput = ref('')
const showResult = ref(false)
const isCorrect = ref(false)
const correctAnswer = ref('')
const choices = ref([])
const choiceSelected = ref(false)
const selectedChoiceIndex = ref(-1)
const clozeText = ref('')
const inputRef = ref()

const ratings = ['完全不记得', '有印象', '想起来了', '记得', '很容易', '太容易']

// 计算属性
const displayWord = computed(() => {
  if (!currentWord.value) return ''
  return direction.value === 'en2zh' ? currentWord.value.word : currentWord.value.meaning
})

const displayMeaning = computed(() => {
  if (!currentWord.value) return ''
  return direction.value === 'en2zh' ? currentWord.value.meaning : currentWord.value.word
})

const sessionProgress = computed(() => {
  if (sessionWords.value.length === 0) return 0
  return Math.round((currentIndex.value / sessionWords.value.length) * 100)
})

const progressColor = computed(() => {
  if (sessionProgress.value >= 80) return '#67c23a'
  if (sessionProgress.value >= 50) return '#e6a23c'
  return '#f56c6c'
})

// 方法
const startLearning = async () => {
  try {
    await wordStore.startNewSession()
    sessionWords.value = wordStore.sessionWords
    currentWord.value = wordStore.currentWord
    currentIndex.value = wordStore.currentIndex
    
    if (sessionWords.value.length === 0) {
      ElMessage.info('暂无需要学习的单词')
      return
    }
    
    ElMessage.success(`开始学习，共 ${sessionWords.value.length} 个单词`)
    displayCurrentWord()
  } catch (error) {
    ElMessage.error('获取学习单词失败')
  }
}

const setLearningMode = (mode) => {
  learningMode.value = mode
  wordStore.setLearningMode(mode)
  
  // 重置状态
  resetCurrentState()
  
  // 重新显示当前单词
  if (currentWord.value) {
    displayCurrentWord()
  }
}

const toggleDirection = () => {
  direction.value = direction.value === 'en2zh' ? 'zh2en' : 'en2zh'
  wordStore.toggleDirection()
  
  // 重置状态
  resetCurrentState()
  
  // 重新显示当前单词
  if (currentWord.value) {
    displayCurrentWord()
  }
}

const displayCurrentWord = () => {
  if (!currentWord.value) return
  
  resetCurrentState()
  
  switch (learningMode.value) {
    case 'choice':
      generateChoices()
      break
    case 'cloze':
      generateCloze()
      break
    case 'typing':
      nextTick(() => {
        if (inputRef.value) {
          inputRef.value.focus()
        }
      })
      break
  }
  
  // 自动发音
  if (direction.value === 'en2zh') {
    setTimeout(() => speakWord(), 500)
  }
}

const generateChoices = () => {
  if (!currentWord.value) return
  
  // 简单实现：随机选择其他单词作为干扰项
  const otherWords = sessionWords.value.filter(w => w.id !== currentWord.value.id)
  const distractors = otherWords.slice(0, 3)
  
  choices.value = [currentWord.value, ...distractors]
  
  // 随机打乱选项
  for (let i = choices.value.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [choices.value[i], choices.value[j]] = [choices.value[j], choices.value[i]]
  }
}

const generateCloze = () => {
  if (!currentWord.value || !currentWord.value.example) {
    // 如果没有例句，使用短语
    if (currentWord.value.phrases && currentWord.value.phrases.length > 0) {
      const phrase = currentWord.value.phrases[Math.floor(Math.random() * currentWord.value.phrases.length)]
      clozeText.value = phrase.replace(new RegExp(currentWord.value.word, 'i'), '____')
    } else {
      // 降级到输入模式
      learningMode.value = 'typing'
      displayCurrentWord()
      return
    }
  } else {
    clozeText.value = currentWord.value.example.replace(
      new RegExp(`\\b${currentWord.value.word}\\b`, 'i'), 
      '____'
    )
  }
  
  nextTick(() => {
    if (inputRef.value) {
      inputRef.value.focus()
    }
  })
}

const checkAnswer = () => {
  if (!userInput.value.trim()) return
  
  const input = userInput.value.trim().toLowerCase()
  let target = ''
  
  if (learningMode.value === 'typing') {
    target = direction.value === 'en2zh' ? currentWord.value.meaning : currentWord.value.word
  } else if (learningMode.value === 'cloze') {
    target = currentWord.value.word
  }
  
  correctAnswer.value = target
  isCorrect.value = isAnswerCorrect(input, target.toLowerCase())
  showResult.value = true
  
  // 提交学习结果
  const quality = isCorrect.value ? 4 : 1
  submitLearningResult(quality)
  
  // 2秒后自动下一题
  setTimeout(() => {
    nextWord()
  }, 2000)
}

const isAnswerCorrect = (input, target) => {
  // 完全匹配
  if (input === target) return true
  
  // 模糊匹配（简单实现）
  const similarity = calculateSimilarity(input, target)
  return similarity >= 0.8
}

const calculateSimilarity = (str1, str2) => {
  const len1 = str1.length
  const len2 = str2.length
  const maxLen = Math.max(len1, len2)
  
  if (maxLen === 0) return 1
  
  // 计算编辑距离
  const dp = Array(len1 + 1).fill().map(() => Array(len2 + 1).fill(0))
  
  for (let i = 0; i <= len1; i++) dp[i][0] = i
  for (let j = 0; j <= len2; j++) dp[0][j] = j
  
  for (let i = 1; i <= len1; i++) {
    for (let j = 1; j <= len2; j++) {
      const cost = str1[i - 1] === str2[j - 1] ? 0 : 1
      dp[i][j] = Math.min(
        dp[i - 1][j] + 1,
        dp[i][j - 1] + 1,
        dp[i - 1][j - 1] + cost
      )
    }
  }
  
  return 1 - dp[len1][len2] / maxLen
}

const selectChoice = (choice, index) => {
  if (choiceSelected.value) return
  
  choiceSelected.value = true
  selectedChoiceIndex.value = index
  
  const isCorrectChoice = choice.id === currentWord.value.id
  const quality = isCorrectChoice ? 4 : 1
  
  submitLearningResult(quality)
  
  // 1.5秒后自动下一题
  setTimeout(() => {
    nextWord()
  }, 1500)
}

const rateWord = (quality) => {
  submitLearningResult(quality)
  
  // 1秒后自动下一题
  setTimeout(() => {
    nextWord()
  }, 1000)
}

const submitLearningResult = async (quality) => {
  try {
    await wordStore.submitStudySession(currentWord.value.id, quality)
  } catch (error) {
    console.error('提交学习结果失败:', error)
  }
}

const nextWord = () => {
  if (currentIndex.value >= sessionWords.value.length) {
    endSession()
    return
  }
  
  currentWord.value = sessionWords.value[currentIndex.value]
  currentIndex.value++
  
  displayCurrentWord()
}

const skipWord = () => {
  // 跳过的单词评分为2
  submitLearningResult(2)
  nextWord()
}

const endSession = async () => {
  try {
    await ElMessageBox.confirm('确定要结束学习吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    
    ElMessage.success('学习完成！')
    router.push('/dashboard')
  } catch {
    // 取消操作
  }
}

const resetCurrentState = () => {
  userInput.value = ''
  showResult.value = false
  isCorrect.value = false
  correctAnswer.value = ''
  choiceSelected.value = false
  selectedChoiceIndex.value = -1
  choices.value = []
  clozeText.value = ''
}

const speakWord = () => {
  if (!currentWord.value) return
  
  const text = currentWord.value.word
  const utterance = new SpeechSynthesisUtterance(text)
  utterance.lang = 'en-US'
  utterance.rate = 1
  utterance.pitch = 1
  speechSynthesis.speak(utterance)
}

const getRatingType = (index) => {
  if (index <= 2) return 'danger'
  if (index <= 3) return 'warning'
  return 'success'
}

const getChoiceType = (choice, index) => {
  if (!choiceSelected.value) return ''
  
  if (choice.id === currentWord.value.id) return 'success'
  if (index === selectedChoiceIndex.value) return 'danger'
  return ''
}

// 监听学习模式变化
watch(learningMode, () => {
  if (currentWord.value) {
    displayCurrentWord()
  }
})

// 检查路由参数
onMounted(() => {
  const mode = route.query.mode
  if (mode === 'quick') {
    ElMessage.info('快速复习模式（3分钟）')
  } else if (mode === 'leech') {
    ElMessage.info('顽固词汇专练模式')
  }
})
</script>

<style scoped>
.learning-container {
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

.mode-selector {
  text-align: center;
  padding: 20px;
}

.learning-content {
  flex: 1;
  padding: 20px;
  max-width: 800px;
  margin: 0 auto;
  width: 100%;
}

.input-area {
  margin: 30px 0;
}

.input-area .el-input {
  max-width: 400px;
}

.choices {
  margin: 30px 0;
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 10px;
}

.rating-buttons {
  display: flex;
  gap: 10px;
  justify-content: center;
  margin: 30px 0 10px 0;
}

.rating-labels {
  display: flex;
  justify-content: center;
  gap: 22px;
  font-size: 0.8em;
  color: rgba(255, 255, 255, 0.7);
}

.result-feedback {
  margin: 20px 0;
}

.result-text {
  font-size: 1.5em;
  font-weight: bold;
  margin-bottom: 10px;
}

.result-text.correct {
  color: #67c23a;
}

.result-text.incorrect {
  color: #f56c6c;
}

.correct-answer {
  font-size: 1.2em;
  color: rgba(255, 255, 255, 0.9);
}

.cloze-sentence {
  font-size: 1.3em;
  line-height: 1.6;
  margin: 20px 0;
  padding: 20px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  color: white;
  font-style: italic;
}

.progress-area {
  margin: 30px 0;
  text-align: center;
}

.progress-text {
  margin-top: 10px;
  color: white;
  font-weight: 500;
}

.controls {
  display: flex;
  justify-content: center;
  gap: 15px;
  margin-top: 30px;
}

:deep(.el-input__wrapper) {
  background-color: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.3);
  border-radius: 8px;
}

:deep(.el-input__inner) {
  color: white;
  font-size: 1.2em;
  text-align: center;
}

:deep(.el-input__inner::placeholder) {
  color: rgba(255, 255, 255, 0.7);
}

:deep(.el-button-group .el-button) {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.3);
  color: white;
}

:deep(.el-button-group .el-button.el-button--primary) {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
  border-color: #4facfe;
}

@media (max-width: 768px) {
  .header-content {
    flex-direction: column;
    gap: 10px;
  }
  
  .word-display {
    font-size: 2em !important;
  }
  
  .rating-buttons {
    flex-wrap: wrap;
  }
  
  .choices {
    flex-direction: column;
    align-items: center;
  }
  
  .choices .el-button {
    width: 90% !important;
  }
  
  .controls {
    flex-direction: column;
    align-items: center;
  }
}
</style>