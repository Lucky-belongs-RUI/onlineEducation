<template>
  <div class="container">
    <el-alert title="确认支付前请先核对订单信息" type="success" :closable="false" />

    <div class="pay-type-content">
      <div v-for="item in payTypes" :key="item.label" class="pay-type-item">
        <el-radio v-model="type" :value="item.label">{{ item.label }}</el-radio>
        <img :src="item.img" alt="" />
      </div>
    </div>

    <div class="buton-content">
      <el-button type="primary" @click="submitTap">确认支付</el-button>
      <el-button @click="back">返回</el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'

const router = useRouter()
const type = ref('')
const table = ref('')
const obj = ref<any>('')

const payTypes = [
  { label: '微信支付', img: new URL('@admin/assets/img/test/weixin.png', import.meta.url).href },
  { label: '支付宝支付', img: new URL('@admin/assets/img/test/zhifubao.png', import.meta.url).href },
  { label: '建设银行', img: new URL('@admin/assets/img/test/jianshe.png', import.meta.url).href },
  { label: '农业银行', img: new URL('@admin/assets/img/test/nongye.png', import.meta.url).href },
  { label: '中国银行', img: new URL('@admin/assets/img/test/zhongguo.png', import.meta.url).href },
  { label: '交通银行', img: new URL('@admin/assets/img/test/jiaotong.png', import.meta.url).href }
]

onMounted(() => {
  table.value = storage.get('paytable')
  obj.value = storage.getObj('payObject')
})

function submitTap() {
  if (!type.value) {
    ElMessage.error('请选择支付方式')
    return
  }
  ElMessageBox.confirm('确定支付?', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    obj.value.ispay = '已支付'
    http({
      url: `${table.value}/update`,
      method: 'post',
      data: obj.value
    }).then(({ data }: any) => {
      if (data && data.code === 0) {
        ElMessage({ message: '支付成功', type: 'success', duration: 1500, onClose: () => router.go(-1) })
      } else {
        ElMessage.error(data.msg)
      }
    })
  })
}

function back() {
  router.go(-1)
}
</script>

<style lang="scss" scoped>
.container {
  margin: 0 200px 20px;
  font-size: 14px;
}
.pay-type-content {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  margin-top: 20px;
  .pay-type-item {
    display: flex;
    align-items: center;
    justify-content: space-between;
    width: 300px;
    margin: 20px;
    padding: 20px;
    border: 1px solid #eee;
    background: #fff;
    img {
      width: 120px;
      height: 40px;
      object-fit: contain;
    }
  }
}
.buton-content {
  margin: 20px;
}
</style>
