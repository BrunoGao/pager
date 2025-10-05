// 统一配置管理
const config = {
  // 开发环境配置
  development: {
    // API 基础地址 - 开发环境使用代理或环境变量
    API_BASE_URL: import.meta.env.VITE_API_BASE_URL || '/api',
    // 文件服务地址 - 开发环境使用代理或环境变量
    FILE_BASE_URL: import.meta.env.VITE_FILE_BASE_URL || '/api',
    // WebSocket 地址
    WS_BASE_URL: import.meta.env.VITE_WS_BASE_URL || 'ws://localhost:8888/ws',
    // 调试模式
    DEBUG: import.meta.env.VITE_DEBUG === 'true' || true
  },
  
  // 生产环境配置
  production: {
    // API 基础地址 - 优先使用环境变量，兜底使用动态获取
    API_BASE_URL: import.meta.env.VITE_API_BASE_URL || 
      `${window.location.protocol}//${window.location.hostname}:8888/api`,
    // 文件服务地址
    FILE_BASE_URL: import.meta.env.VITE_FILE_BASE_URL || 
      `${window.location.protocol}//${window.location.hostname}:8888/api`,
    // WebSocket 地址
    WS_BASE_URL: import.meta.env.VITE_WS_BASE_URL || 
      `ws://${window.location.hostname}:8888/ws`,
    // 调试模式
    DEBUG: import.meta.env.VITE_DEBUG === 'true' || false
  },
  
  // 测试环境配置
  test: {
    API_BASE_URL: import.meta.env.VITE_API_BASE_URL || 'http://localhost:8888/api',
    FILE_BASE_URL: import.meta.env.VITE_FILE_BASE_URL || 'http://localhost:8888/api',
    WS_BASE_URL: import.meta.env.VITE_WS_BASE_URL || 'ws://localhost:8888/ws',
    DEBUG: import.meta.env.VITE_DEBUG === 'true' || true
  }
}

// 获取当前环境
const getEnvironment = () => {
  // 优先使用 Vite 的环境变量
  if (import.meta.env.MODE) {
    return import.meta.env.MODE
  }
  // 兜底使用 NODE_ENV
  return process.env.NODE_ENV || 'development'
}

// 获取当前环境的配置
const getCurrentConfig = () => {
  const env = getEnvironment()
  return config[env] || config.development
}

// 导出配置对象
export const appConfig = getCurrentConfig()

// 导出具体配置项
export const {
  API_BASE_URL,
  FILE_BASE_URL,
  WS_BASE_URL,
  DEBUG
} = appConfig

// 工具函数：构建完整的API URL
export const buildApiUrl = (endpoint) => {
  // 如果已经是完整URL，直接返回
  if (endpoint.startsWith('http')) {
    return endpoint
  }
  // 移除开头的斜杠，避免重复
  const cleanEndpoint = endpoint.replace(/^\/+/, '')
  return `${API_BASE_URL}/${cleanEndpoint}`
}

// 工具函数：构建文件URL
export const buildFileUrl = (endpoint, params = {}) => {
  const cleanEndpoint = endpoint.replace(/^\/+/, '')
  let url = `${FILE_BASE_URL}/${cleanEndpoint}`
  
  // 添加查询参数
  if (Object.keys(params).length > 0) {
    const queryString = new URLSearchParams(params).toString()
    url += `?${queryString}`
  }
  
  return url
}

// 工具函数：获取环境信息
export const getEnvInfo = () => ({
  environment: getEnvironment(),
  config: getCurrentConfig(),
  isProduction: getEnvironment() === 'production',
  isDevelopment: getEnvironment() === 'development'
})

// 调试模式下输出配置信息
if (DEBUG) {
  console.log('App Config:', appConfig)
  console.log('Environment:', getEnvironment())
}

export default appConfig