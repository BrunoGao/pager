<template>
  <div class="login-bg">
    <div class="login-container">
      <el-card class="login-card glass-effect">
        <template #header>
          <div class="card-header">
            <div class="logo-section">
              <h1 class="app-title">
                <span class="brain-emoji">🧠</span> WordMaster Pro
              </h1>
              <p class="app-subtitle">智能单词记忆大师</p>
            </div>
          </div>
        </template>
        
        <el-tabs v-model="activeTab" class="login-tabs" @tab-change="onTabChange">
          <el-tab-pane label="登录" name="login">
            <el-form 
              ref="loginFormRef" 
              :model="loginForm" 
              :rules="loginRules" 
              label-position="top"
              @keyup.enter="handleLogin"
            >
              <el-form-item label="用户名" prop="username">
                <el-input 
                  v-model="loginForm.username" 
                  placeholder="请输入用户名"
                  size="large"
                  :prefix-icon="User"
                  clearable
                />
              </el-form-item>
              <el-form-item label="密码" prop="password">
                <el-input 
                  v-model="loginForm.password" 
                  type="password" 
                  placeholder="请输入密码"
                  size="large"
                  :prefix-icon="Lock"
                  show-password
                  @keyup.enter="handleLogin"
                />
              </el-form-item>
              <el-form-item>
                <div class="remember-forgot">
                  <el-checkbox v-model="loginForm.rememberMe">记住密码</el-checkbox>
                  <el-link type="primary" :underline="false" @click="handleForgotPassword">忘记密码？</el-link>
                </div>
              </el-form-item>
              <el-form-item>
                <el-button 
                  type="primary" 
                  size="large" 
                  style="width: 100%" 
                  :loading="loading"
                  @click="handleLogin"
                  class="login-button"
                  :disabled="!loginForm.username || !loginForm.password"
                >
                  <span v-if="!loading">登录</span>
                  <span v-else>登录中...</span>
                </el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>
          
          <el-tab-pane label="注册" name="register">
            <el-form 
              ref="registerFormRef" 
              :model="registerForm" 
              :rules="registerRules" 
              label-position="top"
              @keyup.enter="handleRegister"
            >
              <el-form-item label="用户名" prop="username">
                <el-input 
                  v-model="registerForm.username" 
                  placeholder="请输入用户名"
                  size="large"
                  :prefix-icon="User"
                  clearable
                />
              </el-form-item>
              <el-form-item label="邮箱" prop="email">
                <el-input 
                  v-model="registerForm.email" 
                  placeholder="请输入邮箱"
                  size="large"
                  :prefix-icon="Message"
                  clearable
                />
              </el-form-item>
              <el-form-item label="密码" prop="password">
                <el-input 
                  v-model="registerForm.password" 
                  type="password" 
                  placeholder="请输入密码"
                  size="large"
                  :prefix-icon="Lock"
                  show-password
                />
              </el-form-item>
              <el-form-item label="确认密码" prop="confirmPassword">
                <el-input 
                  v-model="registerForm.confirmPassword" 
                  type="password" 
                  placeholder="请确认密码"
                  size="large"
                  :prefix-icon="Lock"
                  show-password
                />
              </el-form-item>
              <el-form-item>
                <el-button 
                  type="primary" 
                  size="large" 
                  style="width: 100%" 
                  :loading="loading"
                  @click="handleRegister"
                  class="register-button"
                  :disabled="!registerForm.username || !registerForm.email || !registerForm.password || !registerForm.confirmPassword"
                >
                  <span v-if="!loading">注册</span>
                  <span v-else>注册中...</span>
                </el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>
        </el-tabs>
        
        <div class="social-login">
          <p class="divider">或使用其他方式登录</p>
          <div class="social-icons">
            <el-button class="social-btn wechat" circle>
              <span>WeChat</span>
            </el-button>
            <el-button class="social-btn qq" circle>
              <span>QQ</span>
            </el-button>
          </div>
        </div>
      </el-card>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElNotification } from 'element-plus'
import { useAuthStore } from '../stores/auth'
import { User, Lock, Message } from '@element-plus/icons-vue'

const router = useRouter()
const authStore = useAuthStore()

const activeTab = ref('login')
const loading = ref(false)
const loginFormRef = ref()
const registerFormRef = ref()

const loginForm = reactive({
  username: '',
  password: '',
  rememberMe: false
})

const registerForm = reactive({
  username: '',
  email: '',
  password: '',
  confirmPassword: ''
})

const loginRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' }
  ]
}

const registerRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 20, message: '用户名长度在3-20个字符', trigger: 'blur' }
  ],
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少6个字符', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    {
      validator: (rule, value, callback) => {
        if (value !== registerForm.password) {
          callback(new Error('两次输入密码不一致'))
        } else {
          callback()
        }
      },
      trigger: 'blur'
    }
  ]
}

const handleLogin = async () => {
  if (!loginFormRef.value) return

  try {
    await loginFormRef.value.validate()

    loading.value = true

    await authStore.login(loginForm)
    ElNotification({
      title: '登录成功',
      message: `欢迎回来，${loginForm.username}！准备好挑战今日新单词了吗？`,
      type: 'success',
      duration: 3000
    })

    // Small delay to ensure authentication state is fully set
    await new Promise(resolve => setTimeout(resolve, 50))

    // Force navigation to main dashboard with error handling
    try {
      await router.replace('/')
      console.log('Navigation to / successful after login')
    } catch (navError) {
      console.error('Navigation error:', navError)
      // Fallback: force window redirect if router fails
      window.location.href = '/'
    }
  } catch (error) {
    // Handle validation errors (these come from element-plus validation)
    if (error.message && error.message.includes('validate')) {
      return
    }

    // Handle API errors (these come from authStore.login)
    if (error.response) {
      // Server responded with error status
      const errorMessage = error.response.data?.detail || `登录失败: ${error.response.status}`
      ElMessage.error(errorMessage)
    } else if (error.request) {
      // Request was made but no response received
      ElMessage.error('网络连接错误，请检查网络')
    } else {
      // Other errors
      ElMessage.error(error.message || '登录失败')
    }
  } finally {
    loading.value = false
  }
}

const handleRegister = async () => {
  if (!registerFormRef.value) return

  try {
    await registerFormRef.value.validate()

    loading.value = true

    await authStore.register({
      username: registerForm.username,
      email: registerForm.email,
      password: registerForm.password
    })
    ElNotification({
      title: '注册成功',
      message: '账户创建成功，请登录开始学习！',
      type: 'success',
      duration: 3000
    })

    // Small delay to ensure authentication state is fully set
    await new Promise(resolve => setTimeout(resolve, 50))

    // Force navigation to main dashboard with error handling
    try {
      await router.replace('/')
      console.log('Navigation to / successful after registration')
    } catch (navError) {
      console.error('Navigation error:', navError)
      // Fallback: force window redirect if router fails
      window.location.href = '/'
    }
  } catch (error) {
    // Handle validation errors (these come from element-plus validation)
    if (error.message && error.message.includes('validate')) {
      return
    }

    // Handle API errors (these come from authStore.register)
    if (error.response) {
      // Server responded with error status
      const errorMessage = error.response.data?.detail || `注册失败: ${error.response.status}`
      ElMessage.error(errorMessage)
    } else if (error.request) {
      // Request was made but no response received
      ElMessage.error('网络连接错误，请检查网络')
    } else {
      // Other errors
      ElMessage.error(error.message || '注册失败')
    }
  } finally {
    loading.value = false
  }
}

const handleForgotPassword = () => {
  ElMessage.info('忘记密码功能开发中...')
}

const onTabChange = (tabName) => {
  // Add animation or other effects when switching tabs
  console.log('Tab changed to:', tabName)
}

// Add animation when component mounts
const animateOnMount = () => {
  // Add a slight delay to allow the component to render first
  setTimeout(() => {
    const card = document.querySelector('.login-card')
    if (card) {
      card.style.opacity = '0'
      card.style.transform = 'translateY(20px)'
      
      // Animate in
      setTimeout(() => {
        card.style.transition = 'all 0.5s ease'
        card.style.opacity = '1'
        card.style.transform = 'translateY(0)'
      }, 50)
    }
  }, 100)
}

// Call animation when component mounts
import { onMounted } from 'vue'
onMounted(() => {
  animateOnMount()
})
</script>

<style scoped>
.login-bg {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px;
  position: relative;
  overflow: hidden;
}

.login-bg::before {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0) 70%);
  transform: rotate(30deg);
  z-index: 0;
}

.login-container {
  position: relative;
  z-index: 1;
  width: 100%;
  max-width: 450px;
}

.login-card {
  border: none;
  border-radius: 20px;
  overflow: hidden;
  position: relative;
  box-shadow: 0 25px 45px rgba(0, 0, 0, 0.2);
}

.login-card.glass-effect {
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid rgba(255, 255, 255, 0.18);
}

.card-header {
  text-align: center;
  padding: 30px 20px 20px;
  background: rgba(255, 255, 255, 0.1);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.logo-section {
  color: white;
  text-shadow: 0 2px 10px rgba(0,0,0,0.3);
}

.app-title {
  margin: 0 0 8px 0;
  font-size: 2.2em;
  font-weight: 700;
  background: linear-gradient(45deg, #fff, #e0e0ff);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
}

.brain-emoji {
  display: inline-block;
  transition: transform 0.3s ease;
}

.app-title:hover .brain-emoji {
  transform: scale(1.2) rotate(10deg);
}

.app-subtitle {
  margin: 0;
  font-size: 1.2em;
  opacity: 0.9;
  font-weight: 300;
}

.login-tabs {
  margin-top: 20px;
  padding: 0 25px 25px;
}

:deep(.el-tabs__header) {
  margin: 0 0 25px 0;
  padding: 0 10px;
}

:deep(.el-tabs__nav-wrap)::after {
  background-color: rgba(255, 255, 255, 0.2);
}

:deep(.el-tabs__item) {
  color: rgba(255, 255, 255, 0.85);
  font-weight: 500;
  font-size: 1.1em;
  padding: 0 20px;
}

:deep(.el-tabs__item.is-active) {
  color: white;
  font-weight: 600;
}

:deep(.el-tabs__active-bar) {
  background-color: white;
  height: 3px;
  border-radius: 2px;
}

:deep(.el-tabs__content) {
  min-height: 280px;
}

:deep(.el-form-item__label) {
  color: white !important;
  font-weight: 500;
  padding-bottom: 8px;
}

:deep(.el-input__wrapper) {
  background-color: rgba(255, 255, 255, 0.2) !important;
  border: 1px solid rgba(255, 255, 255, 0.3) !important;
  border-radius: 12px !important;
  backdrop-filter: blur(10px);
  transition: all 0.3s ease;
}

:deep(.el-input__wrapper):hover {
  background-color: rgba(255, 255, 255, 0.25) !important;
  border-color: rgba(255, 255, 255, 0.5) !important;
}

:deep(.el-input__wrapper.is-focus) {
  background-color: rgba(255, 255, 255, 0.25) !important;
  border-color: #409eff !important;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.3) !important;
}

:deep(.el-input__inner) {
  color: white;
  font-size: 1em;
}

:deep(.el-input__inner::placeholder) {
  color: rgba(255, 255, 255, 0.7);
}

:deep(.el-input__prefix) {
  color: rgba(255, 255, 255, 0.7) !important;
}

:deep(.el-checkbox__label) {
  color: white !important;
}

:deep(.el-link) {
  color: rgba(255, 255, 255, 0.9) !important;
}

:deep(.el-link):hover {
  color: white !important;
}

.remember-forgot {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.login-button, .register-button {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%) !important;
  border: none !important;
  border-radius: 12px !important;
  height: 48px !important;
  font-size: 1.1em !important;
  font-weight: 600 !important;
  letter-spacing: 1px;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
}

.login-button::after, .register-button::after {
  content: '';
  position: absolute;
  top: -50%;
  left: -50%;
  width: 200%;
  height: 200%;
  background: rgba(255, 255, 255, 0.1);
  transform: rotate(30deg);
  transition: all 0.6s ease;
  opacity: 0;
}

.login-button:hover, .register-button:hover {
  transform: translateY(-2px);
  box-shadow: 0 10px 25px rgba(0, 0, 0, 0.3) !important;
}

.login-button:hover::after, .register-button:hover::after {
  opacity: 1;
  transform: rotate(30deg) translate(20%, 20%);
}

.login-button:active, .register-button:active {
  transform: translateY(0);
}

.login-button:disabled, .register-button:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.social-login {
  text-align: center;
  margin-top: 25px;
  padding-top: 20px;
  border-top: 1px solid rgba(255, 255, 255, 0.2);
}

.divider {
  color: rgba(255, 255, 255, 0.7);
  margin-bottom: 20px;
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.9em;
}

.divider::before,
.divider::after {
  content: '';
  flex: 1;
  border-bottom: 1px solid rgba(255, 255, 255, 0.2);
}

.divider::before {
  margin-right: 15px;
}

.divider::after {
  margin-left: 15px;
}

.social-icons {
  display: flex;
  justify-content: center;
  gap: 20px;
}

.social-btn {
  width: 50px;
  height: 50px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.2) !important;
  border: 1px solid rgba(255, 255, 255, 0.3) !important;
  color: white !important;
  transition: all 0.3s ease;
}

.social-btn:hover {
  background: rgba(255, 255, 255, 0.3) !important;
  transform: translateY(-3px);
  box-shadow: 0 5px 15px rgba(0, 0, 0, 0.2);
}

.social-btn.wechat {
  background: linear-gradient(135deg, #07c160 0%, #06a95c 100%) !important;
}

.social-btn.qq {
  background: linear-gradient(135deg, #4c9beb 0%, #4489d3 100%) !important;
}

/* Animation for form validation errors */
:deep(.el-form-item.is-error .el-input__wrapper) {
  background-color: rgba(255, 0, 0, 0.1) !important;
  border-color: #ff4d4d !important;
  box-shadow: 0 0 0 2px rgba(255, 77, 77, 0.3) !important;
}

/* Loading animation enhancement */
@keyframes pulse {
  0% { box-shadow: 0 0 0 0 rgba(64, 158, 255, 0.7); }
  70% { box-shadow: 0 0 0 12px rgba(64, 158, 255, 0); }
  100% { box-shadow: 0 0 0 0 rgba(64, 158, 255, 0); }
}

:deep(.el-button.is-loading) {
  position: relative;
}

:deep(.el-button.is-loading::after) {
  content: '';
  position: absolute;
  top: -1px;
  left: -1px;
  right: -1px;
  bottom: -1px;
  border-radius: inherit;
  animation: pulse 1.5s infinite;
}

/* Responsive design */
@media (max-width: 768px) {
  .login-container {
    max-width: 95%;
    margin: 10px;
  }
  
  .app-title {
    font-size: 1.8em;
  }
  
  .app-subtitle {
    font-size: 1em;
  }
  
  :deep(.el-tabs__item) {
    font-size: 1em;
    padding: 0 15px;
  }
  
  .social-icons {
    gap: 15px;
  }
  
  .social-btn {
    width: 45px;
    height: 45px;
  }
}

/* Additional visual enhancements */
.glass-effect::before {
  content: '';
  position: absolute;
  top: -10px;
  right: -10px;
  bottom: -10px;
  left: -10px;
  background: linear-gradient(135deg, rgba(255,255,255,0.1), rgba(255,255,255,0.05));
  z-index: -1;
  border-radius: 25px; /* Slightly larger than card for effect */
  filter: blur(10px);
}
</style>