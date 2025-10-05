import { defineStore } from 'pinia'
import { ref } from 'vue'
import api from '../services/api'

export const useWordStore = defineStore('word', () => {
  const words = ref([])
  const dueWords = ref([])
  const currentWord = ref(null)
  const currentIndex = ref(0)
  const sessionWords = ref([])
  const learningMode = ref('flashcard')
  const direction = ref('en2zh')
  
  const fetchWords = async (level = null) => {
    try {
      const params = level ? { level } : {}
      const response = await api.get('/words', { params })
      words.value = response.data
      return response.data
    } catch (error) {
      throw new Error('获取单词失败')
    }
  }

  const fetchDueWords = async () => {
    try {
      const response = await api.get('/study/due')
      dueWords.value = response.data
      sessionWords.value = [...response.data]
      return response.data
    } catch (error) {
      throw new Error('获取待学习单词失败')
    }
  }

  const submitStudySession = async (wordId, quality, timeSpent = 0) => {
    try {
      const response = await api.post('/study/submit', {
        word_id: wordId,
        quality,
        time_spent: timeSpent
      })
      return response.data
    } catch (error) {
      throw new Error('提交学习结果失败')
    }
  }

  const importWords = async (file) => {
    try {
      const formData = new FormData()
      formData.append('file', file)
      const response = await api.post('/words/import', formData, {
        headers: {
          'Content-Type': 'multipart/form-data'
        }
      })
      return response.data
    } catch (error) {
      throw new Error(error.response?.data?.detail || '导入单词失败')
    }
  }

  const createWord = async (wordData) => {
    try {
      const response = await api.post('/words', wordData)
      return response.data
    } catch (error) {
      throw new Error('创建单词失败')
    }
  }

  const nextWord = () => {
    if (currentIndex.value < sessionWords.value.length) {
      currentWord.value = sessionWords.value[currentIndex.value]
      currentIndex.value++
      return currentWord.value
    }
    return null
  }

  const startNewSession = async () => {
    await fetchDueWords()
    currentIndex.value = 0
    if (sessionWords.value.length > 0) {
      currentWord.value = sessionWords.value[0]
      currentIndex.value = 1
    }
  }

  const toggleDirection = () => {
    direction.value = direction.value === 'en2zh' ? 'zh2en' : 'en2zh'
  }

  const setLearningMode = (mode) => {
    learningMode.value = mode
  }

  return {
    words,
    dueWords,
    currentWord,
    currentIndex,
    sessionWords,
    learningMode,
    direction,
    fetchWords,
    fetchDueWords,
    submitStudySession,
    importWords,
    createWord,
    nextWord,
    startNewSession,
    toggleDirection,
    setLearningMode
  }
})