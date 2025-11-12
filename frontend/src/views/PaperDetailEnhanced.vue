<template>
  <div class="gradient-bg">
    <div class="paper-detail-enhanced">
      <!-- 顶部导航和操作栏 -->
      <div class="top-header">
        <div class="nav-section">
          <el-button @click="goBack" icon="ArrowLeft" text class="back-btn">返回</el-button>
          <span class="separator">/</span>
          <h1 class="paper-title">{{ paper?.title || '加载中...' }}</h1>
        </div>
        <div class="action-bar" v-if="paper">
          <el-button @click="viewPaper" icon="View" class="action-btn primary-gradient">
            查看原卷
          </el-button>
          <el-button @click="aiAnalysis" icon="MagicStick" class="action-btn ai-gradient">
            AI 分析报告
          </el-button>
          <el-button @click="downloadPaper" icon="Download" class="action-btn secondary">
            下载试卷
          </el-button>
          <el-button @click="generateMistakeBook" icon="DocumentAdd" class="action-btn secondary">
            生成错题集
          </el-button>
        </div>
      </div>

      <!-- 主要内容区域 - 左右分栏布局 -->
      <div class="main-layout" v-loading="loading">
        <!-- 左侧栏：试卷信息 + 统计图表 -->
        <div class="left-sidebar">
          <!-- 试卷基本信息卡片 -->
          <div class="info-card glass-card">
            <div class="card-header">
              <h3 class="card-title">试卷信息</h3>
              <el-tag :type="getSubjectTagType(paper?.subject)" class="subject-tag">
                {{ getSubjectName(paper?.subject) }}
              </el-tag>
            </div>
            <div class="paper-info">
              <div class="info-row">
                <span class="info-label">年级</span>
                <span class="info-value">{{ getGradeLabel(paper?.grade) }}</span>
              </div>
              <div class="info-row">
                <span class="info-label">考试类型</span>
                <span class="info-value">{{ getExamTypeLabel(paper?.exam_type) }}</span>
              </div>
              <div class="info-row">
                <span class="info-label">考试日期</span>
                <span class="info-value">{{ formatDate(paper?.exam_date) }}</span>
              </div>
              <div class="info-row score-row">
                <span class="info-label">得分情况</span>
                <div class="score-display">
                  <span class="score-current">{{ paper?.achieved_score || '--' }}</span>
                  <span class="score-separator">/</span>
                  <span class="score-total">{{ paper?.total_score || '--' }}</span>
                </div>
              </div>
              <div class="info-row">
                <span class="info-label">得分率</span>
                <div class="accuracy-bar">
                  <div class="accuracy-fill" :style="{ width: getScoreRate() + '%' }"></div>
                  <span class="accuracy-text">{{ getScoreRate() }}%</span>
                </div>
              </div>
            </div>
            <div v-if="paper?.tags?.length" class="paper-tags">
              <el-tag v-for="tag in paper.tags" :key="tag" size="small" class="tag-item">{{ tag }}</el-tag>
            </div>
          </div>

          <!-- 错题统计图表卡片 -->
          <div class="stats-card glass-card">
            <div class="card-header">
              <h3 class="card-title">错题统计</h3>
            </div>

            <!-- 圆环图 -->
            <div class="chart-section">
              <div ref="donutChartRef" class="donut-chart"></div>
            </div>

            <!-- 统计数据 -->
            <div class="stats-grid">
              <div class="stat-item">
                <div class="stat-icon">📝</div>
                <div class="stat-content">
                  <div class="stat-number">{{ mistakeStats.total }}</div>
                  <div class="stat-label">总错题</div>
                </div>
              </div>
              <div class="stat-item">
                <div class="stat-icon">⏰</div>
                <div class="stat-content">
                  <div class="stat-number">{{ mistakeStats.due_today }}</div>
                  <div class="stat-label">今日复习</div>
                </div>
              </div>
              <div class="stat-item">
                <div class="stat-icon">✅</div>
                <div class="stat-content">
                  <div class="stat-number">{{ mistakeStats.mastered }}</div>
                  <div class="stat-label">已掌握</div>
                </div>
              </div>
              <div class="stat-item">
                <div class="stat-icon">🎯</div>
                <div class="stat-content">
                  <div class="stat-number">{{ Math.round(mistakeStats.accuracy) }}%</div>
                  <div class="stat-label">复习准确率</div>
                </div>
              </div>
            </div>
          </div>

          <!-- 平均分对比图 -->
          <div class="comparison-card glass-card">
            <div class="card-header">
              <h3 class="card-title">成绩对比</h3>
            </div>
            <div class="chart-section">
              <div ref="comparisonChartRef" class="comparison-chart"></div>
            </div>
          </div>

          <!-- 复习计划进度 -->
          <div class="review-plan-card glass-card">
            <div class="card-header">
              <h3 class="card-title">复习计划</h3>
            </div>
            <div class="plan-content">
              <div class="plan-stats">
                <div class="plan-stat-item">
                  <span class="plan-label">计划任务</span>
                  <span class="plan-value">{{ reviewPlan.total }}</span>
                </div>
                <div class="plan-stat-item">
                  <span class="plan-label">已完成</span>
                  <span class="plan-value completed">{{ reviewPlan.completed }}</span>
                </div>
              </div>
              <div class="plan-progress">
                <div class="progress-bar">
                  <div class="progress-fill" :style="{ width: getReviewProgress() + '%' }"></div>
                </div>
                <span class="progress-text">{{ getReviewProgress() }}%</span>
              </div>
            </div>
          </div>

          <!-- 快速操作 -->
          <div class="quick-actions glass-card">
            <el-button @click="reviewAllMistakes" type="primary" class="review-all-btn" icon="Reading">
              开始全部复习
            </el-button>
            <el-button @click="showExtractDialog = true" class="extract-btn" icon="Plus">
              添加错题
            </el-button>
          </div>
        </div>

        <!-- 右侧栏：错题列表 -->
        <div class="right-content">
          <div class="mistakes-container glass-card">
            <div class="mistakes-header">
              <h3 class="mistakes-title">错题列表</h3>
              <div class="view-controls">
                <el-select v-model="filterBy" placeholder="筛选方式" size="small" class="filter-select">
                  <el-option label="全部错题" value="all" />
                  <el-option label="今日复习" value="due" />
                  <el-option label="已掌握" value="mastered" />
                  <el-option label="未复习" value="not_reviewed" />
                  <el-option label="按章节" value="chapter" />
                  <el-option label="按难度" value="difficulty" />
                </el-select>
                <el-button @click="toggleCollapsed" icon="Expand" text class="collapse-btn">
                  {{ collapsed ? '展开全部' : '折叠全部' }}
                </el-button>
              </div>
            </div>

            <!-- 空状态 -->
            <div v-if="filteredMistakes.length === 0" class="empty-state">
              <div class="empty-illustration">
                <div class="character">📚</div>
                <div class="floating-books">
                  <span class="book book1">📘</span>
                  <span class="book book2">📗</span>
                  <span class="book book3">📙</span>
                </div>
              </div>
              <h4 class="empty-title">暂无错题记录</h4>
              <p class="empty-desc">开始提取错题，让学习更有针对性</p>
              <el-button @click="showExtractDialog = true" type="primary" class="empty-action">
                立即提取错题
              </el-button>
            </div>

            <!-- 错题列表 -->
            <div v-else class="mistakes-list">
              <div
                v-for="mistake in filteredMistakes"
                :key="mistake.id"
                class="mistake-item"
                :class="{ collapsed: mistake.collapsed }"
              >
                <div class="mistake-main" @click="viewMistake(mistake)">
                  <div class="mistake-left">
                    <div class="mistake-header">
                      <span class="question-number">题号 {{ mistake.question_number || '--' }}</span>
                      <span class="mistake-subject">{{ getSubjectName(mistake.subject) }}</span>
                      <span class="mistake-difficulty">
                        {{ '★'.repeat(mistake.difficulty || 1) }}
                      </span>
                    </div>

                    <div class="knowledge-points" v-if="mistake.knowledge_points?.length">
                      <el-tag
                        v-for="point in mistake.knowledge_points"
                        :key="point"
                        size="small"
                        type="info"
                        class="knowledge-tag"
                      >
                        {{ point }}
                      </el-tag>
                    </div>

                    <div class="mistake-reason">
                      <span class="reason-label">错因:</span>
                      <span class="reason-value">{{ getReasonLabel(mistake.reason_tag) }}</span>
                    </div>
                  </div>

                  <div class="mistake-right">
                    <div class="review-info">
                      <span class="review-level">级别 {{ mistake.review_level || 1 }}</span>
                      <span class="next-review" :class="getReviewStatusClass(mistake.next_review_date)">
                        {{ getReviewStatus(mistake.next_review_date) }}
                      </span>
                    </div>
                    <el-button @click.stop="toggleMistakeCollapse(mistake)" icon="Expand" text />
                  </div>
                </div>

                <!-- 折叠内容 -->
                <div class="mistake-details" v-if="!mistake.collapsed">
                  <div class="detail-row">
                    <span class="detail-label">正确答案:</span>
                    <span class="detail-value answer">{{ mistake.answer || '暂无' }}</span>
                  </div>
                  <div class="detail-row">
                    <span class="detail-label">题目解析:</span>
                    <span class="detail-value analysis">{{ mistake.analysis || '暂无' }}</span>
                  </div>
                  <div class="detail-row" v-if="mistake.notes">
                    <span class="detail-label">备注:</span>
                    <span class="detail-value notes">{{ mistake.notes }}</span>
                  </div>
                  <div class="detail-actions">
                    <el-button @click="practiceMistake(mistake)" size="small" type="primary" icon="EditPen">
                      立即练习
                    </el-button>
                    <el-button @click="editMistake(mistake)" size="small" icon="Edit">
                      编辑
                    </el-button>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- AI 分析卡片 -->
          <div class="ai-analysis-card glass-card">
            <div class="card-header">
              <h3 class="card-title">AI 智能分析</h3>
              <el-tag type="success" size="small">AI</el-tag>
            </div>

            <!-- 知识点掌握雷达图 -->
            <div class="chart-section">
              <div ref="knowledgeRadarRef" class="knowledge-radar"></div>
            </div>

            <!-- AI 分析结论 -->
            <div class="ai-conclusions">
              <div class="conclusion-item">
                <div class="conclusion-icon trend-up">📈</div>
                <div class="conclusion-content">
                  <div class="conclusion-title">进步分析</div>
                  <div class="conclusion-text">逻辑推理能力提升 <span class="highlight-positive">+8%</span></div>
                </div>
              </div>
              <div class="conclusion-item">
                <div class="conclusion-icon trend-down">📉</div>
                <div class="conclusion-content">
                  <div class="conclusion-title">薄弱环节</div>
                  <div class="conclusion-text">函数题正确率下降 <span class="highlight-negative">-5%</span></div>
                </div>
              </div>
              <div class="conclusion-item">
                <div class="conclusion-icon suggestion">💡</div>
                <div class="conclusion-content">
                  <div class="conclusion-title">AI 建议</div>
                  <div class="conclusion-text">建议加强函数图像变换专题练习</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 提取错题对话框 -->
    <el-dialog v-model="showExtractDialog" title="提取错题" width="600px" class="extract-dialog">
      <div class="extract-form">
        <el-form :model="extractForm" label-width="100px">
          <el-form-item label="题号">
            <el-input-number v-model="extractForm.question_number" :min="1" />
          </el-form-item>

          <el-form-item label="知识点" required>
            <el-select
              v-model="extractForm.knowledge_points"
              multiple
              filterable
              allow-create
              placeholder="选择或输入知识点"
              style="width: 100%;"
            >
              <el-option
                v-for="point in knowledgePointOptions"
                :key="point"
                :label="point"
                :value="point"
              />
            </el-select>
          </el-form-item>

          <el-form-item label="错误原因" required>
            <el-select v-model="extractForm.reason_tag" placeholder="选择错误原因">
              <el-option label="概念理解错误" value="concept" />
              <el-option label="计算错误" value="calc" />
              <el-option label="粗心大意" value="careless" />
              <el-option label="记忆错误" value="memory" />
              <el-option label="解题步骤错误" value="steps" />
              <el-option label="题目理解错误" value="reading" />
            </el-select>
          </el-form-item>

          <el-form-item label="难度等级">
            <el-rate v-model="extractForm.difficulty" :max="5" />
          </el-form-item>

          <el-form-item label="正确答案">
            <el-input
              v-model="extractForm.answer"
              type="textarea"
              :rows="2"
              placeholder="输入正确答案"
            />
          </el-form-item>

          <el-form-item label="解析">
            <el-input
              v-model="extractForm.analysis"
              type="textarea"
              :rows="3"
              placeholder="输入题目解析"
            />
          </el-form-item>

          <el-form-item label="备注">
            <el-input
              v-model="extractForm.notes"
              type="textarea"
              :rows="2"
              placeholder="添加备注信息"
            />
          </el-form-item>
        </el-form>
      </div>

      <template #footer>
        <el-button @click="showExtractDialog = false">取消</el-button>
        <el-button type="primary" @click="submitExtract" :loading="extracting">
          提取错题
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed, nextTick } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox, ElNotification } from 'element-plus'
import { ArrowLeft, Download, DocumentAdd, Reading, View, MagicStick, Plus, Expand, EditPen, Edit } from '@element-plus/icons-vue'
import * as echarts from 'echarts'
import api from '../services/api'
import { buildFileUrl } from '../config'

const router = useRouter()
const route = useRoute()

const paperId = ref(route.params.id)
const paper = ref(null)
const mistakes = ref([])
const loading = ref(false)
const extracting = ref(false)
const showExtractDialog = ref(false)
const collapsed = ref(false)
const filterBy = ref('all')
const donutChartRef = ref(null)
const comparisonChartRef = ref(null)
const knowledgeRadarRef = ref(null)

// 复习计划数据
const reviewPlan = reactive({
  total: 0,
  completed: 0
})

const extractForm = reactive({
  question_number: 1,
  knowledge_points: [],
  reason_tag: '',
  difficulty: 3,
  answer: '',
  analysis: '',
  notes: ''
})

const mistakeStats = computed(() => {
  const total = mistakes.value.length
  const dueToday = mistakes.value.filter(m =>
    new Date(m.next_review_date) <= new Date()
  ).length
  const mastered = mistakes.value.filter(m => (m.review_level || 1) >= 5).length

  const accuracy = total > 0 ? (mastered / total) * 100 : 0

  return { total, due_today: dueToday, mastered, accuracy }
})

const filteredMistakes = computed(() => {
  let filtered = [...mistakes.value]

  switch (filterBy.value) {
    case 'due':
      filtered = filtered.filter(m => new Date(m.next_review_date) <= new Date())
      break
    case 'mastered':
      filtered = filtered.filter(m => (m.review_level || 1) >= 5)
      break
    case 'not_reviewed':
      filtered = filtered.filter(m => (m.review_level || 1) <= 1)
      break
    case 'chapter':
      // 按章节排序
      filtered.sort((a, b) => {
        const chapterA = a.knowledge_points?.[0] || ''
        const chapterB = b.knowledge_points?.[0] || ''
        return chapterA.localeCompare(chapterB)
      })
      break
    case 'difficulty':
      // 按难度排序
      filtered.sort((a, b) => (b.difficulty || 1) - (a.difficulty || 1))
      break
  }

  return filtered
})

const getReviewProgress = () => {
  if (reviewPlan.total === 0) return 0
  return Math.round((reviewPlan.completed / reviewPlan.total) * 100)
}

const knowledgePointOptions = ref([
  '函数图像', '二次函数', '一元二次方程', '几何证明', '三角形',
  '化学方程式', '酸碱反应', '氧化还原', '有机化合物', '元素周期表',
  '牛顿定律', '电路分析', '光学', '热力学', '波动',
  '语法', '词汇', '阅读理解', '写作', '听力'
])

const initDonutChart = () => {
  nextTick(() => {
    if (donutChartRef.value) {
      const chart = echarts.init(donutChartRef.value)
      const stats = mistakeStats.value

      const option = {
        series: [
          {
            name: '错题统计',
            type: 'pie',
            radius: ['60%', '80%'],
            center: ['50%', '50%'],
            data: [
              { value: stats.due_today, name: '今日复习', itemStyle: { color: '#FFA726' } },
              { value: stats.mastered, name: '已掌握', itemStyle: { color: '#66BB6A' } },
              { value: stats.total - stats.due_today - stats.mastered, name: '待复习', itemStyle: { color: '#78909C' } }
            ],
            emphasis: {
              itemStyle: {
                shadowBlur: 10,
                shadowOffsetX: 0,
                shadowColor: 'rgba(0, 0, 0, 0.5)'
              }
            },
            label: {
              show: false
            },
            labelLine: {
              show: false
            }
          }
        ],
        tooltip: {
          trigger: 'item',
          formatter: '{a} <br/>{b}: {c} ({d}%)'
        }
      }

      chart.setOption(option)

      // 响应式
      window.addEventListener('resize', () => {
        chart.resize()
      })
    }
  })
}

const initComparisonChart = () => {
  nextTick(() => {
    if (comparisonChartRef.value) {
      const chart = echarts.init(comparisonChartRef.value)

      const myScore = paper.value?.achieved_score || 0
      const totalScore = paper.value?.total_score || 100
      const classAvg = totalScore * 0.72  // 模拟班级平均分
      const schoolAvg = totalScore * 0.68  // 模拟学校平均分

      const option = {
        backgroundColor: 'transparent',
        grid: {
          left: '15%',
          right: '10%',
          top: '15%',
          bottom: '15%'
        },
        xAxis: {
          type: 'category',
          data: ['我的成绩', '班级平均', '学校平均'],
          axisLabel: {
            color: '#B8D4E3',
            fontSize: 12
          },
          axisLine: {
            lineStyle: { color: 'rgba(255, 255, 255, 0.1)' }
          }
        },
        yAxis: {
          type: 'value',
          max: totalScore,
          axisLabel: {
            color: '#B8D4E3',
            fontSize: 11
          },
          splitLine: {
            lineStyle: { color: 'rgba(255, 255, 255, 0.05)' }
          }
        },
        series: [
          {
            data: [
              {
                value: myScore,
                itemStyle: {
                  color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
                    { offset: 0, color: '#6AB0E7' },
                    { offset: 1, color: '#4FC3F7' }
                  ])
                }
              },
              {
                value: classAvg,
                itemStyle: { color: '#66BB6A' }
              },
              {
                value: schoolAvg,
                itemStyle: { color: '#78909C' }
              }
            ],
            type: 'bar',
            barWidth: '50%',
            label: {
              show: true,
              position: 'top',
              color: '#fff',
              fontSize: 12,
              formatter: '{c}'
            }
          }
        ],
        tooltip: {
          trigger: 'axis',
          axisPointer: { type: 'shadow' },
          backgroundColor: 'rgba(0, 0, 0, 0.8)',
          borderColor: 'rgba(106, 176, 231, 0.5)',
          textStyle: { color: '#fff' }
        }
      }

      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    }
  })
}

const initKnowledgeRadar = () => {
  nextTick(() => {
    if (knowledgeRadarRef.value) {
      const chart = echarts.init(knowledgeRadarRef.value)

      const option = {
        backgroundColor: 'transparent',
        radar: {
          indicator: [
            { name: '概念理解', max: 100 },
            { name: '计算能力', max: 100 },
            { name: '逻辑推理', max: 100 },
            { name: '解题技巧', max: 100 },
            { name: '知识记忆', max: 100 }
          ],
          shape: 'polygon',
          splitNumber: 4,
          name: {
            textStyle: {
              color: '#B8D4E3',
              fontSize: 12
            }
          },
          splitLine: {
            lineStyle: {
              color: 'rgba(255, 255, 255, 0.1)'
            }
          },
          splitArea: {
            show: true,
            areaStyle: {
              color: [
                'rgba(106, 176, 231, 0.05)',
                'rgba(106, 176, 231, 0.1)'
              ]
            }
          },
          axisLine: {
            lineStyle: {
              color: 'rgba(255, 255, 255, 0.1)'
            }
          }
        },
        series: [
          {
            type: 'radar',
            data: [
              {
                value: [85, 72, 90, 78, 82],
                name: '掌握程度',
                areaStyle: {
                  color: new echarts.graphic.RadialGradient(0.5, 0.5, 1, [
                    { offset: 0, color: 'rgba(106, 176, 231, 0.4)' },
                    { offset: 1, color: 'rgba(106, 176, 231, 0.1)' }
                  ])
                },
                lineStyle: {
                  color: '#6AB0E7',
                  width: 2
                },
                itemStyle: {
                  color: '#6AB0E7',
                  borderColor: '#fff',
                  borderWidth: 2
                }
              }
            ]
          }
        ],
        tooltip: {
          trigger: 'item',
          backgroundColor: 'rgba(0, 0, 0, 0.8)',
          borderColor: 'rgba(106, 176, 231, 0.5)',
          textStyle: { color: '#fff' }
        }
      }

      chart.setOption(option)
      window.addEventListener('resize', () => chart.resize())
    }
  })
}

const fetchPaper = async () => {
  loading.value = true
  try {
    const response = await api.get(`/papers/${paperId.value}`)
    paper.value = response.data
  } catch (error) {
    ElMessage.error('获取试卷详情失败')
  } finally {
    loading.value = false
  }
}

const fetchMistakes = async () => {
  try {
    const response = await api.get('/mistakes', {
      params: { paper_id: paperId.value }
    })
    mistakes.value = response.data.map(mistake => ({
      ...mistake,
      collapsed: false
    }))

    // 计算复习计划
    reviewPlan.total = mistakes.value.length
    reviewPlan.completed = mistakes.value.filter(m => (m.review_level || 1) >= 5).length

    // 延迟初始化所有图表
    setTimeout(() => {
      initDonutChart()
      initComparisonChart()
      initKnowledgeRadar()
    }, 100)
  } catch (error) {
    ElMessage.error('获取错题列表失败')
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

const getSubjectTagType = (subject) => {
  const types = {
    math: 'primary',
    chemistry: 'success',
    physics: 'warning',
    english: 'info'
  }
  return types[subject] || 'info'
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

const formatDate = (dateStr) => {
  return new Date(dateStr).toLocaleDateString('zh-CN')
}

const getScoreRate = () => {
  if (!paper.value?.achieved_score || !paper.value?.total_score) return 0
  return Math.round((paper.value.achieved_score / paper.value.total_score) * 100)
}

const getReviewStatus = (nextReviewDate) => {
  const now = new Date()
  const reviewDate = new Date(nextReviewDate)
  const diffDays = Math.ceil((reviewDate - now) / (1000 * 60 * 60 * 24))

  if (diffDays < 0) return `逾期${Math.abs(diffDays)}天`
  if (diffDays === 0) return '今日复习'
  return `${diffDays}天后`
}

const getReviewStatusClass = (nextReviewDate) => {
  const now = new Date()
  const reviewDate = new Date(nextReviewDate)
  const diffDays = Math.ceil((reviewDate - now) / (1000 * 60 * 60 * 24))

  if (diffDays < 0) return 'overdue'
  if (diffDays === 0) return 'due-today'
  return 'upcoming'
}

const toggleCollapsed = () => {
  collapsed.value = !collapsed.value
  mistakes.value.forEach(mistake => {
    mistake.collapsed = collapsed.value
  })
}

const toggleMistakeCollapse = (mistake) => {
  mistake.collapsed = !mistake.collapsed
}

const goBack = () => {
  router.go(-1)
}

const downloadPaper = () => {
  const url = buildFileUrl(`papers/${paperId.value}/file`)
  window.open(url, '_blank')
}

const viewPaper = () => {
  router.push(`/papers/${paperId.value}/view`)
}

const viewMistake = (mistake) => {
  router.push(`/mistakes/${mistake.id}`)
}

const practiceMistake = (mistake) => {
  router.push(`/review?mistake_id=${mistake.id}`)
}

const editMistake = (mistake) => {
  // 编辑错题逻辑
  ElMessage.info('编辑功能开发中')
}

const reviewAllMistakes = () => {
  if (mistakes.value.length === 0) {
    ElMessage.warning('暂无错题可复习')
    return
  }
  router.push(`/review?paper_id=${paperId.value}`)
}

const generateMistakeBook = () => {
  if (mistakes.value.length === 0) {
    ElMessage.warning('暂无错题可生成错题册')
    return
  }
  // 生成错题册逻辑
  ElMessage.info('错题册生成功能开发中')
}

const aiAnalysis = () => {
  // AI分析逻辑
  ElMessage.info('AI解析功能开发中')
}

const submitExtract = async () => {
  if (!extractForm.knowledge_points.length || !extractForm.reason_tag) {
    ElMessage.error('请填写必填项')
    return
  }

  extracting.value = true
  try {
    await api.post('/mistakes', {
      paper_id: parseInt(paperId.value),
      question_number: extractForm.question_number,
      subject: paper.value.subject,
      knowledge_points: extractForm.knowledge_points,
      reason_tag: extractForm.reason_tag,
      difficulty: extractForm.difficulty,
      answer: extractForm.answer,
      analysis: extractForm.analysis,
      notes: extractForm.notes
    })

    ElMessage.success('错题提取成功')
    showExtractDialog.value = false

    // 重置表单
    Object.assign(extractForm, {
      question_number: 1,
      knowledge_points: [],
      reason_tag: '',
      difficulty: 3,
      answer: '',
      analysis: '',
      notes: ''
    })

    // 刷新错题列表和图表
    await fetchMistakes()
  } catch (error) {
    ElMessage.error('提取失败：' + (error.response?.data?.detail || error.message))
  } finally {
    extracting.value = false
  }
}

onMounted(() => {
  fetchPaper()
  fetchMistakes()
})
</script>

<style scoped>
.gradient-bg {
  background: linear-gradient(135deg, #2E3340 0%, #3B4252 40%, #485D5B 80%, #3A4750 100%);
  min-height: 100vh;
  position: relative;
  overflow-x: hidden;
}

.gradient-bg::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(106, 176, 231, 0.1) 0%, transparent 50%);
  animation: rotate 30s linear infinite;
}

@keyframes rotate {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.paper-detail-enhanced {
  position: relative;
  z-index: 1;
  min-height: 100vh;
  padding: 20px;
}

/* 顶部操作栏 */
.top-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
  padding: 20px 30px;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.nav-section {
  display: flex;
  align-items: center;
  gap: 15px;
}

.back-btn {
  color: #B8D4E3;
  font-weight: 600;
}

.back-btn:hover {
  color: #fff;
}

.separator {
  color: rgba(184, 212, 227, 0.5);
}

.paper-title {
  color: white;
  margin: 0;
  font-size: 1.5rem;
  font-weight: 600;
}

.action-bar {
  display: flex;
  gap: 12px;
}

.action-btn {
  border-radius: 10px;
  font-weight: 600;
  padding: 10px 24px;
  border: none;
  transition: all 0.3s ease;
}

.action-btn.primary-gradient {
  background: linear-gradient(135deg, #6AB0E7 0%, #4FC3F7 100%);
  color: white;
  box-shadow: 0 4px 15px rgba(106, 176, 231, 0.3);
}

.action-btn.primary-gradient:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(106, 176, 231, 0.5);
}

.action-btn.ai-gradient {
  background: linear-gradient(135deg, #9C27B0 0%, #E040FB 100%);
  color: white;
  box-shadow: 0 4px 15px rgba(156, 39, 176, 0.3);
}

.action-btn.ai-gradient:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(156, 39, 176, 0.5);
}

.action-btn.secondary {
  background: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.2);
  color: white;
}

.action-btn.secondary:hover {
  background: rgba(255, 255, 255, 0.15);
  border-color: rgba(255, 255, 255, 0.3);
  transform: translateY(-2px);
}

/* 主布局 */
.main-layout {
  display: grid;
  grid-template-columns: 400px 1fr;
  gap: 30px;
  max-width: 1400px;
  margin: 0 auto;
}

/* 左侧栏 */
.left-sidebar {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.glass-card {
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 25px;
  transition: all 0.3s ease;
}

.glass-card:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateY(-2px);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.card-title {
  color: white;
  margin: 0;
  font-size: 1.2rem;
  font-weight: 600;
}

.subject-tag {
  background: rgba(106, 176, 231, 0.2);
  border-color: rgba(106, 176, 231, 0.4);
  color: #6AB0E7;
}

/* 试卷信息 */
.info-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
}

.info-row:last-child {
  border-bottom: none;
}

.info-label {
  color: rgba(184, 212, 227, 0.8);
  font-size: 0.9rem;
}

.info-value {
  color: white;
  font-weight: 500;
}

.score-row {
  background: rgba(106, 176, 231, 0.1);
  border-radius: 8px;
  padding: 15px;
  margin: 15px 0;
}

.score-display {
  display: flex;
  align-items: baseline;
  gap: 5px;
}

.score-current {
  color: #6AB0E7;
  font-size: 1.5rem;
  font-weight: bold;
}

.score-separator {
  color: rgba(184, 212, 227, 0.6);
}

.score-total {
  color: rgba(184, 212, 227, 0.9);
  font-weight: 500;
}

.accuracy-bar {
  position: relative;
  flex: 1;
  height: 8px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  overflow: hidden;
  margin-left: 15px;
}

.accuracy-fill {
  height: 100%;
  background: linear-gradient(90deg, #6AB0E7, #4FC3F7);
  border-radius: 4px;
  transition: width 0.6s ease;
}

.accuracy-text {
  position: absolute;
  top: -25px;
  right: 0;
  color: white;
  font-size: 0.8rem;
  font-weight: 500;
}

.paper-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 15px;
}

.tag-item {
  background: rgba(106, 176, 231, 0.15);
  border-color: rgba(106, 176, 231, 0.3);
  color: #B8D4E3;
}

/* 统计图表 */
.stats-card {
  flex: 1;
}

.chart-section {
  display: flex;
  justify-content: center;
  margin-bottom: 25px;
}

.donut-chart {
  width: 200px;
  height: 200px;
}

.stats-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 15px;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.03);
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.05);
}

.stat-icon {
  font-size: 1.5rem;
}

.stat-content {
  flex: 1;
}

.stat-number {
  font-size: 1.3rem;
  font-weight: bold;
  color: white;
  line-height: 1;
}

.stat-label {
  font-size: 0.8rem;
  color: rgba(184, 212, 227, 0.8);
  margin-top: 2px;
}

/* 成绩对比图 */
.comparison-card {
  flex: 1;
}

.comparison-chart {
  width: 100%;
  height: 220px;
}

/* 复习计划 */
.review-plan-card {
  flex: 1;
}

.plan-content {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.plan-stats {
  display: flex;
  justify-content: space-around;
  padding: 15px 0;
  background: rgba(255, 255, 255, 0.03);
  border-radius: 10px;
}

.plan-stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 5px;
}

.plan-label {
  color: rgba(184, 212, 227, 0.8);
  font-size: 0.85rem;
}

.plan-value {
  color: white;
  font-size: 1.5rem;
  font-weight: bold;
}

.plan-value.completed {
  color: #66BB6A;
}

.plan-progress {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.progress-bar {
  position: relative;
  height: 12px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 6px;
  overflow: hidden;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #6AB0E7, #4FC3F7);
  border-radius: 6px;
  transition: width 0.6s ease;
}

.progress-text {
  text-align: center;
  color: #6AB0E7;
  font-weight: 600;
  font-size: 0.9rem;
}

/* 快速操作 */
.quick-actions {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.review-all-btn {
  background: linear-gradient(135deg, #6AB0E7, #4FC3F7);
  border: none;
  border-radius: 10px;
  height: 45px;
  font-weight: 600;
  transition: all 0.3s ease;
}

.review-all-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(106, 176, 231, 0.4);
}

.extract-btn {
  background: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.2);
  color: white;
  border-radius: 10px;
  height: 45px;
  transition: all 0.3s ease;
}

.extract-btn:hover {
  background: rgba(255, 255, 255, 0.15);
  border-color: rgba(255, 255, 255, 0.3);
}

/* 右侧内容 */
.mistakes-container {
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 25px;
}

.mistakes-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 25px;
}

.mistakes-title {
  color: white;
  margin: 0;
  font-size: 1.2rem;
  font-weight: 600;
}

.view-controls {
  display: flex;
  gap: 12px;
  align-items: center;
}

.filter-select {
  width: 120px;
}

.collapse-btn {
  color: #B8D4E3;
}

.collapse-btn:hover {
  color: white;
}

/* 空状态 */
.empty-state {
  text-align: center;
  padding: 60px 20px;
}

.empty-illustration {
  position: relative;
  margin: 0 auto 30px;
  width: 120px;
  height: 120px;
}

.character {
  font-size: 4rem;
  position: relative;
  z-index: 2;
  animation: float 3s ease-in-out infinite;
}

.floating-books {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
}

.book {
  position: absolute;
  font-size: 1.5rem;
  animation: floatBook 2s ease-in-out infinite;
}

.book1 {
  top: -20px;
  right: -30px;
  animation-delay: 0s;
}

.book2 {
  bottom: -10px;
  right: -20px;
  animation-delay: 0.7s;
}

.book3 {
  top: 10px;
  left: -25px;
  animation-delay: 1.4s;
}

@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

@keyframes floatBook {
  0%, 100% { transform: translateY(0) rotate(0deg); }
  50% { transform: translateY(-8px) rotate(5deg); }
}

.empty-title {
  color: white;
  margin: 0 0 10px;
  font-size: 1.3rem;
  font-weight: 600;
}

.empty-desc {
  color: rgba(184, 212, 227, 0.8);
  margin: 0 0 25px;
  font-size: 0.9rem;
}

.empty-action {
  background: linear-gradient(135deg, #6AB0E7, #4FC3F7);
  border: none;
  border-radius: 10px;
  padding: 12px 30px;
  font-weight: 600;
}

/* 错题列表 */
.mistakes-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.mistake-item {
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  overflow: hidden;
  transition: all 0.3s ease;
}

.mistake-item:hover {
  background: rgba(255, 255, 255, 0.06);
  border-color: rgba(106, 176, 231, 0.3);
}

.mistake-main {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
  cursor: pointer;
}

.mistake-left {
  flex: 1;
}

.mistake-header {
  display: flex;
  gap: 15px;
  align-items: center;
  margin-bottom: 12px;
}

.question-number {
  background: rgba(106, 176, 231, 0.2);
  color: #6AB0E7;
  padding: 4px 10px;
  border-radius: 6px;
  font-size: 0.85rem;
  font-weight: 600;
}

.mistake-subject {
  color: #6AB0E7;
  font-weight: 600;
  font-size: 0.9rem;
}

.mistake-difficulty {
  color: #FFA726;
  font-size: 0.9rem;
}

.knowledge-points {
  margin-bottom: 10px;
}

.knowledge-tag {
  background: rgba(106, 176, 231, 0.15);
  border-color: rgba(106, 176, 231, 0.3);
  color: #B8D4E3;
  margin-right: 6px;
  margin-bottom: 4px;
}

.mistake-reason {
  display: flex;
  gap: 8px;
  font-size: 0.9rem;
}

.reason-label {
  color: rgba(184, 212, 227, 0.6);
}

.reason-value {
  color: rgba(255, 167, 38, 0.9);
  font-weight: 500;
}

.mistake-right {
  display: flex;
  flex-direction: column;
  gap: 8px;
  align-items: flex-end;
}

.review-info {
  text-align: right;
  font-size: 0.85rem;
}

.review-level {
  color: #B8D4E3;
  display: block;
  margin-bottom: 4px;
}

.next-review {
  font-weight: 600;
}

.next-review.overdue {
  color: #FF6B6B;
}

.next-review.due-today {
  color: #FFA726;
}

.next-review.upcoming {
  color: #66BB6A;
}

.mistake-details {
  border-top: 1px solid rgba(255, 255, 255, 0.1);
  background: rgba(0, 0, 0, 0.1);
  padding: 20px;
}

.detail-row {
  display: flex;
  gap: 10px;
  margin-bottom: 12px;
  align-items: flex-start;
}

.detail-label {
  color: rgba(184, 212, 227, 0.8);
  font-size: 0.9rem;
  min-width: 80px;
}

.detail-value {
  color: white;
  flex: 1;
  font-size: 0.9rem;
  line-height: 1.5;
}

.detail-value.answer {
  color: #66BB6A;
  font-weight: 500;
}

.detail-value.analysis {
  color: #B8D4E3;
}

.detail-value.notes {
  color: #FFA726;
}

.detail-actions {
  display: flex;
  gap: 10px;
  margin-top: 15px;
}

/* AI 分析卡片 */
.ai-analysis-card {
  margin-top: 20px;
  background: rgba(156, 39, 176, 0.08);
  border: 1px solid rgba(156, 39, 176, 0.2);
}

.ai-analysis-card .card-header {
  margin-bottom: 20px;
}

.knowledge-radar {
  width: 100%;
  height: 280px;
  margin-bottom: 20px;
}

.ai-conclusions {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.conclusion-item {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  transition: all 0.3s ease;
}

.conclusion-item:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateX(5px);
}

.conclusion-icon {
  font-size: 1.5rem;
  line-height: 1;
}

.conclusion-content {
  flex: 1;
}

.conclusion-title {
  color: #B8D4E3;
  font-size: 0.85rem;
  margin-bottom: 5px;
  font-weight: 600;
}

.conclusion-text {
  color: white;
  font-size: 0.95rem;
  line-height: 1.5;
}

.highlight-positive {
  color: #66BB6A;
  font-weight: bold;
  padding: 2px 6px;
  background: rgba(102, 187, 106, 0.2);
  border-radius: 4px;
}

.highlight-negative {
  color: #FF6B6B;
  font-weight: bold;
  padding: 2px 6px;
  background: rgba(255, 107, 107, 0.2);
  border-radius: 4px;
}

/* 提取对话框 */
.extract-dialog {
  border-radius: 16px;
}

:deep(.extract-dialog .el-dialog) {
  background: rgba(46, 51, 64, 0.95);
  backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
}

:deep(.extract-dialog .el-dialog__header) {
  color: white;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

:deep(.extract-dialog .el-form-item__label) {
  color: rgba(184, 212, 227, 0.9);
}

.extract-form {
  max-height: 60vh;
  overflow-y: auto;
}

/* 响应式设计 */
@media (max-width: 1200px) {
  .main-layout {
    grid-template-columns: 350px 1fr;
    gap: 20px;
  }
}

@media (max-width: 968px) {
  .main-layout {
    grid-template-columns: 1fr;
  }

  .left-sidebar {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
  }

  .quick-actions {
    grid-column: span 2;
    flex-direction: row;
  }

  .top-header {
    flex-direction: column;
    gap: 20px;
    align-items: flex-start;
  }

  .action-bar {
    width: 100%;
    flex-wrap: wrap;
  }
}

@media (max-width: 640px) {
  .paper-detail-enhanced {
    padding: 10px;
  }

  .top-header {
    padding: 15px;
  }

  .mistake-main {
    flex-direction: column;
    align-items: flex-start;
    gap: 15px;
  }

  .mistake-right {
    width: 100%;
    flex-direction: row;
    justify-content: space-between;
    align-items: center;
  }

  .left-sidebar {
    grid-template-columns: 1fr;
  }

  .quick-actions {
    grid-column: span 1;
    flex-direction: column;
  }

  .stats-grid {
    grid-template-columns: 1fr;
  }

  .action-bar {
    flex-direction: column;
    width: 100%;
  }

  .action-btn {
    width: 100%;
  }
}
</style>