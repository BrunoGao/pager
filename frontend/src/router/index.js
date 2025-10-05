import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'
import Login from '../views/Login.vue'
import Register from '../views/Register.vue'
import Learning from '../views/Learning.vue'
import Statistics from '../views/Statistics.vue'
import WordManagement from '../views/WordManagement.vue'
import MainDashboard from '../views/MainDashboard.vue'
import SubjectPapers from '../views/SubjectPapers.vue'
import PaperDetail from '../views/PaperDetail.vue'
import PaperViewer from '../views/PaperViewer.vue'
import MistakeReview from '../views/MistakeReview.vue'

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
    path: '/words',
    name: 'WordLearning',
    component: Learning,
    meta: { requiresAuth: true }
  },
  {
    path: '/learning',
    name: 'Learning',
    component: Learning,
    meta: { requiresAuth: true }
  },
  {
    path: '/statistics',
    name: 'Statistics',
    component: Statistics,
    meta: { requiresAuth: true }
  },
  {
    path: '/word-management',
    name: 'WordManagement',
    component: WordManagement,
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