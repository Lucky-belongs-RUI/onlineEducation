<template>
  <div class="fe-container">
    <!-- 关于我们 -->
    <section v-if="aboutUsDetail.title || aboutUsDetail.content" class="fe-about">
      <div class="fe-about-media">
        <AppImage v-if="aboutUsDetail.picture1" :src="aboutUsDetail.picture1" :alt="aboutUsDetail.title" />
      </div>
      <div class="fe-about-body">
        <div class="fe-eyebrow">About the platform</div>
        <h2>{{ aboutUsDetail.title }}</h2>
        <div class="fe-prose" v-html="aboutUsDetail.content"></div>
        <button class="fe-text-link" type="button" @click="toDetail('aboutusDetail', aboutUsDetail)">
          了解更多
          <el-icon><Right /></el-icon>
        </button>
      </div>
    </section>

    <!-- 课程推荐 -->
    <section class="fe-section">
      <div class="fe-section-head">
        <div>
          <h2 class="fe-section-title">课程推荐</h2>
          <p class="fe-section-desc">
            {{
              courseTab === 'online'
                ? '按发布时间精选的线上课程，可查看详情、课程目录并在线购买。'
                : '线下面授名额有限，购买即锁定席位；开课时间到期后不再开放报名。'
            }}
          </p>
        </div>
        <div class="fe-head-side">
          <div class="fe-chips">
            <span class="fe-chip" :class="{ 'is-active': courseTab === 'online' }" @click="switchTab('online')">线上课程</span>
            <span class="fe-chip" :class="{ 'is-active': courseTab === 'offline' }" @click="switchTab('offline')">线下课程</span>
          </div>
          <span class="fe-more" @click="moreBtn(courseTab === 'online' ? 'kechengxinxi' : 'xianxiakecheng')">
            查看全部
            <el-icon><Right /></el-icon>
          </span>
        </div>
      </div>

      <template v-if="courseTab === 'online'">
        <div v-if="kechengxinxiRecommend.length" class="fe-grid fe-grid--4">
          <article
            v-for="item in kechengxinxiRecommend"
            :key="item.id"
            class="fe-card"
            @click="toDetail('kechengxinxiDetail', item)"
          >
            <div class="fe-card-cover">
              <AppImage :src="item.kechengtupian" :alt="item.kechengmingcheng" />
              <span v-if="item.kechengfenlei" class="fe-card-tag">{{ item.kechengfenlei }}</span>
            </div>
            <div class="fe-card-body">
              <h3 class="fe-card-title">{{ item.kechengmingcheng }}</h3>
              <p class="fe-card-desc">{{ item.kechengjianjie }}</p>
              <div class="fe-card-meta">
                <span>{{ item.faburiqi }}</span>
                <span>收藏 {{ item.storeupnum || 0 }}</span>
              </div>
              <div class="fe-card-foot">
                <div class="fe-price"><small>¥</small>{{ item.kechengjiage }}</div>
                <span class="fe-card-link">查看详情</span>
              </div>
            </div>
          </article>
        </div>

        <div v-else class="fe-empty">
          <strong>暂无推荐课程</strong>
          <span>课程上架后会在这里展示</span>
        </div>
      </template>

      <template v-else>
        <div v-if="xianxiaRecommend.length" class="fe-grid fe-grid--4">
          <article
            v-for="item in xianxiaRecommend"
            :key="item.id"
            class="fe-card"
            :class="{ 'is-over': isExpired(item) }"
            @click="toDetail('xianxiakechengDetail', item)"
          >
            <div class="fe-card-cover">
              <AppImage :src="item.kechengtupian" :alt="item.kechengmingcheng" />
              <span v-if="item.kechengfenlei" class="fe-card-tag">{{ item.kechengfenlei }}</span>
              <span v-if="isExpired(item)" class="fe-card-flag is-gray">已过期</span>
              <span v-else-if="!Number(item.kucun)" class="fe-card-flag">已售罄</span>
            </div>
            <div class="fe-card-body">
              <h3 class="fe-card-title">{{ item.kechengmingcheng }}</h3>
              <p class="home-off-line">
                <span>上课时间</span>
                <b>{{ (item.shangkeshijian || '').slice(0, 16) }}</b>
              </p>
              <p class="home-off-line">
                <span>上课地址</span>
                <b class="ellipsis">{{ item.shangkedizhi || '详见课程描述' }}</b>
              </p>
              <div class="fe-card-meta">
                <span class="home-stock" :class="{ 'is-empty': !Number(item.kucun) }">剩余名额 {{ Number(item.kucun) }}</span>
                <span>{{ item.faburiqi }}</span>
              </div>
              <div class="fe-card-foot">
                <div class="fe-price"><small>¥</small>{{ item.kechengjiage }}</div>
                <span class="fe-card-link">{{ isExpired(item) ? '已结束' : '查看详情' }}</span>
              </div>
            </div>
          </article>
        </div>

        <div v-else class="fe-empty">
          <strong>暂无线下课程</strong>
          <span>线下场次排期后会在这里展示</span>
        </div>
      </template>
    </section>

    <!-- 公告信息 -->
    <section class="fe-section">
      <div class="fe-section-head">
        <div>
          <h2 class="fe-section-title">公告信息</h2>
          <p class="fe-section-desc">平台通知、课程安排与学习提醒。</p>
        </div>
        <span class="fe-more" @click="moreBtn('news')">
          查看全部
          <el-icon><Right /></el-icon>
        </span>
      </div>

      <div v-if="newsList.length" class="fe-panel fe-panel-pad">
        <div v-for="item in newsList" :key="item.id" class="fe-news-row" @click="toDetail('newsDetail', item)">
          <div class="fe-news-main">
            <div class="fe-news-title">{{ item.title }}</div>
            <div class="fe-news-sub">{{ item.introduction }}</div>
          </div>
          <div class="fe-news-date">{{ item.addtime }}</div>
        </div>
      </div>

      <div v-else class="fe-empty">
        <strong>暂无公告</strong>
        <span>新的公告会在这里发布</span>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import http from '@front/utils/http'
import AppImage from '@front/components/AppImage.vue'

const router = useRouter()
const aboutUsDetail = ref<any>({})
const newsList = ref<any[]>([])
const kechengxinxiRecommend = ref<any[]>([])
const xianxiaRecommend = ref<any[]>([])
const courseTab = ref<'online' | 'offline'>('online')

function isExpired(item: any) {
  if (!item || !item.shangkeshijian) return false
  return new Date(String(item.shangkeshijian).replace(/-/g, '/')).getTime() <= Date.now()
}

function switchTab(tab: 'online' | 'offline') {
  if (courseTab.value === tab) return
  courseTab.value = tab
  if (tab === 'offline' && !xianxiaRecommend.value.length) getOfflineList()
}

function getAboutUs() {
  http.get('aboutus/detail/1').then((res: any) => {
    if (res.data.code === 0) aboutUsDetail.value = res.data.data
  })
}

function getNewsList() {
  http.get('news/list', { params: { page: 1, limit: 4, sort: 'addtime', order: 'desc' } }).then((res: any) => {
    if (res.data.code === 0) newsList.value = res.data.data.list
  })
}

function getList() {
  const withToken = !!localStorage.getItem('frontToken')
  const autoSortUrl = withToken ? 'kechengxinxi/autoSort2' : 'kechengxinxi/autoSort'
  http
    .get(autoSortUrl, { params: { page: 1, limit: 8 } })
    .then((res: any) => {
      if (res.data.code === 0) {
        kechengxinxiRecommend.value = res.data.data.list
      } else if (withToken) {
        // 登录态已失效时回退到公开推荐，保证首页课程正常展示
        return http.get('kechengxinxi/autoSort', { params: { page: 1, limit: 8 } })
      }
    })
    .then((res: any) => {
      if (res && res.data && res.data.code === 0) kechengxinxiRecommend.value = res.data.data.list
    })
    .catch(() => {})
}

function getOfflineList() {
  http
    .get('xianxiakecheng/list', { params: { page: 1, limit: 8, sort: 'addtime', order: 'desc' } })
    .then((res: any) => {
      if (res.data.code === 0) xianxiaRecommend.value = res.data.data.list
    })
    .catch(() => {})
}

function toDetail(path: string, item: any) {
  router.push({ path: '/index/' + path, query: { id: item.id } })
}

function moreBtn(path: string) {
  router.push({ path: '/index/' + path })
}

onMounted(() => {
  getAboutUs()
  getNewsList()
  getList()
  getOfflineList()
})
</script>

<style scoped>
.fe-eyebrow {
  margin-bottom: 10px;
  font-size: 11px;
  letter-spacing: 2.4px;
  text-transform: uppercase;
  color: var(--fe-text-subtle);
}

.fe-text-link {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin-top: 24px;
  padding: 0 0 6px;
  border: 0;
  border-bottom: 1px solid var(--fe-primary);
  background: transparent;
  font-size: 13px;
  color: var(--fe-text);
  cursor: pointer;
}

.fe-card-link {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-card:hover .fe-card-link {
  color: var(--fe-text);
}

.fe-news-main {
  min-width: 0;
}

.fe-news-sub {
  margin-top: 6px;
  overflow: hidden;
  font-size: 13px;
  color: var(--fe-text-subtle);
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* 线上 / 线下 切换 */
.fe-head-side {
  display: flex;
  align-items: center;
  gap: 18px;
  flex-wrap: wrap;
}

.fe-head-side .fe-more {
  margin-top: 0;
}

/* 线下课程卡片 */
.home-off-line {
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin: 0;
  font-size: 12.5px;
  color: var(--fe-text-muted);

  span {
    flex: none;
    color: var(--fe-text-subtle);
  }

  b {
    font-weight: 500;
    color: var(--fe-text);
    min-width: 0;
  }
}

.ellipsis {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  line-height: 1.55;
}

.home-stock {
  color: var(--fe-accent);
  font-weight: 600;
}

.home-stock.is-empty {
  color: #b3352f;
}

.fe-card-flag {
  position: absolute;
  top: 10px;
  right: 10px;
  padding: 2px 8px;
  font-size: 12px;
  color: #fff;
  background: #b3352f;
}

.fe-card-flag.is-gray {
  background: rgba(13, 13, 13, 0.55);
}

.fe-card.is-over .fe-card-cover img {
  filter: grayscale(1);
  opacity: 0.72;
}
</style>
