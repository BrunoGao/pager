<template>
  <div class="knowledge-tree-panel glass-card">
    <div class="panel-header">
      <h3 class="panel-title">🌳 知识图谱</h3>
      <div class="panel-actions">
        <el-button @click="expandAll" size="small" icon="Expand">
          展开全部
        </el-button>
        <el-button @click="collapseAll" size="small" icon="Fold">
          折叠全部
        </el-button>
        <el-button @click="exportGraph" size="small" icon="Download" type="primary">
          导出图谱
        </el-button>
      </div>
    </div>

    <div class="tree-content">
      <!-- 知识图谱可视化 -->
      <div ref="graphRef" class="knowledge-graph"></div>

      <!-- 树形结构展示 -->
      <div class="tree-structure">
        <el-tree
          ref="treeRef"
          :data="treeData"
          :props="treeProps"
          :default-expand-all="false"
          node-key="id"
          @node-click="handleNodeClick"
          class="knowledge-tree"
        >
          <template #default="{ node, data }">
            <span class="tree-node">
              <span class="node-icon">{{ getNodeIcon(data) }}</span>
              <span class="node-label">{{ node.label }}</span>
              <el-tag
                v-if="data.count"
                size="small"
                type="info"
                class="node-count"
              >
                {{ data.count }} 题
              </el-tag>
            </span>
          </template>
        </el-tree>
      </div>

      <!-- 选中节点的题目列表 -->
      <el-drawer
        v-model="drawerVisible"
        :title="`${selectedNode?.label || ''} 相关题目`"
        direction="rtl"
        size="50%"
      >
        <div class="related-questions">
          <div
            v-for="(question, index) in relatedQuestions"
            :key="question.id"
            class="related-question-item"
            @click="viewQuestion(question)"
          >
            <div class="question-index">{{ index + 1 }}</div>
            <div class="question-brief">
              <div class="question-text">{{ getTruncated(question.question, 80) }}</div>
              <div class="question-tags">
                <el-tag size="small" :type="getTypeColor(question.type)">
                  {{ question.type }}
                </el-tag>
                <el-tag size="small" type="warning">
                  {{ getDifficultyLabel(question.difficulty) }}
                </el-tag>
              </div>
            </div>
          </div>

          <div v-if="relatedQuestions.length === 0" class="empty-questions">
            <div class="empty-icon">📝</div>
            <p>该知识点暂无关联题目</p>
          </div>
        </div>
      </el-drawer>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, nextTick } from 'vue'
import { Expand, Fold, Download } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import * as echarts from 'echarts'

const props = defineProps({
  questions: {
    type: Array,
    default: () => []
  }
})

const emit = defineEmits(['view-question'])

const graphRef = ref(null)
const treeRef = ref(null)
const drawerVisible = ref(false)
const selectedNode = ref(null)
const relatedQuestions = ref([])

let graphChart = null

const treeProps = {
  children: 'children',
  label: 'label'
}

// 构建知识树数据
const treeData = computed(() => {
  const knowledgeMap = {}

  props.questions.forEach(q => {
    const points = q.knowledge_points || []
    points.forEach(point => {
      if (!knowledgeMap[point]) {
        knowledgeMap[point] = {
          id: point,
          label: point,
          count: 0,
          questions: []
        }
      }
      knowledgeMap[point].count++
      knowledgeMap[point].questions.push(q)
    })
  })

  // 按学科分类
  const subjects = {
    数学: [],
    物理: [],
    化学: [],
    英语: [],
    其他: []
  }

  Object.values(knowledgeMap).forEach(node => {
    // 简单分类逻辑，可以根据实际情况优化
    if (node.label.includes('函数') || node.label.includes('方程') || node.label.includes('几何')) {
      subjects.数学.push(node)
    } else if (node.label.includes('力') || node.label.includes('电') || node.label.includes('光')) {
      subjects.物理.push(node)
    } else if (node.label.includes('化学') || node.label.includes('反应') || node.label.includes('元素')) {
      subjects.化学.push(node)
    } else if (node.label.includes('语法') || node.label.includes('词汇') || node.label.includes('阅读')) {
      subjects.英语.push(node)
    } else {
      subjects.其他.push(node)
    }
  })

  return Object.entries(subjects)
    .filter(([, children]) => children.length > 0)
    .map(([subject, children]) => ({
      id: subject,
      label: subject,
      count: children.reduce((sum, c) => sum + c.count, 0),
      children
    }))
})

// 构建图谱数据
const graphData = computed(() => {
  const nodes = []
  const links = []

  // 添加学科节点
  treeData.value.forEach((subject, index) => {
    nodes.push({
      id: subject.id,
      name: subject.label,
      symbolSize: 60 + subject.count * 2,
      value: subject.count,
      category: index,
      itemStyle: {
        color: ['#6AB0E7', '#58C5A5', '#FFA726', '#9C27B0', '#66BB6A'][index]
      }
    })

    // 添加知识点节点
    subject.children.forEach(child => {
      nodes.push({
        id: child.id,
        name: child.label,
        symbolSize: 30 + child.count * 3,
        value: child.count,
        category: index
      })

      links.push({
        source: subject.id,
        target: child.id
      })
    })
  })

  return { nodes, links }
})

const getNodeIcon = (data) => {
  if (!data.children) {
    return '📌'
  }
  const icons = {
    数学: '🔢',
    物理: '⚡',
    化学: '🧪',
    英语: '📚',
    其他: '📖'
  }
  return icons[data.label] || '📖'
}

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

const getTruncated = (text, maxLength) => {
  if (!text) return ''
  if (text.length <= maxLength) return text
  return text.substring(0, maxLength) + '...'
}

const handleNodeClick = (data) => {
  if (!data.questions) {
    // 点击的是学科节点，展开/折叠
    return
  }

  selectedNode.value = data
  relatedQuestions.value = data.questions || []
  drawerVisible.value = true
}

const viewQuestion = (question) => {
  emit('view-question', question)
  drawerVisible.value = false
}

const expandAll = () => {
  Object.keys(treeRef.value.store.nodesMap).forEach(key => {
    treeRef.value.store.nodesMap[key].expanded = true
  })
  ElMessage.success('已展开全部节点')
}

const collapseAll = () => {
  Object.keys(treeRef.value.store.nodesMap).forEach(key => {
    treeRef.value.store.nodesMap[key].expanded = false
  })
  ElMessage.success('已折叠全部节点')
}

const exportGraph = () => {
  ElMessage.info('导出功能开发中...')
}

const initGraph = () => {
  nextTick(() => {
    if (!graphRef.value) return

    if (graphChart) {
      graphChart.dispose()
    }

    graphChart = echarts.init(graphRef.value)

    const { nodes, links } = graphData.value

    const option = {
      backgroundColor: 'transparent',
      tooltip: {
        formatter: (params) => {
          if (params.dataType === 'node') {
            return `${params.name}<br/>关联题目: ${params.value} 题`
          }
          return ''
        },
        backgroundColor: 'rgba(0, 0, 0, 0.8)',
        borderColor: 'rgba(106, 176, 231, 0.5)',
        textStyle: { color: '#fff' }
      },
      series: [
        {
          type: 'graph',
          layout: 'force',
          data: nodes,
          links,
          categories: treeData.value.map((d, index) => ({
            name: d.label
          })),
          roam: true,
          label: {
            show: true,
            position: 'inside',
            formatter: '{b}',
            fontSize: 10,
            color: '#fff'
          },
          force: {
            repulsion: 200,
            gravity: 0.1,
            edgeLength: [50, 100]
          },
          lineStyle: {
            color: 'rgba(255, 255, 255, 0.2)',
            width: 1,
            curveness: 0.3
          },
          emphasis: {
            focus: 'adjacency',
            lineStyle: {
              width: 3
            }
          }
        }
      ]
    }

    graphChart.setOption(option)
  })
}

onMounted(() => {
  initGraph()

  window.addEventListener('resize', () => {
    graphChart?.resize()
  })
})
</script>

<style scoped>
.knowledge-tree-panel {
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

.panel-actions {
  display: flex;
  gap: 8px;
}

.tree-content {
  padding: 20px;
}

.knowledge-graph {
  width: 100%;
  height: 350px;
  margin-bottom: 30px;
  background: rgba(0, 0, 0, 0.2);
  border-radius: 12px;
}

.tree-structure {
  background: rgba(255, 255, 255, 0.03);
  border-radius: 12px;
  padding: 15px;
}

.knowledge-tree {
  background: transparent;
}

:deep(.el-tree-node__content) {
  background: transparent;
  padding: 8px 0;
  border-radius: 6px;
  transition: all 0.3s ease;
}

:deep(.el-tree-node__content:hover) {
  background: rgba(255, 255, 255, 0.05);
}

:deep(.el-tree-node__expand-icon) {
  color: #B8D4E3;
}

.tree-node {
  display: flex;
  align-items: center;
  gap: 10px;
  flex: 1;
}

.node-icon {
  font-size: 1.2rem;
}

.node-label {
  color: white;
  font-size: 1rem;
  flex: 1;
}

.node-count {
  background: rgba(106, 176, 231, 0.2);
  border-color: rgba(106, 176, 231, 0.4);
  color: #6AB0E7;
}

.related-questions {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.related-question-item {
  display: flex;
  gap: 15px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.related-question-item:hover {
  background: rgba(255, 255, 255, 0.08);
  transform: translateX(5px);
}

.question-index {
  background: linear-gradient(135deg, #6AB0E7, #4FC3F7);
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

.question-brief {
  flex: 1;
}

.question-text {
  color: white;
  font-size: 1rem;
  margin-bottom: 10px;
  line-height: 1.5;
}

.question-tags {
  display: flex;
  gap: 8px;
}

.empty-questions {
  text-align: center;
  padding: 60px 20px;
  color: rgba(255, 255, 255, 0.6);
}

.empty-icon {
  font-size: 3rem;
  margin-bottom: 15px;
}

:deep(.el-drawer__header) {
  color: white;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  margin-bottom: 0;
  padding: 20px;
}

:deep(.el-drawer__body) {
  background: linear-gradient(135deg, #2E3340 0%, #3B4252 100%);
  padding: 20px;
}
</style>
