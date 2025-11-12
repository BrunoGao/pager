<template>
  <div class="paper-preview-panel glass-card">
    <div class="panel-header">
      <h3 class="panel-title">📄 试卷预览</h3>
      <div class="preview-actions">
        <el-button
          @click="autoExtractAll"
          type="primary"
          size="small"
          class="ai-extract-btn"
          :loading="extracting"
        >
          <el-icon><MagicStick /></el-icon>
          AI 自动识别全部题目
        </el-button>
        <el-button @click="downloadPaper" icon="Download" size="small">
          下载
        </el-button>
      </div>
    </div>

    <!-- PDF 预览区域 -->
    <div class="preview-container" v-loading="loading">
      <!-- 图片格式 -->
      <div v-if="isImageFile" class="image-preview-wrapper">
        <div
          class="image-canvas"
          @mousedown="startSelection"
          @mousemove="updateSelection"
          @mouseup="endSelection"
        >
          <img
            ref="previewImage"
            :src="fileUrl"
            alt="试卷预览"
            class="preview-image"
          />
          <!-- 选区框 -->
          <div
            v-if="selectionBox.visible"
            class="selection-box"
            :style="selectionBoxStyle"
          >
            <div class="selection-actions">
              <el-button
                size="small"
                type="primary"
                @click="extractFromSelection"
              >
                提取题目
              </el-button>
            </div>
          </div>
          <!-- 已标注的题目区域 -->
          <div
            v-for="(region, index) in markedRegions"
            :key="index"
            class="marked-region"
            :style="getRegionStyle(region)"
            @click="highlightQuestion(region.questionId)"
          >
            <span class="region-number">{{ region.number }}</span>
          </div>
        </div>
      </div>

      <!-- PDF 格式 -->
      <div v-else-if="isPdfFile" class="pdf-preview-wrapper">
        <div class="pdf-toolbar">
          <el-button @click="openInNewTab" type="primary" size="small">
            在新标签页打开
          </el-button>
        </div>

        <div class="pdf-iframe-container">
          <iframe
            :src="fileUrl"
            class="pdf-iframe"
            frameborder="0"
          ></iframe>
        </div>

        <div class="pdf-tip">
          <el-icon><InfoFilled /></el-icon>
          <span>提示：PDF 预览功能建议在新标签页中使用，支持更好的交互体验</span>
        </div>
      </div>

      <!-- 文件信息 -->
      <div class="file-meta">
        <div class="meta-item">
          <span class="meta-label">文件类型:</span>
          <span class="meta-value">{{ fileType }}</span>
        </div>
        <div class="meta-item">
          <span class="meta-label">上传时间:</span>
          <span class="meta-value">{{ uploadTime }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { MagicStick, Download, InfoFilled } from '@element-plus/icons-vue'

const props = defineProps({
  fileUrl: String,
  fileType: String,
  uploadTime: String,
  isImageFile: Boolean,
  isPdfFile: Boolean,
  markedRegions: {
    type: Array,
    default: () => []
  }
})

const emit = defineEmits(['extract-all', 'extract-selection', 'download', 'highlight-question'])

const loading = ref(false)
const extracting = ref(false)
const previewImage = ref(null)

// 选区状态
const selectionBox = ref({
  visible: false,
  startX: 0,
  startY: 0,
  endX: 0,
  endY: 0
})

const selectionBoxStyle = computed(() => {
  const left = Math.min(selectionBox.value.startX, selectionBox.value.endX)
  const top = Math.min(selectionBox.value.startY, selectionBox.value.endY)
  const width = Math.abs(selectionBox.value.endX - selectionBox.value.startX)
  const height = Math.abs(selectionBox.value.endY - selectionBox.value.startY)

  return {
    left: `${left}px`,
    top: `${top}px`,
    width: `${width}px`,
    height: `${height}px`
  }
})

const startSelection = (e) => {
  const rect = e.currentTarget.getBoundingClientRect()
  selectionBox.value = {
    visible: true,
    startX: e.clientX - rect.left,
    startY: e.clientY - rect.top,
    endX: e.clientX - rect.left,
    endY: e.clientY - rect.top
  }
}

const updateSelection = (e) => {
  if (!selectionBox.value.visible) return
  const rect = e.currentTarget.getBoundingClientRect()
  selectionBox.value.endX = e.clientX - rect.left
  selectionBox.value.endY = e.clientY - rect.top
}

const endSelection = () => {
  // 选区完成，保持显示直到用户点击提取或取消
}

const extractFromSelection = () => {
  emit('extract-selection', {
    ...selectionBox.value,
    page: 1
  })
  selectionBox.value.visible = false
}

const getRegionStyle = (region) => {
  return {
    left: `${region.x}px`,
    top: `${region.y}px`,
    width: `${region.width}px`,
    height: `${region.height}px`
  }
}

const highlightQuestion = (questionId) => {
  emit('highlight-question', questionId)
}

const autoExtractAll = () => {
  extracting.value = true
  emit('extract-all')
  setTimeout(() => {
    extracting.value = false
  }, 3000)
}

const downloadPaper = () => {
  emit('download')
}

const openInNewTab = () => {
  if (props.fileUrl) {
    window.open(props.fileUrl, '_blank')
  }
}
</script>

<style scoped>
.paper-preview-panel {
  height: 100%;
  display: flex;
  flex-direction: column;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  overflow: hidden;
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

.preview-actions {
  display: flex;
  gap: 10px;
}

.ai-extract-btn {
  background: linear-gradient(135deg, #9C27B0 0%, #E040FB 100%);
  border: none;
  color: white;
  font-weight: 600;
  box-shadow: 0 4px 15px rgba(156, 39, 176, 0.3);
}

.ai-extract-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(156, 39, 176, 0.5);
}

.preview-container {
  flex: 1;
  overflow: auto;
  padding: 20px;
}

.image-preview-wrapper,
.pdf-preview-wrapper {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.image-canvas,
.pdf-canvas-container {
  position: relative;
  cursor: crosshair;
  user-select: none;
}

.preview-image {
  max-width: 100%;
  height: auto;
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
}

.pdf-toolbar {
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
  padding: 10px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
}

.pdf-iframe-container {
  width: 100%;
  height: 600px;
  margin-bottom: 15px;
}

.pdf-iframe {
  width: 100%;
  height: 100%;
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
  background: white;
}

.pdf-tip {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px;
  background: rgba(106, 176, 231, 0.1);
  border: 1px solid rgba(106, 176, 231, 0.2);
  border-radius: 8px;
  color: #B8D4E3;
  font-size: 0.9rem;
}

.selection-box {
  position: absolute;
  border: 2px solid #8AC7FF;
  background: rgba(138, 199, 255, 0.2);
  pointer-events: none;
  z-index: 10;
}

.selection-actions {
  position: absolute;
  top: -35px;
  right: 0;
  pointer-events: all;
}

.marked-region {
  position: absolute;
  border: 2px solid #58C5A5;
  background: rgba(88, 197, 165, 0.15);
  cursor: pointer;
  transition: all 0.3s ease;
  z-index: 5;
}

.marked-region:hover {
  background: rgba(88, 197, 165, 0.3);
  border-color: #48B885;
  transform: scale(1.02);
}

.region-number {
  position: absolute;
  top: -20px;
  left: 5px;
  background: #58C5A5;
  color: white;
  padding: 2px 8px;
  border-radius: 10px;
  font-size: 0.85rem;
  font-weight: bold;
}

.file-meta {
  margin-top: 20px;
  padding: 15px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  display: flex;
  flex-wrap: wrap;
  gap: 20px;
}

.meta-item {
  display: flex;
  gap: 8px;
}

.meta-label {
  color: rgba(184, 212, 227, 0.8);
  font-size: 0.9rem;
}

.meta-value {
  color: white;
  font-weight: 500;
  font-size: 0.9rem;
}
</style>
