<template>
  <div class="ai-analysis-panel glass-card">
    <div class="panel-header">
      <h3 class="panel-title">🧠 AI 智能分析</h3>
      <el-tag type="success" size="small">AI</el-tag>
    </div>

    <div class="analysis-content">
      <!-- 题型分布 -->
      <div class="analysis-section">
        <h4 class="section-title">📊 题型分布</h4>
        <div ref="typeChartRef" class="chart-container"></div>
      </div>

      <!-- 知识点覆盖雷达图 -->
      <div class="analysis-section">
        <h4 class="section-title">🎯 知识点覆盖</h4>
        <div ref="knowledgeRadarRef" class="chart-container"></div>
      </div>

      <!-- 难度分布 -->
      <div class="analysis-section">
        <h4 class="section-title">⭐ 难度分布</h4>
        <div ref="difficultyChartRef" class="chart-container difficulty-chart"></div>
      </div>

      <!-- AI 建议 -->
      <div class="ai-suggestions">
        <h4 class="section-title">💡 AI 学习建议</h4>
        <div class="suggestions-list">
          <div
            v-for="(suggestion, index) in aiSuggestions"
            :key="index"
            class="suggestion-item"
          >
            <div class="suggestion-icon">{{ suggestion.icon }}</div>
            <div class="suggestion-content">
              <div class="suggestion-title">{{ suggestion.title }}</div>
              <div class="suggestion-text">{{ suggestion.text }}</div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, nextTick, watch } from 'vue'
import * as echarts from 'echarts'

const props = defineProps({
  questions: {
    type: Array,
    default: () => []
  }
})

const typeChartRef = ref(null)
const knowledgeRadarRef = ref(null)
const difficultyChartRef = ref(null)

let typeChart = null
let knowledgeChart = null
let difficultyChart = null

const aiSuggestions = ref([
  {
    icon: '📈',
    title: '知识点掌握情况',
    text: '本份试卷覆盖5个知识点，建议重点复习函数图像变换相关内容'
  },
  {
    icon: '⚠️',
    title: '难度分析',
    text: '中等难度题目占比60%，建议加强计算题练习提升准确率'
  },
  {
    icon: '🎯',
    title: '学习策略',
    text: '建议每日复习2-3道错题，巩固薄弱知识点，预计7天可完成本试卷复习'
  }
])

const initTypeChart = () => {
  nextTick(() => {
    if (!typeChartRef.value) return

    const typeDist = {}
    props.questions.forEach(q => {
      const type = q.type || q.question_type || '未分类'
      typeDist[type] = (typeDist[type] || 0) + 1
    })

    const data = Object.entries(typeDist).map(([name, value]) => ({
      name,
      value
    }))

    if (typeChart) {
      typeChart.dispose()
    }

    typeChart = echarts.init(typeChartRef.value)

    const option = {
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'item',
        formatter: '{b}: {c} 题 ({d}%)',
        backgroundColor: 'rgba(0, 0, 0, 0.8)',
        borderColor: 'rgba(106, 176, 231, 0.5)',
        textStyle: { color: '#fff' }
      },
      series: [
        {
          type: 'pie',
          radius: ['50%', '70%'],
          center: ['50%', '50%'],
          data,
          itemStyle: {
            borderRadius: 8,
            borderColor: 'rgba(255, 255, 255, 0.1)',
            borderWidth: 2
          },
          label: {
            show: true,
            color: '#fff',
            formatter: '{b}\n{c}题'
          },
          emphasis: {
            itemStyle: {
              shadowBlur: 10,
              shadowOffsetX: 0,
              shadowColor: 'rgba(0, 0, 0, 0.5)'
            }
          }
        }
      ],
      color: ['#6AB0E7', '#58C5A5', '#FFA726', '#9C27B0', '#66BB6A']
    }

    typeChart.setOption(option)
  })
}

const initKnowledgeRadar = () => {
  nextTick(() => {
    if (!knowledgeRadarRef.value) return

    // 统计知识点分布
    const knowledgeMap = {}
    props.questions.forEach(q => {
      const points = q.knowledge_points || []
      points.forEach(p => {
        knowledgeMap[p] = (knowledgeMap[p] || 0) + 1
      })
    })

    // 取前6个知识点
    const topKnowledge = Object.entries(knowledgeMap)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 6)

    const maxVal = Math.max(...topKnowledge.map(k => k[1]), 5)

    const indicator = topKnowledge.map(([name]) => ({
      name,
      max: maxVal + 2
    }))

    const values = topKnowledge.map(([, count]) => count)

    if (knowledgeChart) {
      knowledgeChart.dispose()
    }

    knowledgeChart = echarts.init(knowledgeRadarRef.value)

    const option = {
      backgroundColor: 'transparent',
      radar: {
        indicator,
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
              value: values,
              name: '知识点分布',
              areaStyle: {
                color: new echarts.graphic.RadialGradient(0.5, 0.5, 1, [
                  { offset: 0, color: 'rgba(88, 197, 165, 0.4)' },
                  { offset: 1, color: 'rgba(88, 197, 165, 0.1)' }
                ])
              },
              lineStyle: {
                color: '#58C5A5',
                width: 2
              },
              itemStyle: {
                color: '#58C5A5',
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
        borderColor: 'rgba(88, 197, 165, 0.5)',
        textStyle: { color: '#fff' }
      }
    }

    knowledgeChart.setOption(option)
  })
}

const initDifficultyChart = () => {
  nextTick(() => {
    if (!difficultyChartRef.value) return

    const diffDist = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 }
    props.questions.forEach(q => {
      const diff = q.difficulty || 3
      diffDist[diff] = (diffDist[diff] || 0) + 1
    })

    if (difficultyChart) {
      difficultyChart.dispose()
    }

    difficultyChart = echarts.init(difficultyChartRef.value)

    const option = {
      backgroundColor: 'transparent',
      grid: {
        left: '10%',
        right: '10%',
        top: '15%',
        bottom: '15%'
      },
      xAxis: {
        type: 'category',
        data: ['简单', '较易', '中等', '较难', '困难'],
        axisLabel: {
          color: '#B8D4E3',
          fontSize: 11
        },
        axisLine: {
          lineStyle: { color: 'rgba(255, 255, 255, 0.1)' }
        }
      },
      yAxis: {
        type: 'value',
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
            { value: diffDist[1], itemStyle: { color: '#66BB6A' } },
            { value: diffDist[2], itemStyle: { color: '#4FC3F7' } },
            { value: diffDist[3], itemStyle: { color: '#FFA726' } },
            { value: diffDist[4], itemStyle: { color: '#FF6B6B' } },
            { value: diffDist[5], itemStyle: { color: '#9C27B0' } }
          ],
          type: 'bar',
          barWidth: '60%',
          label: {
            show: true,
            position: 'top',
            color: '#fff',
            fontSize: 12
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

    difficultyChart.setOption(option)
  })
}

const initCharts = () => {
  initTypeChart()
  initKnowledgeRadar()
  initDifficultyChart()
}

watch(() => props.questions, () => {
  initCharts()
}, { deep: true })

onMounted(() => {
  initCharts()

  window.addEventListener('resize', () => {
    typeChart?.resize()
    knowledgeChart?.resize()
    difficultyChart?.resize()
  })
})
</script>

<style scoped>
.ai-analysis-panel {
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  margin-top: 20px;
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

.analysis-content {
  padding: 20px;
}

.analysis-section {
  margin-bottom: 30px;
}

.section-title {
  color: white;
  font-size: 1.1rem;
  margin: 0 0 15px 0;
  font-weight: 600;
}

.chart-container {
  width: 100%;
  height: 280px;
}

.difficulty-chart {
  height: 220px;
}

.ai-suggestions {
  margin-top: 30px;
  padding: 20px;
  background: rgba(156, 39, 176, 0.08);
  border: 1px solid rgba(156, 39, 176, 0.2);
  border-radius: 12px;
}

.suggestions-list {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.suggestion-item {
  display: flex;
  gap: 15px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 10px;
  transition: all 0.3s ease;
}

.suggestion-item:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateX(5px);
}

.suggestion-icon {
  font-size: 1.8rem;
  flex-shrink: 0;
}

.suggestion-content {
  flex: 1;
}

.suggestion-title {
  color: #B8D4E3;
  font-size: 0.95rem;
  font-weight: 600;
  margin-bottom: 5px;
}

.suggestion-text {
  color: rgba(255, 255, 255, 0.9);
  font-size: 0.9rem;
  line-height: 1.6;
}
</style>
