<template>
  <div class="content">
    <img class="backgroud" src="@admin/assets/img/404.png" alt="" />
    <div class="text main-text">出错了...页面失踪了</div>
    <div>
      <el-button class="text back-btn" type="primary" link @click="back">
        <el-icon><Back /></el-icon>&nbsp;返回
      </el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { Back } from '@element-plus/icons-vue'

const router = useRouter()

function back() {
  if (window.history.length > 1) router.go(-1)
  else router.push('/')
}
</script>

<style lang="scss" scoped>
.content {
  display: flex;
  flex-direction: column;
  align-items: center;
  width: 100%;
  height: 100%;
  min-height: 900px;
  text-align: center;
  .backgroud {
    width: 200px;
    height: 200px;
    margin-top: 80px;
  }
  .main-text {
    margin-top: 80px;
  }
  .text {
    font-size: 24px;
    font-weight: bold;
    color: #333;
  }
}
</style>
