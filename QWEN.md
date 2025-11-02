# 学习助手 Pro (WordMaster Pro) 项目指南

## 项目概述

这是一个基于 FastAPI + Vue3 的智能试卷管理与学习跟踪系统，支持PDF试卷智能解析、题目自动提取、错题管理和学习统计等功能。

### 核心功能

1. **智能试卷管理**
   - PDF试卷上传和预览
   - 多学科试卷分类管理（数学、语文、英语等）
   - 试卷信息自动识别和标注

2. **题目智能提取**
   - AI驱动的PDF文本层解析，速度快准确率高（95%+）
   - OCR备份解析，处理扫描版PDF
   - 自动识别题目类型（选择题、填空题、解答题等）
   - 智能提取题目图片（几何图形、函数图像等）
   - 数学符号自动修复和优化

3. **错题管理系统**
   - 智能错题收集和分类
   - 艾宾浩斯遗忘曲线复习提醒
   - 个性化学习计划生成
   - 错题复习统计和进度跟踪

4. **学习数据分析**
   - 详细的学习进度统计
   - 多维度数据可视化
   - 学科强弱项分析
   - 学习效率评估

### 技术栈

- **后端**: FastAPI, SQLAlchemy, JWT, Pydantic
- **前端**: Vue 3, Element Plus, Pinia, Vite
- **数据库**: SQLite (可升级到 PostgreSQL/MySQL)
- **PDF处理**: PyMuPDF (fitz), OCR技术

## 项目结构

```
pager/
├── backend/                 # 后端服务
│   ├── main.py             # 主应用文件
│   ├── requirements.txt    # Python依赖
│   ├── pdf_splitter_hybrid.py  # PDF拆分器
│   ├── pdf_exam_parser_enhanced.py  # PDF解析器
│   ├── pdf_image_extractor.py  # PDF图片提取器
│   ├── create_admin.py     # 管理员创建脚本
│   ├── migrate_db.py       # 数据库迁移脚本
│   └── initial_words.csv   # 初始词汇
├── frontend/                # 前端应用
│   ├── package.json        # 前端依赖
│   ├── src/                # 源代码
│   ├── vite.config.js      # Vite构建配置
│   └── index.html          # 构建入口
├── start.sh               # 启动脚本
├── stop.sh                # 停止脚本
├── status.sh              # 状态检查脚本
└── README.md              # 项目说明
```

## 数据库模型

### 主要实体
- **User**: 用户信息
- **Word**: 词汇表
- **UserWordProgress**: 用户词汇学习进度 (使用SM-2算法)
- **Paper**: 试卷信息
- **Mistake**: 错题信息
- **ReviewLog**: 复习记录
- **Question**: 题目信息
- **QuestionCollection**: 题集

### 学习算法
- **SM-2 间隔重复算法**: 个性化复习间隔
- **Leitner系统**: 用于错题复习提醒

## 运行和部署

### 开发环境启动

**后端启动:**
```bash
cd backend
pip install -r requirements.txt
python main.py
```
后端将在 `http://0.0.0.0:8888` 启动

**前端启动:**
```bash
cd frontend
npm install
npm run dev
```
前端将在 `http://localhost:3000` 启动

### 使用启动脚本
```bash
# 启动服务
./start.sh

# 停止服务
./stop.sh

# 检查状态
./status.sh
```

### 生产环境部署

**Docker部署:**
```yaml
version: '3.8'
services:
  backend:
    build: ./backend
    ports:
      - "8000:8000"
    volumes:
      - ./data:/app/data
    environment:
      - DATABASE_URL=sqlite:///./data/wordmaster.db
  
  frontend:
    build: ./frontend
    ports:
      - "3000:3000"
    depends_on:
      - backend
```

## API 接口

### 认证接口
- `POST /api/auth/register` - 用户注册
- `POST /api/auth/login` - 用户登录

### 词汇接口
- `GET /api/words` - 获取词汇列表
- `POST /api/words` - 创建词汇
- `POST /api/words/import` - 导入词汇 (CSV/JSON)

### 学习接口
- `GET /api/study/due` - 获取今日待学习词汇
- `POST /api/study/submit` - 提交学习结果

### 试卷接口
- `POST /api/papers` - 创建试卷
- `GET /api/papers` - 获取试卷列表
- `POST /api/papers/{paper_id}/split` - 拆分试卷PDF，提取题目

### 错题接口
- `POST /api/mistakes` - 创建错题
- `GET /api/mistakes` - 获取错题列表
- `POST /api/mistakes/{mistake_id}/review` - 提交错题复习结果

### 题目接口
- `POST /api/questions` - 创建题目
- `GET /api/questions` - 获取题目列表
- `DELETE /api/questions/{question_id}` - 删除题目

## PDF处理流程

系统使用混合PDF处理策略：

1. **文本层解析**: 优先使用增强文本解析（速度快，准确率高）
2. **OCR备份**: 用于扫描版PDF或文本层质量差的情况
3. **智能图片提取**: 自动关联题目与图片

## 开发惯例

### 后端开发
- 使用Pydantic进行数据验证
- 使用SQLAlchemy进行数据库操作
- JWT认证
- 遵循FastAPI异步编程模式

### 前端开发
- Vue 3 Composition API
- Element Plus UI组件库
- Pinia状态管理
- Vite构建工具

### 代码规范
- Python: 遵循PEP 8规范
- JavaScript: 使用ES6+语法
- 代码注释: 关键函数和类需添加注释

## 性能优化

- **超快解析速度**: 0.01秒完成一页试卷解析
- **高准确率**: 文本识别准确率95%+
- **智能缓存**: 词汇学习状态缓存
- **数据库索引**: 优化查询性能

## 安全建议

1. **修改默认密钥**: 将 `SECRET_KEY` 改为生产环境强密钥
2. **CORS配置**: 限制具体域名而非允许所有域名
3. **HTTPS部署**: 使用SSL证书
4. **数据库安全**: 定期备份，访问控制

## 扩展功能

### 已实现功能
- 响应式设计支持移动端
- 语音朗读 (TTS) 功能
- 快捷键支持
- 离线缓存 (PWA)

### 可扩展方向
- 多语言支持
- AI题目解析和难度评估
- 社交学习功能
- 更多学习模式

## 故障排除

常见问题:
- 端口被占用: 检查并关闭占用端口的进程
- 依赖安装失败: 确认Python/Node.js版本兼容性
- PDF解析失败: 检查PDF文件格式和权限
- 数据库连接错误: 检查数据库路径和权限

## 版本控制

- 主分支: `main` - 稳定版本
- 开发分支: `develop` - 开发中功能
- 功能分支: `feature/xxx` - 新功能开发
- 修复分支: `hotfix/xxx` - 紧急修复