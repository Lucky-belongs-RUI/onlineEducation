<template>
  <div class="menu-preview">
    <div class="aside-brand">
      <div class="brand-mark">
        <span class="brand-dot" />
      </div>
      <div class="brand-text">
        <strong>课栈</strong>
        <em>COURSESTACK</em>
      </div>
      <button class="collapse-btn" type="button" @click="collapse">
        <el-icon><Fold v-if="!isCollapse" /><Expand v-else /></el-icon>
      </button>
    </div>

    <el-scrollbar :wrap-class="isCollapse ? 'scrollbar-wrapper scrollbar-wrapper-close' : 'scrollbar-wrapper scrollbar-wrapper-open'">
      <div class="userinfo">
        <el-image v-if="avatar" class="user-avatar" :src="baseUrl + avatar" fit="cover" />
        <div v-else class="user-avatar is-empty">{{ (storage.get('adminName') || 'A').slice(0, 1) }}</div>
        <div class="user-meta">
          <div class="nickname">{{ storage.get('adminName') }}</div>
          <div class="role">{{ storage.get('role') || '管理员' }}</div>
        </div>
      </div>

      <el-menu
        :default-active="activeMenu"
        unique-opened
        class="el-menu-vertical-2"
        :collapse-transition="false"
        :collapse="isCollapse"
        background-color="#ffffff"
        text-color="#5d5d5d"
        active-text-color="#0d0d0d"
      >
        <el-menu-item index="/" @click="menuHandler('')">
          <el-icon><HomeFilled /></el-icon>
          <span>首页</span>
        </el-menu-item>

        <el-sub-menu index="user-sub">
          <template #title>
            <el-icon><UserFilled /></el-icon>
            <span>我的信息</span>
          </template>
          <el-menu-item index="/updatePassword" @click="menuHandler('updatePassword')">修改密码</el-menu-item>
          <el-menu-item index="/center" @click="menuHandler('center')">个人信息</el-menu-item>
        </el-sub-menu>

        <template v-for="(menu, index) in backMenu" :key="index">
          <el-sub-menu v-if="menu.child.length > 1" :index="'menu-' + index">
            <template #title>
              <el-icon><Menu /></el-icon>
              <span>{{ menu.menu }}</span>
            </template>
            <el-menu-item
              v-for="(child, sort) in menu.child"
              :key="sort"
              :index="'/' + child.tableName"
              @click="menuHandler(child.tableName)"
            >
              <el-icon><component :is="iconOf(child.tableName)" /></el-icon>
              <span>{{ child.menu }}</span>
            </el-menu-item>
          </el-sub-menu>

          <el-menu-item v-else :index="'/' + menu.child[0].tableName" @click="menuHandler(menu.child[0].tableName)">
            <el-icon><component :is="iconOf(menu.child[0].tableName)" /></el-icon>
            <span>{{ menu.child[0].menu }}</span>
          </el-menu-item>
        </template>
      </el-menu>
    </el-scrollbar>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  Fold, Expand, HomeFilled, UserFilled, Menu,
  Reading, Files, ShoppingCart, Document, Bell, Collection,
  ChatDotRound, Star, User, Avatar, InfoFilled, ChatLineSquare, Setting,
  Location, PriceTag
} from '@element-plus/icons-vue'
import menuUtil from '@admin/utils/menu'
import storage from '@admin/utils/storage'
import http from '@admin/utils/http'
import base from '@admin/utils/base'

const emit = defineEmits(['oncollapsechange'])

const route = useRoute()
const router = useRouter()
const isCollapse = ref(false)
const backMenu = ref<any[]>([])
const avatar = ref('')
const baseUrl = base.get().url

const activeMenu = computed(() => (route.meta.activeMenu as string) || route.path)

function collapse() {
  isCollapse.value = !isCollapse.value
  emit('oncollapsechange', isCollapse.value)
}

function menuHandler(name: string) {
  const path = '/' + name
  if (route.path !== path) router.push(path)
}

// 仅用于侧边栏图标观感区分，不影响任何菜单数据与权限
const ICON_MAP: Record<string, any> = {
  kechengxinxi: Reading,
  xianxiakecheng: Location,
  xianxiakechengfenlei: PriceTag,
  kechengfenlei: Files,
  kechengwenjian: Document,
  goumaixinxi: ShoppingCart,
  news: Bell,
  newstype: Collection,
  forum: ChatDotRound,
  storeup: Star,
  users: User,
  yonghu: Avatar,
  aboutus: InfoFilled,
  discussgoumaixinxi: ChatLineSquare,
  system: Setting
}

function iconOf(tableName: string) {
  return ICON_MAP[tableName] || Menu
}

onMounted(() => {
  const all = menuUtil.list()
  const role = storage.get('role')
  let matched = all.find((m) => m.roleName === role)
  if (matched) backMenu.value = matched.backMenu
  else backMenu.value = all[0].backMenu

  const sessionTable = storage.get('sessionTable')
  http({ url: sessionTable + '/session', method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      if (sessionTable === 'yonghu') avatar.value = data.data.touxiang
      if (sessionTable === 'users') avatar.value = data.data.image
    }
  })
})
</script>

<style lang="scss" scoped>
.menu-preview {
  position: fixed;
  top: 0;
  left: 0;
  bottom: 0;
  width: 216px;
  background: #fff;
  border-right: 1px solid #e5e5e5;
  z-index: 1001;
  transition: width 0.25s ease;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}
.menu-preview:has(.scrollbar-wrapper-close) {
  width: 64px;
}

/* 品牌区 */
.aside-brand {
  display: flex;
  align-items: center;
  gap: 10px;
  height: 60px;
  flex: none;
  padding: 0 14px;
  border-bottom: 1px solid #e5e5e5;
}
.brand-mark {
  flex: none;
  width: 26px;
  height: 26px;
  display: grid;
  place-items: center;
  background: #0d0d0d;
}
.brand-dot {
  width: 8px;
  height: 8px;
  background: #10b981;
  display: block;
}
.brand-text {
  display: flex;
  flex-direction: column;
  line-height: 1.2;
  overflow: hidden;
  white-space: nowrap;

  strong {
    font-size: 14px;
    font-weight: 600;
    color: #0d0d0d;
    letter-spacing: 0.2px;
  }
  em {
    font-style: normal;
    font-size: 9px;
    letter-spacing: 1.2px;
    color: #a3a3a3;
    text-transform: uppercase;
  }
}
.collapse-btn {
  margin-left: auto;
  flex: none;
  width: 26px;
  height: 26px;
  display: grid;
  place-items: center;
  border: 1px solid #e5e5e5;
  background: #fff;
  color: #5d5d5d;
  cursor: pointer;
  padding: 0;
  transition: all 0.18s ease;

  &:hover {
    color: #0d0d0d;
    border-color: #0d0d0d;
  }
}
.menu-preview:has(.scrollbar-wrapper-close) {
  .brand-text {
    display: none;
  }
  .aside-brand {
    justify-content: center;
    padding: 0;
    gap: 0;
  }
  .brand-mark {
    display: none;
  }
  .collapse-btn {
    margin-left: 0;
  }
}

.el-scrollbar {
  height: 100%;
  flex: 1;
}
:deep(.scrollbar-wrapper) {
  overflow-x: hidden;
}

/* 用户区 */
.userinfo {
  display: flex;
  align-items: center;
  gap: 10px;
  margin: 14px 14px 6px;
  padding-bottom: 14px;
  border-bottom: 1px solid #f0f0f0;

  .user-avatar {
    width: 34px;
    height: 34px;
    flex: none;
    border: 1px solid #e5e5e5;
    background: #f7f7f8;

    &.is-empty {
      display: grid;
      place-items: center;
      font-size: 13px;
      font-weight: 600;
      color: #0d0d0d;
      text-transform: uppercase;
    }
  }
  .user-meta {
    min-width: 0;
    line-height: 1.3;
  }
  .nickname {
    color: #0d0d0d;
    font-size: 13px;
    font-weight: 600;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .role {
    font-size: 11px;
    color: #a3a3a3;
    letter-spacing: 0.4px;
  }
}
.menu-preview:has(.scrollbar-wrapper-close) .userinfo {
  justify-content: center;
  margin: 14px 8px 6px;

  .user-meta {
    display: none;
  }
}

/* 菜单 */
.el-menu-vertical-2 {
  border-right: none;
  padding: 6px 0 20px;
  --el-menu-item-height: 42px;
  --el-menu-sub-item-height: 38px;

  :deep(.el-menu-item),
  :deep(.el-sub-menu__title) {
    font-size: 13px;
    height: 42px;
    line-height: 42px;
    margin: 0 8px 2px;
    border-radius: 0;
    transition: background 0.16s ease, color 0.16s ease;
  }
  :deep(.el-menu-item:hover),
  :deep(.el-sub-menu__title:hover) {
    background: #f7f7f8;
    color: #0d0d0d;
  }
  :deep(.el-menu-item.is-active) {
    background: #f7f7f8;
    color: #0d0d0d;
    font-weight: 600;
    box-shadow: inset 2px 0 0 #10b981;
  }
  :deep(.el-sub-menu.is-active > .el-sub-menu__title) {
    color: #0d0d0d;
    font-weight: 600;
  }
  :deep(.el-menu--inline .el-menu-item) {
    margin-left: 12px;
    padding-left: 30px !important;
    min-width: auto;
  }
  :deep(.el-icon) {
    font-size: 15px;
    margin-right: 8px;
  }
  :deep(.el-sub-menu__icon-arrow) {
    color: #a3a3a3;
  }
}
.el-menu--collapse {
  width: 64px;

  :deep(.el-menu-item),
  :deep(.el-sub-menu__title) {
    margin: 0 8px 2px;
  }
}
</style>
