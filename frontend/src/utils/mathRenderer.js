/**
 * 数学公式渲染工具
 * 支持基础的数学符号和表达式渲染
 */

// 数学符号映射
const MATH_SYMBOLS = {
  '△': '△',
  '∠': '∠',
  '⊙': '⊙',
  '⊥': '⊥',
  '∥': '∥',
  '∝': '∝',
  '∞': '∞',
  '∑': '∑',
  '∏': '∏',
  '∫': '∫',
  '√': '√',
  '±': '±',
  '×': '×',
  '÷': '÷',
  '≈': '≈',
  '≠': '≠',
  '≤': '≤',
  '≥': '≥',
  '∈': '∈',
  '∉': '∉',
  '⊂': '⊂',
  '⊃': '⊃',
  '∪': '∪',
  '∩': '∩'
}

// 数学术语映射
const MATH_TERMS = {
  '函数': '函数',
  '图像': '图像',
  '坐标': '坐标',
  '直角坐标系': '直角坐标系',
  '对称': '对称',
  '面积': '面积',
  '距离': '距离',
  '长度': '长度',
  '角度': '角度',
  '方程': '方程',
  '不等式': '不等式',
  '三角形': '三角形',
  '四边形': '四边形',
  '平行四边形': '平行四边形',
  '菱形': '菱形',
  '正方形': '正方形',
  '矩形': '矩形'
}

/**
 * 渲染数学公式
 * @param {string} text - 原始文本
 * @returns {string} 渲染后的HTML
 */
export function renderMathFormula(text) {
  if (!text) return ''

  let result = text

  // 1. 处理数学符号
  Object.keys(MATH_SYMBOLS).forEach(symbol => {
    const regex = new RegExp(escapeRegExp(symbol), 'g')
    result = result.replace(regex, `<span class="math-symbol">${MATH_SYMBOLS[symbol]}</span>`)
  })

  // 2. 处理分数 (a/b)
  result = result.replace(/(\d+)\s*\/\s*(\d+)/g, (match, numerator, denominator) => {
    return `<span class="fraction">
      <span class="numerator">${numerator}</span>
      <span class="fraction-bar"></span>
      <span class="denominator">${denominator}</span>
    </span>`
  })

  // 3. 处理上标
  result = result.replace(/\^(\w+)/g, (match, exponent) => {
    return `<sup class="superscript">${exponent}</sup>`
  })

  // 4. 处理下标
  result = result.replace(/_(\w+)/g, (match, subscript) => {
    return `<sub class="subscript">${subscript}</sub>`
  })

  // 5. 处理平方和立方
  result = result.replace(/(\w+)\²/g, '$1<sup>2</sup>')
  result = result.replace(/(\w+)\³/g, '$1<sup>3</sup>')

  // 6. 处理数学术语
  Object.keys(MATH_TERMS).forEach(term => {
    const regex = new RegExp(escapeRegExp(term), 'g')
    result = result.replace(regex, `<span class="math-term">${MATH_TERMS[term]}</span>`)
  })

  // 7. 处理坐标点 (A, B) -> A(2, 3)
  result = result.replace(/([A-Z])\(([^)]+)\)/g, (match, letter, coords) => {
    const formattedCoords = coords.replace(/\s*,\s*/, ', ')
    return `<span class="coordinate-point">
      <span class="point-label">${letter}</span>
      <span class="point-coords">(${formattedCoords})</span>
    </span>`
  })

  // 8. 处理括号内的表达式
  result = result.replace(/\(([^)]+)\)/g, (match, content) => {
    // 如果不是坐标点，则作为普通表达式处理
    if (!content.match(/^-?\d+\.?\d*\s*,\s*-?\d+\.?\d*$/)) {
      return `<span class="math-expression">(${content})</span>`
    }
    return match
  })

  return result
}

/**
 * 渲染子题
 * @param {string} text - 包含子题的文本
 * @returns {string} 渲染后的HTML
 */
export function renderSubQuestions(text) {
  if (!text) return ''

  return text.replace(/\((\d+)\)([^()]*?)(?=\(\d+\)|$)/g, (match, num, content) => {
    return `<div class="sub-question">
      <div class="sub-question-number">(${num})</div>
      <div class="sub-question-content">${renderMathFormula(content.trim())}</div>
    </div>`
  })
}

/**
 * 格式化完整题目文本
 * @param {string} text - 题目文本
 * @returns {string} 格式化后的HTML
 */
export function formatQuestionText(text) {
  if (!text) return ''

  let result = text

  // 1. 移除题号前缀
  result = result.replace(/^\d+\s*[.)．、]\s*/, '')

  // 2. 移除分值信息
  result = result.replace(/^\d+\.?\d*\s*分[：:]\s*/, '')

  // 3. 处理子题
  result = renderSubQuestions(result)

  // 4. 处理数学公式
  result = renderMathFormula(result)

  // 5. 处理换行
  result = result.replace(/\n/g, '<br>')

  // 6. 处理多个空格
  result = result.replace(/\s+/g, ' ')

  return result
}

/**
 * 转义正则表达式特殊字符
 * @param {string} string - 要转义的字符串
 * @returns {string} 转义后的字符串
 */
function escapeRegExp(string) {
  return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
}

/**
 * 检测题目类型
 * @param {Object} question - 题目对象
 * @returns {string} 题目类型
 */
export function detectQuestionType(question) {
  const text = question.question_content || question.text || ''

  // 选择题检测
  if (question.options && Object.keys(question.options).length > 0) {
    return 'choice'
  }

  // 填空题检测
  if (text.includes('___') || text.includes('____') || text.includes('填空')) {
    return 'fill_blank'
  }

  // 解答题检测
  if (text.includes('解方程') || text.includes('计算') || text.includes('化简') || text.includes('求')) {
    return 'solve'
  }

  // 证明题检测
  if (text.includes('证明') || text.includes('求证')) {
    return 'prove'
  }

  // 问答题检测
  if (text.includes('为什么') || text.includes('请说明') || text.includes('分析')) {
    return 'essay'
  }

  // 默认类型
  return 'general'
}

/**
 * 生成题号导航HTML
 * @param {Array} questions - 题目列表
 * @returns {string} 导航HTML
 */
export function generateQuestionNav(questions) {
  if (!questions || questions.length === 0) return ''

  const navItems = questions.map((q, index) => {
    const number = q.question_number || (index + 1)
    return `<a href="#question-${number}" class="nav-item" data-question="${number}">${number}</a>`
  }).join('')

  return `<div class="question-nav">
    <div class="nav-label">快速导航：</div>
    <div class="nav-items">${navItems}</div>
  </div>`
}