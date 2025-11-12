import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'
import Login from '../views/Login.vue'
import Register from '../views/Register.vue'
import Statistics from '../views/Statistics.vue'
import MainDashboard from '../views/DashboardEnhanced.vue'
import SubjectPapers from '../views/PaperManagementEnhanced.vue'
import PaperDetail from '../views/PaperDetailEnhanced.vue'
import PaperViewer from '../views/PaperViewerEnhanced.vue'
import MistakeReview from '../views/ReviewEnhanced.vue'

const routes = [
  {
    path: '/',
    name: 'MainDashboard',
    component: MainDashboard,
    meta: { requiresAuth: true }
  },
  {
    path: '/dashboard',
    redirect: '/'
  },
  {
    path: '/subjects/:subject',
    name: 'SubjectPapers',
    component: SubjectPapers,
    meta: { requiresAuth: true }
  },
  {
    path: '/papers/:id',
    name: 'PaperDetail',
    component: PaperDetail,
    meta: { requiresAuth: true }
  },
  {
    path: '/papers/:id/view',
    name: 'PaperViewer',
    component: PaperViewer,
    meta: { requiresAuth: true }
  },
  {
    path: '/review',
    name: 'MistakeReview',
    component: MistakeReview,
    meta: { requiresAuth: true }
  },
  {
    path: '/review/today',
    name: 'TodayReview',
    component: MistakeReview,
    meta: { requiresAuth: true }
  },
  {
    path: '/statistics',
    name: 'Statistics',
    component: Statistics,
    meta: { requiresAuth: true }
  },
  {
    path: '/login',
    name: 'Login',
    component: Login
  },
  {
    path: '/register',
    name: 'Register',
    component: Register
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()
  
  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    next('/login')
  } else if (to.path === '/login' && authStore.isAuthenticated) {
    next('/')
  } else {
    next()
  }
})

export default router