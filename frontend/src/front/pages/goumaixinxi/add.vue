<template>
  <div class="fe-container fe-page">
    <div v-if="isCross" class="fe-checkout">
      <!-- 课程摘要 -->
      <div class="fe-panel">
        <div class="fe-panel-head">
          <span class="fe-panel-title">课程信息</span>
          <span class="fe-muted">订单提交后可在个人中心查看</span>
        </div>
        <div class="checkout-course">
          <div class="checkout-cover">
            <AppImage :src="ruleForm.kechengtupian" :alt="ruleForm.kechengmingcheng" />
          </div>
          <div class="checkout-info">
            <h3>{{ ruleForm.kechengmingcheng || '未选择课程' }}</h3>
            <div class="checkout-tags">
              <span class="fe-badge">{{ ruleForm.kechengfenlei || '未分类' }}</span>
              <span class="fe-muted">购买时间 {{ ruleForm.goumaishijian }}</span>
            </div>

            <el-form
              ref="formRef"
              class="buyer-form"
              :model="ruleForm"
              :rules="rules"
              label-position="top"
            >
              <div class="buyer-grid">
                <el-form-item label="账号" prop="zhanghao">
                  <el-input v-model="ruleForm.zhanghao" placeholder="账号" :disabled="ro.zhanghao" />
                </el-form-item>
                <el-form-item label="手机" prop="shouji">
                  <el-input v-model="ruleForm.shouji" placeholder="手机" :disabled="ro.shouji" />
                </el-form-item>
              </div>
            </el-form>
          </div>
        </div>
      </div>

      <!-- 结算 -->
      <aside class="fe-summary">
        <div class="fe-summary-title">应付金额</div>
        <div class="fe-summary-row">
          <span>课程价格</span>
          <span>¥ {{ ruleForm.kechengjiage }}</span>
        </div>
        <div class="fe-summary-row">
          <span>优惠</span>
          <span>¥ 0</span>
        </div>
        <div class="fe-summary-row is-total">
          <span>合计</span>
          <span class="amount">¥ {{ ruleForm.kechengjiage }}</span>
        </div>
        <el-button type="primary" size="large" class="summary-submit" :loading="submitting" @click="onSubmit">
          提交订单并支付
        </el-button>
        <el-button size="large" class="summary-back" @click="back">返回课程</el-button>
        <p class="summary-note">提交后进入支付页；未支付的订单会保留在「购买信息」中，可随时继续支付。</p>
      </aside>
    </div>

    <!-- 非购买场景：完整表单 -->
    <div v-else class="fe-panel fe-panel-pad">
      <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-position="top">
        <div class="form-grid">
          <el-form-item label="课程名称" prop="kechengmingcheng">
            <el-input v-model="ruleForm.kechengmingcheng" placeholder="课程名称" clearable :disabled="ro.kechengmingcheng" />
          </el-form-item>
          <el-form-item label="课程分类" prop="kechengfenlei">
            <el-input v-model="ruleForm.kechengfenlei" placeholder="课程分类" clearable :disabled="ro.kechengfenlei" />
          </el-form-item>
          <el-form-item label="课程价格" prop="kechengjiage">
            <el-input v-model.number="ruleForm.kechengjiage" placeholder="课程价格" clearable :disabled="ro.kechengjiage" />
          </el-form-item>
          <el-form-item label="购买时间" prop="goumaishijian">
            <el-date-picker
              v-model="ruleForm.goumaishijian"
              type="datetime"
              value-format="YYYY-MM-DD HH:mm:ss"
              placeholder="购买时间"
              :disabled="true || ro.goumaishijian"
            />
          </el-form-item>
          <el-form-item label="账号" prop="zhanghao">
            <el-input v-model="ruleForm.zhanghao" placeholder="账号" clearable :disabled="ro.zhanghao" />
          </el-form-item>
          <el-form-item label="手机" prop="shouji">
            <el-input v-model="ruleForm.shouji" placeholder="手机" clearable :disabled="ro.shouji" />
          </el-form-item>
        </div>

        <el-form-item label="课程图片">
          <file-upload
            tip="点击上传课程图片"
            action="file/upload"
            :limit="3"
            :multiple="true"
            :file-urls="ruleForm.kechengtupian || ''"
            @change="kechengtupianUploadChange"
          />
        </el-form-item>

        <div class="fe-form-actions">
          <el-button type="primary" :loading="submitting" @click="onSubmit">提交</el-button>
          <el-button @click="back">返回</el-button>
        </div>
      </el-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import validate from '@front/utils/validate'
import { getCurDateTime } from '@front/utils/system'
import config from '@front/config'
import AppImage from '@front/components/AppImage.vue'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl
const userTableName = localStorage.getItem('UserTableName')

const ruleForm = reactive<Record<string, any>>({
  kechengmingcheng: '',
  kechengfenlei: '',
  kechengtupian: '',
  goumaishijian: '',
  kechengjiage: '',
  zhanghao: '',
  shouji: '',
  crossuserid: '',
  crossrefid: '',
  ispay: '',
  discussnum: ''
})
const ro = reactive<Record<string, boolean>>({
  kechengmingcheng: false,
  kechengfenlei: false,
  kechengtupian: false,
  goumaishijian: false,
  kechengjiage: false,
  zhanghao: false,
  shouji: false,
  crossuserid: false,
  crossrefid: false,
  ispay: false,
  discussnum: false
})
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)
const submitting = ref(false)

const isCross = computed(() => type.value === 'cross')

const rules = {
  kechengjiage: [{ validator: validate.isIntNumer, trigger: 'blur' }],
  discussnum: [{ validator: validate.isIntNumer, trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'kechengtupian') {
        ruleForm.kechengtupian = obj[o].split(',')[0]
        ro.kechengtupian = true
      } else if (o in ro) {
        ruleForm[o] = obj[o]
        ro[o] = true
      }
    }
  } else if (t === 'edit') {
    info()
  }
  if (userTableName) {
    http.get(userTableName + '/session').then((res: any) => {
      if (res.data.code === 0) {
        const json = res.data.data
        if (json.zhanghao !== '' && json.zhanghao) {
          ruleForm.zhanghao = json.zhanghao
          ro.zhanghao = true
        }
        if (json.shouji !== '' && json.shouji) {
          ruleForm.shouji = json.shouji
          ro.shouji = true
        }
      }
    })
  }
  if (localStorage.getItem('raffleType')) {
    localStorage.removeItem('raffleType')
    setTimeout(onSubmit, 300)
  }
}

function info() {
  http.get(`goumaixinxi/detail/${route.query.id}`).then((res: any) => {
    if (res.data.code === 0) Object.assign(ruleForm, res.data.data)
  })
}

function onSubmit() {
  ruleForm.ispay = '未支付'
  const form = formRef.value
  if (!form) return
  form.validate((valid) => {
    if (!valid) return
    submitting.value = true
    let crossuserid: number | undefined
    let crossrefid: number | undefined
    let crossoptnum: string | undefined
    // 来源表：线上课程 kechengxinxi / 线下课程 xianxiakecheng
    let crossTable = localStorage.getItem('crossTable') || 'kechengxinxi'

    if (type.value === 'cross') {
      const statusColumnName = localStorage.getItem('statusColumnName')
      const statusColumnValue = localStorage.getItem('statusColumnValue')
      if (statusColumnName) {
        const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
        if (!statusColumnName.startsWith('[')) {
          for (const o in obj) {
            if (o === statusColumnName) obj[o] = statusColumnValue
          }
          const table = localStorage.getItem('crossTable')
          http.post(table + '/update', obj)
        } else {
          crossuserid = Number(localStorage.getItem('frontUserid'))
          crossrefid = obj.id
          crossoptnum = statusColumnName.replace(/\[/, '').replace(/\]/, '')
        }
      }
    }

    if (crossrefid && crossuserid) {
      ruleForm.crossuserid = crossuserid
      ruleForm.crossrefid = crossrefid
      ruleForm.crosstable = crossTable
      http.get('goumaixinxi/list', { params: { page: 1, limit: 10, crossuserid, crossrefid, crosstable: crossTable } }).then((res: any) => {
        if (res.data.data.total >= Number(crossoptnum)) {
          submitting.value = false
          ElMessage.error(localStorage.getItem('tips') || '已购买操作！')
          return
        }
        doSubmit()
      })
    } else {
      doSubmit()
    }
  })
}

function doSubmit() {
  const url = ruleForm.id ? 'update' : centerType.value ? 'save' : 'add'
  http
    .post(`goumaixinxi/${url}`, ruleForm)
    .then((res: any) => {
      if (res.data.code !== 0) {
        submitting.value = false
        ElMessage.error(res.data.msg)
        return
      }
      if (!isCross.value) {
        submitting.value = false
        ElMessage({ message: '操作成功', type: 'success', duration: 1500, onClose: () => router.go(-1) })
        return
      }
      // 课程购买：下单后直接进入支付页，避免停留在「未支付」状态
      const uid = localStorage.getItem('frontUserid')
      http
        .get('goumaixinxi/list', {
          params: {
            page: 1,
            limit: 1,
            crossuserid: uid,
            crossrefid: ruleForm.crossrefid,
            crosstable: ruleForm.crosstable || 'kechengxinxi',
            sort: 'addtime',
            order: 'desc'
          }
        })
        .then((r: any) => {
          submitting.value = false
          const list = (r.data && r.data.data && r.data.data.list) || []
          if (list.length) {
            localStorage.setItem('paytable', 'goumaixinxi')
            localStorage.setItem('payObject', JSON.stringify(list[0]))
            ElMessage({ message: '订单已创建，请完成支付', type: 'success', duration: 1200 })
            router.replace('/index/pay')
          } else {
            ElMessage({ message: '操作成功', type: 'success', duration: 1200 })
            const detailPath =
              ruleForm.crosstable === 'xianxiakecheng' ? '/index/xianxiakechengDetail' : '/index/kechengxinxiDetail'
            router.replace({ path: detailPath, query: { id: ruleForm.crossrefid } })
          }
        })
    })
    .catch(() => {
      submitting.value = false
      ElMessage.error('提交失败，请稍后重试')
    })
}

function back() {
  router.go(-1)
}

function kechengtupianUploadChange(fileUrls: string) {
  ruleForm.kechengtupian = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

init((route.query.type as string) || '')
ruleForm.goumaishijian = getCurDateTime()
</script>

<style scoped>
.fe-muted {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-badge {
  display: inline-flex;
  align-items: center;
  height: 22px;
  padding: 0 8px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-muted);
  font-size: 12px;
  color: var(--fe-text-muted);
}

.checkout-course {
  display: grid;
  grid-template-columns: 240px minmax(0, 1fr);
  gap: 24px;
  padding: 24px;
}

.checkout-cover {
  width: 100%;
  aspect-ratio: 4 / 3;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-sunken);
  overflow: hidden;
}

.checkout-info h3 {
  font-size: 20px;
  font-weight: 650;
  letter-spacing: -0.3px;
}

.checkout-tags {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-top: 10px;
}

.buyer-form {
  margin-top: 24px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}

.buyer-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0 20px;
}

.buyer-form :deep(.el-form-item__label),
.add-update-preview :deep(.el-form-item__label) {
  padding-bottom: 6px;
  font-size: 13px;
  color: var(--fe-text-muted);
  line-height: 1.4;
}

.fe-summary-title {
  font-size: 15px;
  font-weight: 600;
  padding-bottom: 12px;
  border-bottom: 1px solid var(--fe-border);
}

.summary-submit {
  width: 100%;
  height: 46px;
  margin-top: 20px;
}

.summary-back {
  width: 100%;
  height: 42px;
  margin: 10px 0 0;
}

.summary-note {
  margin-top: 16px;
  font-size: 12px;
  line-height: 1.8;
  color: var(--fe-text-subtle);
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0 24px;
}

@media (max-width: 900px) {
  .checkout-course {
    grid-template-columns: 1fr;
  }

  .form-grid,
  .buyer-grid {
    grid-template-columns: 1fr;
  }
}
</style>
