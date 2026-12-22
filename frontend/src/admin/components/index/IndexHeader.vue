<template>
  <div class="navbar">
    <div class="title">
      <span class="title-name">{{ projectName }}</span>
    </div>

    <el-dropdown trigger="click" class="user-dropdown" @command="handleCommand">
      <div class="top-el-dropdown-menu-2">
        <div class="item1" @click="handleCommand('')">主页</div>
        <div class="item2" @click="handleCommand('center')">用户信息</div>
        <div class="item item3" v-if="role !== '管理员'" @click="handleCommand('front')">
          <el-icon><Monitor /></el-icon>
          <span>访问前台</span>
        </div>
        <div class="item item4" @click="handleCommand('logout')">
          <el-icon><SwitchButton /></el-icon>
          <span>退出系统</span>
        </div>
      </div>
    </el-dropdown>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { Monitor, SwitchButton } from '@element-plus/icons-vue'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'
import { ElMessage } from 'element-plus'
import { useTagsViewStore } from '@admin/store/tagsView'

const router = useRouter()
const tagsView = useTagsViewStore()
const user = ref(null)
const projectName = base.getProjectName().projectName
const role = computed(() => storage.get('role') || '')

const avatar = computed(() => storage.get('headportrait') || '')

onMounted(() => {
  const sessionTable = storage.get('sessionTable')
  http({ url: sessionTable + '/session', method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      if (sessionTable === 'yonghu') storage.set('headportrait', data.data.touxiang)
      if (sessionTable === 'users') storage.set('headportrait', data.data.image)
      storage.set('userForm', JSON.stringify(data.data))
      user.value = data.data
      storage.set('userid', data.data.id)
    } else {
      ElMessage.error(data.msg)
    }
  })
})

function onIndexTap() {
  window.location.href = base.get().indexUrl
}

function onLogout() {
  storage.clear()
  tagsView.delAllViews()
  router.replace({ name: 'login' })
}

function handleCommand(name: string) {
  if (name === 'front') {
    onIndexTap()
  } else if (name === 'logout') {
    onLogout()
  } else {
    router.push('/' + name)
  }
}
</script>

<style lang="scss" scoped>
.navbar {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  width: 100%;
  height: 100%;
}

.title {
  position: absolute;
  left: 0;
  right: 0;
  top: 0;
  bottom: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  pointer-events: none;

  .title-name {
    font-size: 15px;
    font-weight: 600;
    color: #0d0d0d;
    letter-spacing: 0.4px;
    white-space: nowrap;
  }
}

.user-dropdown {
  position: relative;
  z-index: 2;
}

.top-el-dropdown-menu-2 {
  display: flex;
  align-items: center;
  gap: 6px;

  div.item {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 6px 10px;
    font-size: 13px;
    color: #5d5d5d;
    cursor: pointer;
    border: 1px solid transparent;
    transition: all 0.18s ease;
    line-height: 1;

    .el-icon {
      font-size: 15px;
    }

    &:hover {
      color: #0d0d0d;
      border-color: #e5e5e5;
      background: #f7f7f8;
    }
  }

  div.item1,
  div.item2 {
    display: none;
  }
}
</style>
