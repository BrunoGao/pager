<template>
  <div class="gradient-bg">
    <div class="statistics-container">
      <!-- 导航栏 -->
      <el-header class="header glass-effect">
        <div class="header-content">
          <el-button @click="$router.back()" icon="ArrowLeft" circle />
          <h1>📈 学习统计</h1>
          <el-button @click="refreshData" icon="Refresh" circle />
        </div>
      </el-header>

      <!-- 主要内容 -->
      <el-main class="main-content">
        <!-- 统计卡片 -->
        <el-row :gutter="20" style="margin-bottom: 30px;">
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ stats.total_words }}</h3>
              <p>总词汇量</p>
              <div class="stats-icon">📚</div>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ stats.due_today }}</h3>
              <p>今日待复习</p>
              <div class="stats-icon">⏰</div>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ stats.completed_today }}</h3>
              <p>今日已完成</p>
              <div class="stats-icon">✅</div>
            </div>
          </el-col>
          <el-col :span="6">
            <div class="stats-card">
              <h3>{{ Math.round(stats.accuracy_rate) }}%</h3>
              <p>准确率</p>
              <div class="stats-icon">🎯</div>
            </div>
          </el-col>
        </el-row>

        <!-- 图表区域 -->
        <el-row :gutter="20" style="margin-bottom: 30px;">
          <el-col :span="12">
            <el-card class="glass-effect chart-card">
              <template #header>
                <h2>📊 学习进度趋势</h2>
              </template>
              <div class="chart-container">
                <canvas id="progress-chart" width="400" height="200"></canvas>
              </div>
            </el-card>
          </el-col>
          
          <el-col :span="12">
            <el-card class="glass-effect chart-card">
              <template #header>
                <h2>📅 未来7天复习预测</h2>
              </template>
              <div class="chart-container">
                <canvas id="forecast-chart" width="400" height="200"></canvas>
              </div>
            </el-card>
          </el-col>
        </el-row>

        <!-- 学习成就 -->
        <el-row :gutter="20" style="margin-bottom: 30px;">
          <el-col :span="8">
            <el-card class="glass-effect achievement-card">
              <template #header>
                <h3>🏆 学习成就</h3>
              </template>
              <div class="achievement-list">
                <div class="achievement-item" v-for="achievement in achievements" :key="achievement.id">
                  <div class="achievement-icon">{{ achievement.icon }}</div>
                  <div class="achievement-info">
                    <h4>{{ achievement.title }}</h4>
                    <p>{{ achievement.description }}</p>
                  </div>
                  <div class="achievement-status" :class="achievement.unlocked ? 'unlocked' : 'locked'">
                    {{ achievement.unlocked ? '✅' : '🔒' }}
                  </div>
                </div>
              </div>
            </el-card>
          </el-col>
          
          <el-col :span="8">
            <el-card class="glass-effect">
              <template #header>
                <h3>📈 学习分析</h3>
              </template>
              <div class="analysis-info">
                <div class="analysis-item">
                  <span class="label">连续学习天数</span>
                  <span class="value">{{ stats.streak_days }} 天</span>
                </div>
                <div class="analysis-item">
                  <span class="label">平均准确率</span>
                  <span class="value">{{ Math.round(stats.accuracy_rate) }}%</span>
                </div>
                <div class="analysis-item">
                  <span class="label">学习效率</span>
                  <span class="value">{{ efficiency }}</span>
                </div>
                <div class="analysis-item">
                  <span class="label">推荐复习时间</span>
                  <span class="value">{{ recommendedTime }}</span>
                </div>
              </div>
            </el-card>
          </el-col>
          
          <el-col :span="8">
            <el-card class="glass-effect">
              <template #header>
                <h3>📊 学习目标</h3>
              </template>
              <div class="goals-info">
                <div class="goal-item" v-for="goal in goals" :key="goal.id">
                  <h4>{{ goal.title }}</h4>
                  <el-progress 
                    :percentage="goal.progress" 
                    :color="goal.color"
                    :stroke-width="8"
                  />
                  <p>{{ goal.current }} / {{ goal.target }}</p>
                </div>
              </div>
            </el-card>
          </el-col>
        </el-row>

        <!-- 顽固词汇 -->
        <el-row>
          <el-col :span="24">
            <el-card class="glass-effect leech-card">
              <template #header>
                <div class="card-header">
                  <h2>🐛 顽固词汇分析</h2>
                  <el-button @click="reviewAllLeech" type="primary" v-if="leechWords.length > 0">
                    专项练习
                  </el-button>
                </div>
              </template>
              
              <div v-if="leechWords.length === 0" class="no-leech">
                <div class="success-icon">🎉</div>
                <h3>恭喜！暂无顽固词汇</h3>
                <p>您的学习状态很棒，继续保持！</p>
              </div>
              
              <div v-else>
                <el-table :data="leechWords" style="width: 100%">
                  <el-table-column prop="word" label="单词" width="150">
                    <template #default="scope">
                      <strong>{{ scope.row.word }}</strong>
                    </template>
                  </el-table-column>
                  <el-table-column prop="meaning" label="中文意思" width="200" />
                  <el-table-column prop="wrong_count" label="错误次数" width="120">
                    <template #default="scope">
                      <el-tag type="danger">{{ scope.row.wrong_count }}</el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column prop="streak_wrong" label="连续错误" width="120">
                    <template #default="scope">
                      <el-tag type="warning">{{ scope.row.streak_wrong }}</el-tag>
                    </template>
                  </el-table-column>
                  <el-table-column label="操作">
                    <template #default="scope">
                      <el-button @click="reviewWord(scope.row)" type="primary" size="small">
                        单独练习
                      </el-button>
                    </template>
                  </el-table-column>
                </el-table>
              </div>
            </el-card>
          </el-col>
        </el-row>
      </el-main>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import api from '../services/api'

const router = useRouter()

const stats = ref({
  total_words: 0,
  due_today: 0,
  completed_today: 0,
  accuracy_rate: 0,
  streak_days: 1
})

const leechWords = ref([])

const achievements = ref([
  {
    id: 1,
    icon: '🚀',
    title: '初学者',
    description: '完成第一次学习',
    unlocked: true
  },
  {
    id: 2,
    icon: '📚',
    title: '词汇达人',
    description: '学习100个单词',
    unlocked: false
  },
  {
    id: 3,
    icon: '🔥',
    title: '连续学习',
    description: '连续学习7天',
    unlocked: false
  },
  {
    id: 4,
    icon: '🎯',
    title: '精准射手',
    description: '准确率达到90%',
    unlocked: false
  }
])

const goals = ref([
  {
    id: 1,
    title: '每日学习目标',
    current: 15,
    target: 20,
    progress: 75,
    color: '#67c23a'
  },
  {
    id: 2,
    title: '月度词汇目标',
    current: 150,
    target: 500,
    progress: 30,
    color: '#409eff'
  },
  {
    id: 3,
    title: '准确率目标',
    current: 85,
    target: 90,
    progress: 94,
    color: '#e6a23c'
  }
])

const efficiency = computed(() => {
  if (stats.value.accuracy_rate >= 90) return '优秀'
  if (stats.value.accuracy_rate >= 80) return '良好'
  if (stats.value.accuracy_rate >= 70) return '一般'
  return '需要改进'
})

const recommendedTime = computed(() => {
  const hour = new Date().getHours()
  if (hour >= 6 && hour < 9) return '早晨黄金时间'
  if (hour >= 19 && hour < 22) return '晚间复习时间'
  return '建议早晨或晚间学习'
})

const fetchStats = async () => {
  try {
    const response = await api.get('/stats')
    stats.value = response.data
    
    // 更新成就状态
    achievements.value[1].unlocked = stats.value.total_words >= 100
    achievements.value[2].unlocked = stats.value.streak_days >= 7
    achievements.value[3].unlocked = stats.value.accuracy_rate >= 90
    
    // 更新目标进度
    goals.value[0].current = stats.value.completed_today
    goals.value[0].progress = Math.round((stats.value.completed_today / goals.value[0].target) * 100)
    goals.value[2].current = Math.round(stats.value.accuracy_rate)
    goals.value[2].progress = Math.round((stats.value.accuracy_rate / goals.value[2].target) * 100)
    
  } catch (error) {
    ElMessage.error('获取统计数据失败')
  }
}

const fetchLeechWords = async () => {
  try {
    const response = await api.get('/words/leech')
    leechWords.value = response.data
  } catch (error) {
    ElMessage.error('获取顽固词汇失败')
  }
}

const drawProgressChart = () => {
  const canvas = document.getElementById('progress-chart')
  if (!canvas) return
  
  const ctx = canvas.getContext('2d')
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  
  // 简单的进度图表
  const data = [65, 70, 75, 80, 85, 90, 88] // 模拟数据
  const width = canvas.width
  const height = canvas.height
  const margin = 40
  
  ctx.strokeStyle = '#4facfe'
  ctx.lineWidth = 3
  ctx.beginPath()
  
  data.forEach((value, index) => {
    const x = margin + (index * (width - 2 * margin)) / (data.length - 1)
    const y = height - margin - ((value - 50) / 50) * (height - 2 * margin)
    
    if (index === 0) {
      ctx.moveTo(x, y)
    } else {
      ctx.lineTo(x, y)
    }
  })
  
  ctx.stroke()
  
  // 添加标题
  ctx.fillStyle = '#333'
  ctx.font = 'bold 14px Arial'
  ctx.textAlign = 'center'
  ctx.fillText('最近7天准确率趋势', width / 2, 20)
}

const drawForecastChart = () => {
  const canvas = document.getElementById('forecast-chart')
  if (!canvas) return
  
  const ctx = canvas.getContext('2d')
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  
  // 未来7天复习预测
  const forecast = [25, 30, 15, 40, 20, 35, 28] // 模拟数据
  const width = canvas.width
  const height = canvas.height
  const margin = 40
  const barWidth = (width - 2 * margin) / forecast.length * 0.8
  const maxValue = Math.max(...forecast)
  
  forecast.forEach((value, index) => {
    const barHeight = (value / maxValue) * (height - 2 * margin)
    const x = margin + index * (width - 2 * margin) / forecast.length + (width - 2 * margin) / forecast.length * 0.1
    const y = height - margin - barHeight
    
    // 渐变色
    const gradient = ctx.createLinearGradient(0, y, 0, y + barHeight)
    gradient.addColorStop(0, '#4facfe')
    gradient.addColorStop(1, '#00f2fe')
    
    ctx.fillStyle = gradient
    ctx.fillRect(x, y, barWidth, barHeight)
    
    // 数值标签
    ctx.fillStyle = '#333'
    ctx.font = '12px Arial'
    ctx.textAlign = 'center'
    ctx.fillText(value.toString(), x + barWidth / 2, y - 5)
  })
  
  // 添加标题
  ctx.fillStyle = '#333'
  ctx.font = 'bold 14px Arial'
  ctx.textAlign = 'center'
  ctx.fillText('未来7天复习量预测', width / 2, 20)
}

const refreshData = async () => {
  await Promise.all([fetchStats(), fetchLeechWords()])
  ElMessage.success('数据已更新')
  
  // 重新绘制图表
  setTimeout(() => {
    drawProgressChart()
    drawForecastChart()
  }, 100)
}

const reviewWord = (word) => {
  router.push(`/learning?word=${word.id}`)
}

const reviewAllLeech = () => {
  router.push('/learning?mode=leech')
}

onMounted(() => {
  refreshData()
})
</script>

<style scoped>
.statistics-container {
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

.stats-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 25px;
  border-radius: 15px;
  text-align: center;
  box-shadow: 0 10px 25px rgba(0,0,0,0.1);
  position: relative;
  overflow: hidden;
}

.stats-card h3 {
  font-size: 2.5em;
  margin: 0 0 10px 0;
  font-weight: bold;
}

.stats-card p {
  margin: 0;
  opacity: 0.9;
  font-size: 1.1em;
}

.stats-icon {
  position: absolute;
  top: 15px;
  right: 15px;
  font-size: 2em;
  opacity: 0.3;
}

.chart-card {
  height: 300px;
}

.chart-container {
  height: 220px;
  display: flex;
  justify-content: center;
  align-items: center;
}

.achievement-card .achievement-list {
  max-height: 300px;
  overflow-y: auto;
}

.achievement-item {
  display: flex;
  align-items: center;
  padding: 15px 0;
  border-bottom: 1px solid rgba(255,255,255,0.1);
}

.achievement-item:last-child {
  border-bottom: none;
}

.achievement-icon {
  font-size: 2em;
  margin-right: 15px;
}

.achievement-info {
  flex: 1;
}

.achievement-info h4 {
  margin: 0 0 5px 0;
  color: white;
}

.achievement-info p {
  margin: 0;
  color: rgba(255,255,255,0.7);
  font-size: 0.9em;
}

.achievement-status {
  font-size: 1.5em;
}

.achievement-status.unlocked {
  color: #67c23a;
}

.achievement-status.locked {
  color: #909399;
}

.analysis-info, .goals-info {
  padding: 10px 0;
}

.analysis-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 0;
  color: white;
}

.analysis-item .label {
  opacity: 0.8;
}

.analysis-item .value {
  font-weight: bold;
  color: #00f2fe;
}

.goal-item {
  margin-bottom: 20px;
}

.goal-item h4 {
  margin: 0 0 10px 0;
  color: white;
}

.goal-item p {
  margin: 5px 0 0 0;
  color: rgba(255,255,255,0.7);
  font-size: 0.9em;
}

.leech-card {
  min-height: 300px;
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

.no-leech {
  text-align: center;
  padding: 50px 20px;
  color: white;
}

.success-icon {
  font-size: 4em;
  margin-bottom: 20px;
}

.no-leech h3 {
  margin: 0 0 10px 0;
  color: #67c23a;
}

.no-leech p {
  margin: 0;
  opacity: 0.8;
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

@media (max-width: 768px) {
  .header-content {
    flex-direction: column;
    gap: 10px;
  }
  
  .stats-card h3 {
    font-size: 2em;
  }
  
  .chart-card {
    height: 250px;
  }
  
  .chart-container {
    height: 170px;
  }
}
</style>