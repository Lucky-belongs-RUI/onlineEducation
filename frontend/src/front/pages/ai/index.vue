<template>
  <div class="fe-container fe-page agent-page">
    <!-- 未登录 -->
    <div v-if="!Token" class="fe-panel agent-gate">
      <strong>登录后才能和智能体对话</strong>
      <p>会话按账号保存，登录后可以随时回来接着聊。</p>
      <el-button type="primary" @click="router.push('/login')">去登录</el-button>
    </div>

    <div v-else class="agent-shell">
      <!-- 会话列表 -->
      <aside class="agent-side">
        <button class="agent-new" :disabled="creating" @click="createThread()">
          <span class="plus">+</span>{{ creating ? '创建中…' : '新建对话' }}
        </button>

        <div class="agent-side-label">历史会话</div>

        <div class="agent-sessions">
          <div v-if="loadingThreads" class="agent-side-empty">加载中…</div>
          <div v-else-if="!threads.length" class="agent-side-empty">还没有会话，直接提问就会自动新建</div>
          <div
            v-for="item in threads"
            :key="item.id"
            class="agent-session"
            :class="{ 'is-active': item.id === activeId }"
            @click="selectThread(item)"
          >
            <div class="agent-session-main">
              <span class="agent-session-title">{{ item.title }}</span>
              <span class="agent-session-time">{{ formatTime(item.updated_at) }}</span>
            </div>
            <div class="agent-session-ops">
              <a @click.stop="renameThread(item)">重命名</a>
              <a class="is-danger" @click.stop="removeThread(item)">删除</a>
            </div>
          </div>
        </div>

        <div class="agent-side-foot">
          <span class="agent-side-foot-title">它能做什么</span>
          <p>按方向与预算选课、讲清上课时间与名额、说明课件与订单规则。</p>
        </div>
      </aside>

      <!-- 对话区 -->
      <section class="agent-chat">
        <header class="agent-chat-head">
          <span class="agent-chat-title">{{ activeThread?.title || '新对话' }}</span>
          <span class="agent-chat-hint">{{ activeId ? '上下文已保留，可以接着问' : '发送第一条消息后自动创建会话' }}</span>
        </header>

        <div ref="listRef" class="agent-msgs">
          <!-- 空态 -->
          <div v-if="!messages.length" class="agent-welcome">
            <div class="agent-welcome-mark">课</div>
            <strong>你好，我是课栈的购课顾问</strong>
            <p>可以帮你按方向、预算和上课形式挑课，也能回答上课时间、名额、课件和订单的问题。</p>
            <div class="agent-welcome-tags">
              <span v-for="(q, i) in quickQuestions" :key="i" class="fe-chip" @click="send(q)">{{ q }}</span>
            </div>
          </div>

          <div v-for="(msg, index) in messages" :key="index" class="agent-row" :class="`is-${msg.role}`">
            <div class="agent-avatar" :class="`is-${msg.role}`">{{ msg.role === 'user' ? '我' : 'AI' }}</div>
            <div class="agent-bubble-wrap">
              <div class="agent-bubble" :class="{ 'is-error': msg.role === 'error' }">
                <template v-if="msg.content">
                  <p v-for="(line, li) in msg.content.split('\n')" :key="li" class="agent-line">
                    <template v-for="(seg, si) in segments(line)" :key="si">
                      <a v-if="seg.type === 'link'" class="agent-link" @click.prevent="openLink(seg.href)">{{ seg.text }}</a>
                      <strong v-else-if="seg.type === 'bold'">{{ seg.text }}</strong>
                      <code v-else-if="seg.type === 'code'" class="agent-code">{{ seg.text }}</code>
                      <span v-else>{{ seg.text }}</span>
                    </template>
                  </p>
                </template>
                <span v-else-if="pending" class="agent-typing"><i /><i /><i /></span>
              </div>
              <span v-if="msg.time" class="agent-time">{{ msg.time }}</span>
            </div>
          </div>
        </div>

        <div v-if="messages.length" class="agent-quick">
          <span v-for="(q, i) in followQuestions" :key="i" class="fe-chip" @click="send(q)">{{ q }}</span>
        </div>

        <div class="agent-composer">
          <el-input
            v-model="draft"
            type="textarea"
            :rows="3"
            resize="none"
            maxlength="500"
            placeholder="例如：预算 1000 以内，想学前端，有什么线上课？"
            @keydown.enter.exact.prevent="send()"
          />
          <div class="agent-composer-foot">
            <span class="agent-composer-hint">Enter 发送 · Shift + Enter 换行</span>
            <el-button type="primary" :loading="pending" :disabled="!draft.trim() || pending" @click="send()">
              发送
            </el-button>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'

interface ChatThread {
  id: string
  title: string
  created_at: string
  updated_at: string
}

interface ChatMessage {
  role: 'user' | 'assistant' | 'error'
  content: string
  time: string
}

interface Segment {
  type: 'text' | 'link' | 'bold' | 'code'
  text: string
  href?: string
}

/** 智能体服务地址：默认走 Vite 代理，部署时可用 VITE_AGENT_BASE 指向真实域名 */
const AGENT_BASE = (((import.meta as any).env || {}).VITE_AGENT_BASE as string) || '/agent-api'

const router = useRouter()

const Token = ref(localStorage.getItem('frontToken') || '')
const userId = ref(localStorage.getItem('frontUserid') || '')

const threads = ref<ChatThread[]>([])
const activeId = ref('')
const messages = ref<ChatMessage[]>([])
const draft = ref('')
const pending = ref(false)
const creating = ref(false)
const loadingThreads = ref(false)
const listRef = ref<HTMLElement>()

const quickQuestions = [
  '预算 1000 以内，想学前端',
  '线下集训营什么时候上课？',
  '零基础适合先学哪门？',
  '课件怎么下载？'
]

const followQuestions = ['还有名额吗？', '这门课包含哪些课件？', '有便宜一点的吗？']

const activeThread = computed(() => threads.value.find((t) => t.id === activeId.value) || null)

function now() {
  const d = new Date()
  const pad = (n: number) => String(n).padStart(2, '0')
  return `${pad(d.getHours())}:${pad(d.getMinutes())}`
}

function formatTime(value: string) {
  if (!value) return ''
  const d = new Date(value.replace(' ', 'T'))
  if (Number.isNaN(d.getTime())) return value
  const sameDay = new Date().toDateString() === d.toDateString()
  const pad = (n: number) => String(n).padStart(2, '0')
  return sameDay ? `${pad(d.getHours())}:${pad(d.getMinutes())}` : `${d.getMonth() + 1}/${d.getDate()}`
}

/** 把模型输出拆成可点击链接 / 加粗 / 行内代码 */
function segments(line: string): Segment[] {
  const result: Segment[] = []
  const pattern = /\[([^\]]+)\]\(([^)]+)\)|\*\*([^*]+)\*\*|`([^`]+)`/g
  let last = 0
  let match: RegExpExecArray | null
  while ((match = pattern.exec(line))) {
    if (match.index > last) result.push({ type: 'text', text: line.slice(last, match.index) })
    if (match[1] && match[2]) result.push({ type: 'link', text: match[1], href: match[2] })
    else if (match[3]) result.push({ type: 'bold', text: match[3] })
    else if (match[4]) result.push({ type: 'code', text: match[4] })
    last = match.index + match[0].length
  }
  if (last < line.length) result.push({ type: 'text', text: line.slice(last) })
  return result.length ? result : [{ type: 'text', text: line }]
}

function openLink(href?: string) {
  if (!href) return
  if (href.startsWith('/index')) router.push(href)
  else window.open(href, '_blank')
}

function scrollToBottom() {
  nextTick(() => {
    const el = listRef.value
    if (el) el.scrollTop = el.scrollHeight
  })
}

function apiHeaders() {
  return { 'Content-Type': 'application/json', 'x-user-id': userId.value || '0' }
}

async function loadThreads() {
  loadingThreads.value = true
  try {
    const res = await fetch(`${AGENT_BASE}/api/v1/chat-threads`, { headers: apiHeaders() })
    if (!res.ok) throw new Error(String(res.status))
    threads.value = await res.json()
  } catch (e) {
    /* 服务不可用时列表为空，界面已有提示 */
  } finally {
    loadingThreads.value = false
  }
}

async function createThread(silent = false): Promise<string> {
  creating.value = true
  try {
    const res = await fetch(`${AGENT_BASE}/api/v1/chat-threads`, {
      method: 'POST',
      headers: apiHeaders(),
      body: JSON.stringify({ title: '新会话' })
    })
    if (!res.ok) throw new Error(String(res.status))
    const thread: ChatThread = await res.json()
    threads.value.unshift(thread)
    activeId.value = thread.id
    messages.value = []
    if (!silent) ElMessage.success('已新建对话')
    return thread.id
  } catch (e) {
    ElMessage.error('新建会话失败，请确认智能体服务已启动')
    return ''
  } finally {
    creating.value = false
  }
}

async function selectThread(thread: ChatThread) {
  if (pending.value) {
    ElMessage.warning('当前回复还没结束，稍等一下')
    return
  }
  if (thread.id === activeId.value) return
  activeId.value = thread.id
  messages.value = []
  try {
    const res = await fetch(`${AGENT_BASE}/api/v1/chat-threads/${thread.id}/messages`, { headers: apiHeaders() })
    if (!res.ok) throw new Error(String(res.status))
    const data = await res.json()
    messages.value = (data.messages || []).map((m: any) => ({
      role: m.role === 'user' ? 'user' : 'assistant',
      content: m.content,
      time: ''
    }))
    scrollToBottom()
  } catch (e) {
    ElMessage.error('加载会话记录失败')
  }
}

async function renameThread(thread: ChatThread) {
  try {
    const { value } = await ElMessageBox.prompt('给这个会话起个名字', '重命名', {
      inputValue: thread.title,
      confirmButtonText: '保存',
      cancelButtonText: '取消',
      inputValidator: (v: string) => (v && v.trim() ? true : '名称不能为空')
    })
    const res = await fetch(`${AGENT_BASE}/api/v1/chat-threads/${thread.id}`, {
      method: 'PATCH',
      headers: apiHeaders(),
      body: JSON.stringify({ title: value.trim() })
    })
    if (!res.ok) throw new Error(String(res.status))
    const updated = await res.json()
    thread.title = updated.title
    ElMessage.success('已重命名')
  } catch (e) {
    if (e !== 'cancel' && e !== 'close') ElMessage.error('重命名失败')
  }
}

async function removeThread(thread: ChatThread) {
  try {
    await ElMessageBox.confirm('删除后该会话的历史消息也会一并清除，确定删除？', '删除会话', {
      confirmButtonText: '删除',
      cancelButtonText: '取消',
      type: 'warning'
    })
  } catch (e) {
    return
  }
  try {
    const res = await fetch(`${AGENT_BASE}/api/v1/chat-threads/${thread.id}`, {
      method: 'DELETE',
      headers: apiHeaders()
    })
    if (!res.ok && res.status !== 204) throw new Error(String(res.status))
    threads.value = threads.value.filter((t) => t.id !== thread.id)
    if (activeId.value === thread.id) {
      activeId.value = ''
      messages.value = []
    }
    ElMessage.success('已删除会话')
  } catch (e) {
    ElMessage.error('删除失败')
  }
}

async function send(text?: string) {
  const content = (text ?? draft.value).trim()
  if (!content || pending.value) return
  if (!userId.value) {
    ElMessage.warning('登录状态已失效，请重新登录')
    router.push('/login')
    return
  }

  // 没有会话时先建一个，保证提问即可开始
  if (!activeId.value) {
    const id = await createThread(true)
    if (!id) return
  }

  const threadId = activeId.value
  draft.value = ''
  messages.value.push({ role: 'user', content, time: now() })
  messages.value.push({ role: 'assistant', content: '', time: '' })
  const replyIndex = messages.value.length - 1
  pending.value = true
  scrollToBottom()

  let acc = ''
  const patch = (text: string) => {
    messages.value[replyIndex] = { role: 'assistant', content: text, time: '' }
    scrollToBottom()
  }

  try {
    const res = await fetch(`${AGENT_BASE}/api/v1/chat`, {
      method: 'POST',
      headers: apiHeaders(),
      body: JSON.stringify({ thread_id: threadId, message: content })
    })
    if (!res.ok || !res.body) throw new Error(String(res.status))

    const reader = res.body.getReader()
    const decoder = new TextDecoder()
    let buffer = ''

    while (true) {
      const { value, done } = await reader.read()
      if (done) break
      buffer += decoder.decode(value, { stream: true })
      const lines = buffer.split('\n')
      buffer = lines.pop() || ''
      for (const line of lines) {
        if (!line.trim()) continue
        let evt: any
        try {
          evt = JSON.parse(line)
        } catch (e) {
          continue
        }
        if (evt.event === 'message') {
          acc += evt.data
          patch(acc)
        } else if (evt.event === 'error') {
          acc += (acc ? '\n' : '') + evt.data
          messages.value[replyIndex] = { role: 'error', content: acc, time: now() }
          acc = ''
        }
      }
    }

    if (acc) messages.value[replyIndex] = { role: 'assistant', content: acc, time: now() }
    else if (!messages.value[replyIndex].content) {
      messages.value[replyIndex] = { role: 'error', content: '这次没有拿到回复，请再问一次。', time: now() }
    }

    // 首轮对话后标题会被自动改写，刷新一下列表
    loadThreads()
  } catch (e) {
    messages.value[replyIndex] = {
      role: 'error',
      content: '智能体服务暂时不可用，请确认 FastAPI 服务已在 8001 端口启动。',
      time: now()
    }
  } finally {
    pending.value = false
    scrollToBottom()
  }
}

onMounted(async () => {
  if (!Token.value) return
  await loadThreads()
  // 默认打开最近一次会话，没有会话时显示欢迎页，提问即自动创建
  if (threads.value.length && !activeId.value) {
    await selectThread(threads.value[0])
  }
})
</script>

<style scoped>
.agent-gate {
  padding: 48px 24px;
  text-align: center;
}

.agent-gate strong {
  font-size: 15px;
}

.agent-gate p {
  margin: 8px 0 18px;
  font-size: 13px;
  color: var(--fe-text-muted);
}

.agent-shell {
  display: grid;
  grid-template-columns: 250px minmax(0, 1fr);
  gap: 20px;
  align-items: stretch;
  /* 撑满导航条以下的可视高度，窗口缩放时随之拉伸 */
  height: calc(100vh - var(--fe-header-h) - 14px);
  min-height: 480px;
}

/* ---------- 会话列表 ---------- */
.agent-side {
  border: 1px solid var(--fe-border);
  background: #fff;
  display: flex;
  flex-direction: column;
  min-height: 0;
}

.agent-new {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  margin: 12px;
  padding: 10px 0;
  font-size: 13px;
  color: #fff;
  background: var(--fe-primary);
  border: 0;
  cursor: pointer;
  transition: opacity 0.2s ease;
}

.agent-new:hover:not(:disabled) {
  opacity: 0.86;
}

.agent-new:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.agent-new .plus {
  font-size: 15px;
  line-height: 1;
}

.agent-side-label {
  padding: 0 14px 8px;
  font-size: 11px;
  letter-spacing: 1px;
  color: var(--fe-text-subtle);
}

.agent-sessions {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  padding: 0 8px 8px;
}

.agent-side-empty {
  padding: 14px 8px;
  font-size: 12px;
  line-height: 1.7;
  color: var(--fe-text-subtle);
}

.agent-session {
  padding: 9px 10px;
  border: 1px solid transparent;
  cursor: pointer;
  transition: background 0.16s ease, border-color 0.16s ease;
}

.agent-session:hover {
  background: var(--fe-bg-muted);
}

.agent-session.is-active {
  background: var(--fe-bg-muted);
  border-color: var(--fe-border);
}

.agent-session-main {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 8px;
}

.agent-session-title {
  font-size: 13px;
  color: var(--fe-text);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.agent-session-time {
  flex: none;
  font-size: 11px;
  color: var(--fe-text-subtle);
  font-variant-numeric: tabular-nums;
}

.agent-session-ops {
  display: none;
  gap: 10px;
  margin-top: 6px;
  font-size: 11px;
}

.agent-session:hover .agent-session-ops,
.agent-session.is-active .agent-session-ops {
  display: flex;
}

.agent-session-ops a {
  color: var(--fe-text-muted);
  cursor: pointer;
}

.agent-session-ops a:hover {
  color: var(--fe-text);
}

.agent-session-ops a.is-danger:hover {
  color: #d14343;
}

.agent-side-foot {
  padding: 12px 14px 14px;
  border-top: 1px solid var(--fe-border);
}

.agent-side-foot-title {
  font-size: 11px;
  letter-spacing: 1px;
  color: var(--fe-text-subtle);
}

.agent-side-foot p {
  margin: 6px 0 0;
  font-size: 12px;
  line-height: 1.7;
  color: var(--fe-text-muted);
}

/* ---------- 对话区 ---------- */
.agent-chat {
  display: flex;
  flex-direction: column;
  min-height: 0;
  border: 1px solid var(--fe-border);
  background: #fff;
}

.agent-chat-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 16px;
  padding: 12px 20px;
  border-bottom: 1px solid var(--fe-border);
}

.agent-chat-title {
  font-size: 14px;
  font-weight: 600;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.agent-chat-hint {
  flex: none;
  font-size: 11px;
  color: var(--fe-text-subtle);
}

.agent-msgs {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  padding: 20px;
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.agent-welcome {
  margin: auto;
  max-width: 420px;
  text-align: center;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
}

.agent-welcome-mark {
  width: 44px;
  height: 44px;
  display: grid;
  place-items: center;
  font-size: 16px;
  font-weight: 600;
  color: #fff;
  background: var(--fe-primary);
}

.agent-welcome strong {
  font-size: 15px;
}

.agent-welcome p {
  margin: 0;
  font-size: 13px;
  line-height: 1.8;
  color: var(--fe-text-muted);
}

.agent-welcome-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  justify-content: center;
  margin-top: 6px;
}

.agent-welcome-tags .fe-chip {
  cursor: pointer;
}

.agent-row {
  display: flex;
  gap: 10px;
  align-items: flex-start;
}

.agent-row.is-user {
  flex-direction: row-reverse;
}

.agent-avatar {
  flex: none;
  width: 28px;
  height: 28px;
  display: grid;
  place-items: center;
  font-size: 11px;
  font-weight: 600;
  border: 1px solid var(--fe-border);
  color: var(--fe-text-muted);
  background: #fff;
}

.agent-avatar.is-assistant {
  color: #fff;
  background: var(--fe-primary);
  border-color: var(--fe-primary);
}

.agent-bubble-wrap {
  display: flex;
  flex-direction: column;
  gap: 5px;
  max-width: 78%;
}

.agent-row.is-user .agent-bubble-wrap {
  align-items: flex-end;
}

.agent-bubble {
  padding: 11px 14px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-muted);
  font-size: 13.5px;
  line-height: 1.85;
  color: var(--fe-text);
  word-break: break-word;
}

.agent-bubble.is-error {
  border-color: #f0c9c9;
  background: #fdf5f5;
  color: #a33;
}

.agent-row.is-user .agent-bubble {
  background: var(--fe-primary);
  border-color: var(--fe-primary);
  color: #fff;
}

.agent-line {
  margin: 0;
}

.agent-line + .agent-line {
  margin-top: 4px;
}

.agent-link {
  color: var(--fe-text);
  border-bottom: 1px solid var(--fe-primary);
  cursor: pointer;
}

.agent-row.is-user .agent-link {
  color: #fff;
  border-bottom-color: rgba(255, 255, 255, 0.6);
}

.agent-code {
  padding: 1px 5px;
  font-size: 12px;
  background: rgba(13, 13, 13, 0.06);
}

.agent-typing {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 0;
}

.agent-typing i {
  width: 5px;
  height: 5px;
  background: var(--fe-text-subtle);
  border-radius: 50%;
  animation: agent-blink 1.2s infinite ease-in-out;
}

.agent-typing i:nth-child(2) {
  animation-delay: 0.2s;
}

.agent-typing i:nth-child(3) {
  animation-delay: 0.4s;
}

@keyframes agent-blink {
  0%,
  80%,
  100% {
    opacity: 0.25;
  }
  40% {
    opacity: 1;
  }
}

.agent-time {
  font-size: 11px;
  color: var(--fe-text-subtle);
  font-variant-numeric: tabular-nums;
}

.agent-quick {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  padding: 0 20px 12px;
}

.agent-quick .fe-chip {
  cursor: pointer;
}

.agent-composer {
  border-top: 1px solid var(--fe-border);
  padding: 14px 20px 16px;
}

.agent-composer-foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  margin-top: 10px;
}

.agent-composer-hint {
  font-size: 11px;
  color: var(--fe-text-subtle);
}

@media (max-width: 960px) {
  .agent-shell {
    grid-template-columns: 1fr;
    height: auto;
  }

  .agent-side {
    height: auto;
    max-height: 260px;
  }

  .agent-chat {
    height: 70vh;
  }

  .agent-bubble-wrap {
    max-width: 88%;
  }
}
</style>
