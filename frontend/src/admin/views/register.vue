<template>
  <div>
    <div class="container">
      <el-form v-if="pageFlag === 'register'" ref="formRef" class="rgs-form" :model="ruleForm" :rules="rules">
        <div class="title">课栈 CourseStack 注册</div>

        <el-form-item class="list-item" label="账号：" prop="zhanghao">
          <el-input v-model="ruleForm.zhanghao" autocomplete="off" placeholder="账号" />
        </el-form-item>
        <el-form-item class="list-item" label="密码：" prop="mima">
          <el-input v-model="ruleForm.mima" type="password" autocomplete="off" placeholder="密码" />
        </el-form-item>
        <el-form-item class="list-item" label="确认密码：">
          <el-input v-model="ruleForm.mima2" type="password" autocomplete="off" placeholder="确认密码" />
        </el-form-item>
        <el-form-item class="list-item" label="姓名：" prop="xingming">
          <el-input v-model="ruleForm.xingming" autocomplete="off" placeholder="姓名" />
        </el-form-item>
        <el-form-item class="list-item" label="性别：">
          <el-select v-model="ruleForm.xingbie" placeholder="请选择性别">
            <el-option v-for="(item, index) in xingbieOptions" :key="index" :label="item" :value="item" />
          </el-select>
        </el-form-item>
        <el-form-item class="list-item" label="头像：">
          <file-upload
            tip="点击上传头像"
            action="file/upload"
            :limit="3"
            :multiple="true"
            :file-urls="ruleForm.touxiang || ''"
            @change="touxiangChange"
          />
        </el-form-item>
        <el-form-item class="list-item" label="手机：">
          <el-input v-model="ruleForm.shouji" autocomplete="off" placeholder="手机" />
        </el-form-item>

        <button type="button" class="r-btn" @click="register">注册</button>
        <div class="r-login" @click="close">已有账号，直接登录</div>
      </el-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'
import { isMobile } from '@admin/utils/validate'

const route = useRoute()
const router = useRouter()
const formRef = ref<FormInstance>()

const pageFlag = ref('')
const tableName = ref('')
const xingbieOptions = '男,女'.split(',')

const ruleForm = reactive<Record<string, any>>({
  zhanghao: '', mima: '', mima2: '', xingming: '', xingbie: '', touxiang: '', shouji: ''
})

const rules = {
  zhanghao: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  mima: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  xingming: [{ required: true, message: '请输入姓名', trigger: 'blur' }]
}

onMounted(() => {
  pageFlag.value = route.query.pageFlag as string
  tableName.value = storage.get('loginTable')
})

function touxiangChange(fileUrls: string) {
  ruleForm.touxiang = fileUrls
}

function close() {
  router.push({ path: '/login' })
}

function register() {
  if (!ruleForm.zhanghao) { ElMessage.error('账号不能为空'); return }
  if (!ruleForm.mima) { ElMessage.error('密码不能为空'); return }
  if (ruleForm.mima !== ruleForm.mima2) { ElMessage.error('两次密码输入不一致'); return }
  if (!ruleForm.xingming) { ElMessage.error('姓名不能为空'); return }
  if (ruleForm.touxiang) {
    ruleForm.touxiang = ruleForm.touxiang.replace(new RegExp(base.get().url, 'g'), '')
  }
  if (ruleForm.shouji && !isMobile(ruleForm.shouji)) {
    ElMessage.error('手机应输入手机格式')
    return
  }
  http({
    url: tableName.value + '/register',
    method: 'post',
    data: ruleForm
  }).then(({ data }: any) => {
    if (data && data.code === 0) {
      ElMessage({ message: '注册成功', type: 'success', duration: 1500, onClose: () => router.replace('/login') })
    } else {
      ElMessage.error(data.msg)
    }
  })
}
</script>

<style lang="scss" scoped>
.container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: url(http://codegen.caihongy.cn/20230823/a87703978f9442fb910c2c0279b4c84c.jpg) center bottom/cover no-repeat;
}
.rgs-form {
  width: 650px;
  margin: 20px 0;
  padding: 50px 20px;
  border: 1px solid #f6f6f6;
  border-radius: 20px;
  text-align: center;
  background: #fff;
  box-shadow: 0 20px 20px rgba(0, 0, 0, 0.1);
}
.title {
  margin: 0 auto 30px;
  font-size: 24px;
  font-weight: 600;
  color: rgba(93, 213, 200, 1);
}
.list-item {
  position: relative;
  display: flex;
  flex-wrap: wrap;
  width: 60%;
  margin: 0 auto 15px;
  text-align: left;
  :deep(.el-input__wrapper),
  :deep(.el-select) {
    width: 280px;
  }
}
.r-btn {
  display: block;
  width: 280px;
  height: 40px;
  margin: 30px auto 5px;
  border: 0;
  border-radius: 0;
  color: #fff;
  background: #5dd5c8;
  font-size: 16px;
  cursor: pointer;
}
.r-login {
  width: 60%;
  margin: 10px 0 0;
  color: #9f9f9f;
  font-size: 14px;
  text-align: right;
  cursor: pointer;
}
</style>
