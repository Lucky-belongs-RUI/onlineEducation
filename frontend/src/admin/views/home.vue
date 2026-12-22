<template>
  <div class="content">
    <div class="text">欢迎使用 {{ projectName }}</div>
  </div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'

const router = useRouter()
const projectName = base.getProjectName().projectName

onMounted(() => {
  if (storage.get('Token')) {
    http({ url: `${storage.get('sessionTable')}/session`, method: 'get' }).then(({ data }: any) => {
      if (data && data.code !== 0) router.push({ name: 'login' })
    })
  } else {
    router.push({ name: 'login' })
  }
})
</script>

<style lang="scss" scoped>
.content {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  width: 100%;
  min-height: 100vh;
  padding: 0 20px 20px;
  font-size: 14px;
  background: url(http://codegen.caihongy.cn/20230831/a5f221858a6744baab19924fb77cee81.png) no-repeat center top / cover;
}
.text {
  width: 100%;
  margin: 30px auto 40px;
  font-size: 22px;
  font-weight: 500;
  color: rgb(51, 51, 51);
  text-align: center;
}
</style>
