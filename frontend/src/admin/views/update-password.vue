<template>
  <div class="page-wrap">
    <el-form ref="formRef" class="add-update-preview" :rules="rules" :model="ruleForm" label-width="150px">
      <el-form-item class="form-item" label="原密码" prop="password">
        <el-input v-model="ruleForm.password" show-password />
      </el-form-item>
      <el-form-item class="form-item" label="新密码" prop="newpassword">
        <el-input v-model="ruleForm.newpassword" show-password />
      </el-form-item>
      <el-form-item class="form-item" label="确认密码" prop="repassword">
        <el-input v-model="ruleForm.repassword" show-password />
      </el-form-item>
      <el-form-item class="submit-item">
        <el-button class="btn3" type="primary" @click="onUpdateHandler">提交</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'

const formRef = ref<FormInstance>()
const ruleForm = reactive<{ password: string; newpassword: string; repassword: string }>({
  password: '',
  newpassword: '',
  repassword: ''
})
let user: any = {}

const rules = {
  password: [{ required: true, message: '密码不能为空', trigger: 'blur' }],
  newpassword: [{ required: true, message: '新密码不能为空', trigger: 'blur' }],
  repassword: [{ required: true, message: '确认密码不能为空', trigger: 'blur' }]
}

onMounted(() => {
  http({ url: `${storage.get('sessionTable')}/session`, method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      user = data.data
    } else {
      ElMessage.error(data.msg)
    }
  })
})

function onUpdateHandler() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    const password = user.mima || user.password || ''
    if (ruleForm.password !== password) {
      ElMessage.error('原密码错误')
      return
    }
    if (ruleForm.newpassword !== ruleForm.repassword) {
      ElMessage.error('两次密码输入不一致')
      return
    }
    if (storage.get('sessionTable') !== 'users' && ruleForm.newpassword === ruleForm.password) {
      ElMessage.error('新密码与原密码相同')
      return
    }
    user.password = ruleForm.newpassword
    user.mima = ruleForm.newpassword
    http({
      url: `${storage.get('sessionTable')}/update`,
      method: 'post',
      data: user
    }).then(({ data }: any) => {
      if (data && data.code === 0) {
        ElMessage({ message: '修改密码成功,下次登录系统生效', type: 'success', duration: 1500 })
      } else {
        ElMessage.error(data.msg)
      }
    })
  })
}
</script>

<style lang="scss" scoped>
.page-wrap {
  padding: 30px;
  font-size: 14px;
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
