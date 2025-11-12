<template>
  <div class="learning-insight-section">
    <div class="section-header">
      <h2 class="section-title">📊 学习效率分析</h2>
      <div class="date-filter">
        <select v-model="selectedPeriod" @change="updateData" class="filter-select">
          <option value="week">最近7天</option>
          <option value="month">最近30天</option>
          <option value="quarter">最近3个月</option>
        </select>
      </div>
    </div>

    <!-- 主趋势图 -->
    <div class="data-card large">
      <div class="chart-container">
        <div id="trend-chart" class="trend-chart"></div>
      </div>
    </div>

    <!-- 紧凑布局：学习行为分析和学习结果分析 -->
    <div class="analysis-grid">
      <!-- 学习行为分析 -->
      <div class="data-card behavior-card">
        <div class="card-header">
          <div class="card-title">
            <span class="title-icon">📈</span>
            <span>学习行为分析</span>
          </div>
        </div>
        <div class="behavior-metrics">
          <div class="metric-row">
            <span class="metric-label">学习高峰时段</span>
            <span class="metric-value">{{ peakStudyTime }}</span>
          </div>
          <div class="metric-row">
            <span class="metric-label">平均每日时长</span>
            <span class="metric-value">{{ avgDailyTime }}分钟</span>
          </div>
          <div class="metric-row">
            <span class="metric-label">学习连续性</span>
            <div class="continuity-bar">
              <div class="continuity-fill" :style="{ width: continuityScore + '%' }"></div>
            </div>
            <span class="metric-value">{{ continuityScore }}%</span>
          </div>
        </div>
        <!-- 学科时间投入对比 -->
        <div class="subject-time-chart">
          <div id="subject-time-bar" class="mini-chart"></div>
        </div>
      </div>

      <!-- 学习结果分析 -->
      <div class="data-card result-card">
        <div class="card-header">
          <div class="card-title">
            <span class="title-icon">🎓</span>
            <span>学习结果分析</span>
          </div>
        </div>
        <div class="result-metrics">
          <div class="metric-item">
            <div class="metric-circle" :style="{ '--progress': avgAccuracy }">
              <span class="circle-value">{{ avgAccuracy }}%</span>
              <span class="circle-label">平均正确率</span>
            </div>
          </div>
          <div class="vertical-metrics">
            <div class="mini-metric">
              <span class="mini-icon">📊</span>
              <div class="mini-data">
                <div class="mini-value">{{ mistakeTrend }}</div>
                <div class="mini-label">错题趋势</div>
              </div>
            </div>
            <div class="mini-metric">
              <span class="mini-icon">🎯</span>
              <div class="mini-data">
                <div class="mini-value">{{ knowledgeMastery }}%</div>
                <div class="mini-label">知识点掌握</div>
              </div>
            </div>
          </div>
        </div>
        <button @click="goToTodayReview" class="card-action-btn">
          <span class="btn-icon">📝</span>
          查看详细报告
        </button>
      </div>

      <!-- 知识点掌握度雷达图 -->
      <div class="data-card radar-card">
        <div class="card-header">
          <div class="card-title">
            <span class="title-icon">🎯</span>
            <span>知识点掌握度</span>
          </div>
        </div>
        <div class="radar-chart-container">
          <div id="knowledge-radar-chart" class="radar-chart"></div>
        </div>
      </div>
    </div>

    <!-- AI智能洞察 -->
    <div class="ai-insight-card">
      <div class="insight-header">
        <span class="insight-icon">🧠</span>
        <h3>AI 学习洞察</h3>
      </div>
      <div class="insight-content">
        {{ aiInsightText }}
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, nextTick, computed, watch } from 'vue';
import * as echarts from 'echarts';
import { useAuthStore } from '../stores/auth';
import api from '../services/api';

// Props
const props = defineProps({
  dashboardStats: {
    type: Object,
    required: true
  },
  todayStats: {
    type: Object,
    required: true
  },
  todayAccuracy: {
    type: Number,
    required: true
  },
  masteredCount: {
    type: Number,
    required: true
  },
  subjectData: {
    type: Array,
    required: true
  }
});

// Emits
const emit = defineEmits(['goToReview']);

// 响应式数据
const selectedPeriod = ref('week');
const weeklyStudyTime = ref(366);
const aiInsightText = ref('');

// 学习行为分析数据
const peakStudyTime = ref('19:00-21:00');
const avgDailyTime = ref(52);
const continuityScore = ref(85);

// 学习结果分析数据
const avgAccuracy = ref(82);
const mistakeTrend = ref('↓ 下降12%');
const knowledgeMastery = ref(78);

// 学习效率指数计算逻辑
const calculateEfficiencyScore = (studyTime, accuracy, mistakeCount, reviewCount) => {
  // 归一化各指标到0-100分制
  const timeScore = Math.min(studyTime / 120 * 100, 100); // 假设理想学习时长为120分钟
  const accuracyScore = accuracy; // 正确率本身就是0-100
  const mistakeScore = 100 - Math.min(mistakeCount * 2, 100); // 错题越少越好
  const reviewScore = Math.min(reviewCount * 5, 100); // 复习次数带来正向影响

  // 加权平均计算效率指数 (权重可根据实际情况调整)
  const efficiencyScore = (
    timeScore * 0.2 +      // 学习时长占比20%
    accuracyScore * 0.4 +  // 正确率占比40%
    mistakeScore * 0.25 +  // 错题影响占比25%
    reviewScore * 0.15     // 复习影响占比15%
  );

  return Math.round(efficiencyScore);
};

// 生成AI智能洞察
const generateAISuggestion = () => {
  // 获取最近7天数据（模拟数据，实际中应该从API获取历史数据）
  const recentStudyTime = [45, 60, 30, 90, 75, 120, props.todayStats.studyTime];
  const recentAccuracy = [75, 82, 68, 88, 92, 85, props.todayAccuracy];
  
  // 分析趋势
  const avgStudyTime = recentStudyTime.reduce((a, b) => a + b, 0) / recentStudyTime.length;
  const avgAccuracy = recentAccuracy.reduce((a, b) => a + b, 0) / recentAccuracy.length;
  
  // 计算趋势变化
  const last3DaysStudy = recentStudyTime.slice(-3).reduce((a, b) => a + b, 0) / 3;
  const prev3DaysStudy = recentStudyTime.slice(-6, -3).reduce((a, b) => a + b, 0) / 3;
  const studyTrend = last3DaysStudy > prev3DaysStudy ? '增加' : '减少';
  
  const last3DaysAcc = recentAccuracy.slice(-3).reduce((a, b) => a + b, 0) / 3;
  const prev3DaysAcc = recentAccuracy.slice(-6, -3).reduce((a, b) => a + b, 0) / 3;
  const accTrend = last3DaysAcc > prev3DaysAcc ? '提升' : '下降';
  
  // 生成洞察文本
  const insights = [];
  
  // 学习时长洞察
  if (avgStudyTime > 60) {
    insights.push(`你的平均学习时长为${Math.round(avgStudyTime)}分钟，保持了较高的学习投入。`);
  } else {
    insights.push(`你的平均学习时长为${Math.round(avgStudyTime)}分钟，建议适当增加每日学习时间以提升效果。`);
  }
  
  // 正确率洞察
  if (avgAccuracy > 85) {
    insights.push(`你的整体正确率达到${Math.round(avgAccuracy)}%，学习效率表现优秀！`);
  } else if (avgAccuracy > 70) {
    insights.push(`你的整体正确率为${Math.round(avgAccuracy)}%，保持练习会有进一步提升。`);
  } else {
    insights.push(`你的整体正确率为${Math.round(avgAccuracy)}%，建议重点复习薄弱知识点。`);
  }
  
  // 趋势洞察
  if (studyTrend === '增加') {
    insights.push(`最近学习时长呈${studyTrend}趋势，继续保持这个积极的变化！`);
  } else {
    insights.push(`最近学习时长呈${studyTrend}趋势，建议保持稳定的学习节奏。`);
  }
  
  if (accTrend === '提升') {
    insights.push(`正确率呈${accTrend}趋势，说明你的学习方法行之有效！`);
  } else {
    insights.push(`正确率呈${accTrend}趋势，建议调整学习策略或寻求更多练习。`);
  }
  
  // 综合建议
  if (avgStudyTime > 60 && avgAccuracy > 80) {
    insights.push(`综合表现优秀！建议保持当前节奏并挑战更高难度的题目。`);
  } else if (avgStudyTime > 60) {
    insights.push(`学习投入充足，重点提升解题准确率。`);
  } else if (avgAccuracy > 80) {
    insights.push(`准确率较高，可适当增加学习时长以进一步提升。`);
  }
  
  // 随机选择一条主要洞察，或返回第一个
  return insights[0] || "您的学习表现稳定，继续保持！";
};

// 初始化趋势图
const initTrendChart = () => {
  const chartDom = document.getElementById('trend-chart');
  if (!chartDom) return;

  // 销毁已存在的图表实例
  if (window.trendChartInstance) {
    window.trendChartInstance.dispose();
  }

  window.trendChartInstance = echarts.init(chartDom);

  // 生成日期标签
  const dates = [];
  const today = new Date();
  for (let i = 6; i >= 0; i--) {
    const date = new Date(today);
    date.setDate(date.getDate() - i);
    dates.push(`${date.getMonth() + 1}/${date.getDate()}`);
  }

  // 学习数据
  const studyData = [45, 60, 30, 90, 75, 120, props.todayStats.studyTime];
  const accuracyData = [75, 82, 68, 88, 92, 85, props.todayAccuracy];
  
  // 计算效率指数数据
  const efficiencyData = studyData.map((time, index) => {
    const accuracy = accuracyData[index];
    const mistakes = [5, 3, 7, 2, 1, 4, Math.max(0, 10 - props.todayStats.completedExercises * 0.1)];
    const reviews = [2, 4, 1, 5, 6, 3, props.todayStats.completedExercises * 0.3];
    return calculateEfficiencyScore(time, accuracy, mistakes[index], reviews[index]);
  });

  const option = {
    backgroundColor: 'transparent',
    animation: true,
    animationDuration: 2000,
    animationEasing: 'cubicOut',
    
    // 添加图例
    legend: {
      data: ['学习时长', '正确率', '效率指数'],
      textStyle: {
        color: '#8892A0'
      },
      top: '5%',
      left: 'center'
    },

    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(30, 41, 59, 0.9)',
      borderColor: 'rgba(88, 197, 165, 0.3)',
      textStyle: {
        color: '#ECEFF4'
      },
      axisPointer: {
        type: 'cross',
        lineStyle: {
          color: 'rgba(88, 197, 165, 0.4)'
        }
      },
      formatter: function(params) {
        let result = params[0].axisValue + '<br/>';
        params.forEach(param => {
          const unit = param.seriesName === '学习时长' ? '分钟' : 
                     param.seriesName === '正确率' ? '%' : 
                     param.seriesName === '效率指数' ? '分' : '';
          result += param.marker + param.seriesName + ': ' + param.value + unit + '<br/>';
        });
        return result;
      }
    },

    grid: {
      left: '3%',
      right: '4%',
      bottom: '10%',
      top: '15%',
      containLabel: true
    },

    xAxis: {
      type: 'category',
      data: dates,
      axisLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.4)'
        }
      },
      axisLabel: {
        color: '#8892A0',
        fontSize: 12
      },
      splitLine: {
        show: false
      }
    },

    yAxis: [
      {
        type: 'value',
        name: '时长/效率',
        nameTextStyle: {
          color: '#8892A0',
          fontSize: 12
        },
        min: 0,
        max: 120,
        axisLine: {
          show: false
        },
        axisTick: {
          show: false
        },
        axisLabel: {
          color: '#8892A0',
          fontSize: 12
        },
        splitLine: {
          lineStyle: {
            color: 'rgba(136, 146, 160, 0.15)',
            type: 'dashed'
          }
        }
      },
      {
        type: 'value',
        name: '正确率',
        nameTextStyle: {
          color: '#8892A0',
          fontSize: 12
        },
        min: 0,
        max: 100,
        position: 'right',
        axisLine: {
          show: false
        },
        axisTick: {
          show: false
        },
        axisLabel: {
          color: '#8892A0',
          fontSize: 12,
          formatter: '{value}%'
        },
        splitLine: {
          show: false
        }
      }
    ],

    series: [
      {
        name: '学习时长',
        type: 'line',
        data: studyData,
        smooth: true,
        yAxisIndex: 0,
        lineStyle: {
          width: 3,
          color: '#58C5A5',
          shadowColor: 'rgba(88, 197, 165, 0.4)',
          shadowBlur: 8
        },
        areaStyle: {
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 0,
            y2: 1,
            colorStops: [
              {
                offset: 0,
                color: 'rgba(88, 197, 165, 0.3)'
              },
              {
                offset: 1,
                color: 'rgba(88, 197, 165, 0.05)'
              }
            ]
          }
        },
        itemStyle: {
          color: '#58C5A5',
          borderColor: '#fff',
          borderWidth: 2
        }
      },
      {
        name: '效率指数',
        type: 'line',
        data: efficiencyData,
        smooth: true,
        yAxisIndex: 0,
        lineStyle: {
          width: 3,
          color: '#4F46E5',
          shadowColor: 'rgba(79, 70, 229, 0.4)',
          shadowBlur: 8
        },
        itemStyle: {
          color: '#4F46E5',
          borderColor: '#fff',
          borderWidth: 2
        }
      },
      {
        name: '正确率',
        type: 'line',
        data: accuracyData,
        smooth: true,
        yAxisIndex: 1,  // 使用右侧Y轴
        lineStyle: {
          width: 3,
          color: '#A855F7',
          shadowColor: 'rgba(168, 85, 247, 0.4)',
          shadowBlur: 8
        },
        itemStyle: {
          color: '#A855F7',
          borderColor: '#fff',
          borderWidth: 2
        }
      }
    ]
  };

  window.trendChartInstance.setOption(option);

  // 响应式处理
  const resizeChart = () => {
    if (window.trendChartInstance) {
      window.trendChartInstance.resize();
    }
  };

  window.addEventListener('resize', resizeChart);
};

// 初始化学科时间投入柱状图
const initSubjectTimeBar = () => {
  const chartDom = document.getElementById('subject-time-bar');
  if (!chartDom) return;

  if (window.subjectTimeInstance) {
    window.subjectTimeInstance.dispose();
  }

  window.subjectTimeInstance = echarts.init(chartDom);

  const option = {
    backgroundColor: 'transparent',
    grid: {
      left: '3%',
      right: '4%',
      bottom: '3%',
      top: '10%',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      data: props.subjectData.map(s => s.name),
      axisLine: {
        lineStyle: { color: 'rgba(136, 146, 160, 0.4)' }
      },
      axisLabel: {
        color: '#8892A0',
        fontSize: 11
      }
    },
    yAxis: {
      type: 'value',
      axisLine: { show: false },
      axisTick: { show: false },
      axisLabel: {
        color: '#8892A0',
        fontSize: 11
      },
      splitLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.15)',
          type: 'dashed'
        }
      }
    },
    series: [{
      type: 'bar',
      data: props.subjectData.map(s => s.count),
      itemStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: '#58C5A5' },
          { offset: 1, color: '#48B885' }
        ]),
        borderRadius: [4, 4, 0, 0]
      },
      barWidth: '60%'
    }]
  };

  window.subjectTimeInstance.setOption(option);
};

// 初始化知识点雷达图
const initKnowledgeRadar = () => {
  const chartDom = document.getElementById('knowledge-radar-chart');
  if (!chartDom) return;

  if (window.radarInstance) {
    window.radarInstance.dispose();
  }

  window.radarInstance = echarts.init(chartDom);

  const option = {
    backgroundColor: 'transparent',
    radar: {
      indicator: [
        { name: '理解力', max: 100 },
        { name: '运算力', max: 100 },
        { name: '逻辑力', max: 100 },
        { name: '记忆力', max: 100 },
        { name: '专注力', max: 100 }
      ],
      shape: 'polygon',
      splitNumber: 4,
      name: {
        textStyle: {
          color: '#8892A0',
          fontSize: 11
        }
      },
      splitLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.2)'
        }
      },
      splitArea: {
        show: true,
        areaStyle: {
          color: ['rgba(255, 255, 255, 0.05)', 'rgba(255, 255, 255, 0.02)']
        }
      },
      axisLine: {
        lineStyle: {
          color: 'rgba(136, 146, 160, 0.3)'
        }
      }
    },
    series: [{
      type: 'radar',
      data: [
        {
          value: [85, 78, 92, 75, 88],
          name: '综合能力',
          areaStyle: {
            color: 'rgba(88, 197, 165, 0.3)'
          },
          lineStyle: {
            color: '#58C5A5',
            width: 2
          },
          itemStyle: {
            color: '#58C5A5'
          }
        }
      ]
    }]
  };

  window.radarInstance.setOption(option);
};

// 页面跳转函数
const goToTodayReview = () => {
  emit('goToReview');
};

// 更新数据
const updateData = async () => {
  // 更新图表
  initTrendChart();
  initSubjectTimeBar();
  initKnowledgeRadar();

  // 更新AI洞察
  aiInsightText.value = generateAISuggestion();
};

// 计算饼图数据
const subjectDataPie = computed(() => {
  return props.subjectData.map(subject => ({
    name: subject.name,
    value: subject.count
  }));
});

// 生命周期
onMounted(() => {
  // 初始化所有图表
  nextTick(() => {
    initTrendChart();
    initSubjectTimeBar();
    initKnowledgeRadar();

    // 生成AI洞察
    aiInsightText.value = generateAISuggestion();
  });
});

// 监听数据变化
watch([() => props.todayStats, () => props.todayAccuracy], () => {
  updateData();
});

// 监听学科数据变化
watch(() => props.subjectData, () => {
  initSubjectTimeBar();
}, { deep: true });
</script>

<style scoped>
.learning-insight-section {
  margin-bottom: 32px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.section-title {
  margin: 0;
  font-size: 24px;
  font-weight: 700;
  color: #ECEFF4;
  display: flex;
  align-items: center;
  gap: 10px;
}

.filter-select {
  background: rgba(255, 255, 255, 0.08);
  color: #ECEFF4;
  border: 1px solid rgba(255, 255, 255, 0.12);
  padding: 8px 16px;
  border-radius: 8px;
  font-size: 14px;
}

.data-card {
  background: rgba(255, 255, 255, 0.08);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 16px;
  padding: 16px;
  transition: all 0.3s ease;
  cursor: pointer;
}

.data-card.large {
  grid-column: span 2;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.card-title {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 18px;
  font-weight: 600;
  color: #ECEFF4;
}

.title-icon {
  font-size: 20px;
}

.card-value {
  font-size: 24px;
  font-weight: 700;
  color: #58C5A5;
  text-shadow: 0 0 15px rgba(88, 197, 165, 0.4);
}

.value-unit {
  font-size: 14px;
  color: #8892A0;
  font-weight: 500;
}

.chart-container {
  height: 200px;
}

.trend-chart {
  width: 100%;
  height: 100%;
}

.pie-chart-container {
  height: 200px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.pie-chart {
  width: 100%;
  height: 100%;
}

.analysis-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  margin-top: 16px;
}

/* 学习行为分析卡 */
.behavior-metrics {
  margin-bottom: 16px;
}

.metric-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.metric-label {
  font-size: 12px;
  color: #8892A0;
}

.metric-value {
  font-size: 13px;
  color: #58C5A5;
  font-weight: 600;
}

.continuity-bar {
  flex: 1;
  height: 4px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  overflow: hidden;
  margin: 0 8px;
}

.continuity-fill {
  height: 100%;
  background: linear-gradient(90deg, #58C5A5, #48B885);
  border-radius: 2px;
  transition: width 1s ease;
}

.subject-time-chart {
  height: 120px;
}

.mini-chart {
  width: 100%;
  height: 100%;
}

/* 学习结果分析卡 */
.result-metrics {
  display: flex;
  gap: 16px;
  margin-bottom: 16px;
}

.metric-item {
  flex: 1;
}

.metric-circle {
  width: 100px;
  height: 100px;
  border-radius: 50%;
  background: conic-gradient(
    #58C5A5 0deg,
    #58C5A5 calc(var(--progress) * 3.6deg),
    rgba(255, 255, 255, 0.1) calc(var(--progress) * 3.6deg)
  );
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  position: relative;
  margin: 0 auto;
}

.metric-circle::before {
  content: '';
  position: absolute;
  width: 76px;
  height: 76px;
  background: rgba(30, 41, 59, 0.8);
  border-radius: 50%;
  z-index: -1;
}

.circle-value {
  font-size: 20px;
  font-weight: 700;
  color: #58C5A5;
  line-height: 1;
}

.circle-label {
  font-size: 10px;
  color: #8892A0;
  margin-top: 4px;
}

.vertical-metrics {
  display: flex;
  flex-direction: column;
  gap: 12px;
  flex: 1;
}

.mini-metric {
  display: flex;
  align-items: center;
  gap: 12px;
  background: rgba(255, 255, 255, 0.05);
  padding: 12px;
  border-radius: 8px;
}

.mini-icon {
  font-size: 20px;
}

.mini-data {
  display: flex;
  flex-direction: column;
}

.mini-value {
  font-size: 14px;
  font-weight: 600;
  color: #58C5A5;
  line-height: 1;
}

.mini-label {
  font-size: 11px;
  color: #8892A0;
  margin-top: 4px;
}

/* 雷达图卡 */
.radar-chart-container {
  height: 200px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.radar-chart {
  width: 100%;
  height: 100%;
}

.btn-icon {
  margin-right: 6px;
}

.mistake-stats {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 16px;
}

.mistake-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 14px;
}

.mistake-label {
  color: #8892A0;
}

.mistake-value {
  font-weight: 600;
  color: #ECEFF4;
}

.mistake-value.highlight {
  color: #58C5A5;
}

.card-action-btn {
  width: 100%;
  background: rgba(88, 197, 165, 0.2);
  color: #58C5A5;
  border: 1px solid rgba(88, 197, 165, 0.3);
  padding: 12px;
  border-radius: 12px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
}

.card-action-btn:hover {
  background: rgba(88, 197, 165, 0.3);
}

/* AI洞察卡片 */
.ai-insight-card {
  background: rgba(168, 230, 207, 0.1);
  border: 1px solid rgba(168, 230, 207, 0.2);
  border-radius: 16px;
  padding: 16px;
  margin-top: 16px;
}

.insight-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 12px;
}

.insight-icon {
  font-size: 24px;
}

.insight-header h3 {
  margin: 0;
  font-size: 16px;
  font-weight: 600;
  color: #A8E6CF;
}

.insight-content {
  color: #ECEFF4;
  font-size: 14px;
  line-height: 1.5;
}

/* 响应式 */
@media (max-width: 1024px) {
  .analysis-grid {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 768px) {
  .analysis-grid {
    grid-template-columns: 1fr;
  }

  .section-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }

  .result-metrics {
    flex-direction: column;
  }

  .metric-circle {
    margin-bottom: 16px;
  }
}
</style>