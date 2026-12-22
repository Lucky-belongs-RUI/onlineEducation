<template>
  <div class="page-wrap">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" label-width="150px">
      <el-row>
        <template v-if="flag === 'yonghu'">
          <el-form-item class="form-item" label="账号" prop="zhanghao">
            <el-input v-model="ruleForm.zhanghao" readonly placeholder="账号" clearable />
          </el-form-item>
          <el-form-item class="form-item" label="姓名" prop="xingming">
            <el-input v-model="ruleForm.xingming" placeholder="姓名" clearable />
          </el-form-item>
          <el-form-item class="form-item" label="性别" prop="xingbie">
            <el-select v-model="ruleForm.xingbie" placeholder="请选择性别">
              <el-option v-for="(item, index) in xingbieOptions" :key="index" :label="item" :value="item" />
            </el-select>
          </el-form-item>
          <el-form-item class="form-item" label="头像" prop="touxiang">
            <file-upload
              tip="点击上传头像"
              action="file/upload"
              :limit="3"
              :multiple="true"
              :file-urls="ruleForm.touxiang || ''"
              @change="(v: string) => (ruleForm.touxiang = v)"
            />
          </el-form-item>
          <el-form-item class="form-item" label="手机" prop="shouji">
            <el-input v-model="ruleForm.shouji" placeholder="手机" clearable />
          </el-form-item>
        </template>

        <template v-if="flag === 'users'">
          <el-form-item class="form-item" label="用户名" prop="username">
            <el-input v-model="ruleForm.username" placeholder="用户名" />
          </el-form-item>
          <el-form-item class="form-item" label="头像" prop="image">
            <file-upload
              tip="点击上传头像"
              action="file/upload"
              :limit="1"
              :multiple="false"
              :file-urls="ruleForm.image || ''"
              @change="(v: string) => (ruleForm.image = v)"
            />
          </el-form-item>
        </template>

        <el-form-item class="submit-item">
          <el-button class="btn3" type="primary" @click="onUpdateHandler">提交</el-button>
        </el-form-item>
      </el-row>
    </el-form>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'
import { isMobile } from '@admin/utils/validate'

const flag = ref('')
const ruleForm = ref<any>({})
const xingbieOptions = '男,女'.split(',')

onMounted(() => {
  flag.value = storage.get('sessionTable')
  http({ url: `${flag.value}/session`, method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      ruleForm.value = data.data
    } else {
      ElMessage.error(data.msg)
    }
  })
})

function onUpdateHandler() {
  const form = ruleForm.value
  if (flag.value === 'yonghu') {
    if (!form.zhanghao) { ElMessage.error('账号不能为空'); return }
    if (!form.mima) { ElMessage.error('密码不能为空'); return }
    if (!form.xingming) { ElMessage.error('姓名不能为空'); return }
    if (form.touxiang) form.touxiang = form.touxiang.replace(new RegExp(base.get().url, 'g'), '')
    if (form.shouji && !isMobile(form.shouji)) { ElMessage.error('手机应输入手机格式'); return }
  } else {
    if (!form.username || !form.username.trim()) { ElMessage.error('用户名不能为空'); return }
    if (form.image) form.image = form.image.replace(new RegExp(base.get().url, 'g'), '')
  }
  http({
    url: `${flag.value}/update`,
    method: 'post',
    data: form
  }).then(({ data }: any) => {
    if (data && data.code === 0) {
      ElMessage({
        message: '修改信息成功',
        type: 'success',
        duration: 1500,
        onClose: () => {
          if (flag.value === 'users') storage.set('headportrait', form.image)
        }
      })
    } else {
      ElMessage.error(data.msg)
    }
  })
}
</script>

<style lang="scss" scoped>
.page-wrap {
  padding: 20px 30px 30px;
  font-size: 16px;
  color: #666;
}
.add-update-preview {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  padding: 30px;
  border: 1px solid #fff;
  border-radius: 4px;
  background: rgba(255, 255, 255, 0.8);
}
.form-item {
  width: 100%;
  margin: 0 0 30px 0;
}
.submit-item {
  display: flex;
  justify-content: center;
  width: 100%;
  margin: 30px 0;
}
.btn3 {
  height: 40px;
  padding: 0 20px;
  border-radius: 0;
  color: #666;
  background: #cee1f6;
  font-size: 16px;
}
</style>
