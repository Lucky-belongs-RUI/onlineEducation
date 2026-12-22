<template>
  <div class="fe-auth">
    <aside class="fe-auth-side">
      <div class="fe-auth-brand">
        <div class="fe-brand-mark" style="background: #fff; color: #0d0d0d">
          <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="#0d0d0d" stroke-width="1.7" stroke-linecap="square">
            <path d="M2.5 8.6 12 4.4l9.5 4.2L12 12.8 2.5 8.6Z" />
            <path d="M6.4 11.1v4.4c0 1.6 2.5 2.9 5.6 2.9s5.6-1.3 5.6-2.9v-4.4" />
          </svg>
        </div>
        <span>课栈 CourseStack</span>
      </div>

      <div class="fe-auth-quote">
        <h2>注册账号，<br />开始系统化学习</h2>
        <p>注册后即可浏览课程、收藏感兴趣的课程，并在购买后下载配套课件资料。</p>
      </div>

      <div class="fe-auth-points">
        <div class="fe-auth-point"><i></i><span>课程资料按课程归档，查找更直接</span></div>
        <div class="fe-auth-point"><i></i><span>订单与收藏集中管理</span></div>
        <div class="fe-auth-point"><i></i><span>公告与讨论区保持同步</span></div>
      </div>
    </aside>

    <main class="fe-auth-main">
      <div class="fe-auth-box register-box">
        <h1 class="fe-auth-title">注册</h1>
        <p class="fe-auth-desc">填写账号信息完成注册，带 * 的为必填项。</p>

        <el-form
          v-if="pageFlag === 'register'"
          ref="registerFormRef"
          :model="registerForm"
          :rules="rules"
          label-position="top"
          @submit.prevent
        >
          <div class="fe-auth-field">
            <label class="fe-auth-label">账号 *</label>
            <el-form-item prop="zhanghao">
              <el-input v-model="registerForm.zhanghao" placeholder="请输入账号" size="large" />
            </el-form-item>
          </div>

          <div class="form-two">
            <div class="fe-auth-field">
              <label class="fe-auth-label">密码 *</label>
              <el-form-item prop="mima">
                <el-input v-model="registerForm.mima" type="password" placeholder="请输入密码" size="large" show-password />
              </el-form-item>
            </div>
            <div class="fe-auth-field">
              <label class="fe-auth-label">确认密码 *</label>
              <el-form-item prop="mima2">
                <el-input v-model="registerForm.mima2" type="password" placeholder="请再次输入密码" size="large" show-password />
              </el-form-item>
            </div>
          </div>

          <div class="form-two">
            <div class="fe-auth-field">
              <label class="fe-auth-label">姓名 *</label>
              <el-form-item prop="xingming">
                <el-input v-model="registerForm.xingming" placeholder="请输入姓名" size="large" />
              </el-form-item>
            </div>
            <div class="fe-auth-field">
              <label class="fe-auth-label">性别</label>
              <el-form-item prop="xingbie">
                <el-select v-model="registerForm.xingbie" placeholder="请选择性别" size="large" style="width: 100%">
                  <el-option v-for="(item, index) in xingbieOptions" :key="index" :label="item" :value="item" />
                </el-select>
              </el-form-item>
            </div>
          </div>

          <div class="fe-auth-field">
            <label class="fe-auth-label">手机 *</label>
            <el-form-item prop="shouji">
              <el-input v-model="registerForm.shouji" placeholder="请输入手机号" size="large" />
            </el-form-item>
          </div>

          <div class="fe-auth-field">
            <label class="fe-auth-label">头像</label>
            <file-upload
              tip="点击上传头像"
              action="file/upload"
              :limit="1"
              :multiple="true"
              :file-urls="registerForm.touxiang || ''"
              @change="touxiangChange"
            />
          </div>

          <el-button type="primary" size="large" class="auth-submit" @click="submitForm">注册</el-button>

          <div class="fe-auth-extra">
            <span class="link" @click="resetForm">重置表单</span>
            <router-link to="/login">已有账号？去登录 →</router-link>
          </div>
        </el-form>
      </div>
    </main>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import validate from '@front/utils/validate'

const route = useRoute()
const router = useRouter()

const pageFlag = route.query.pageFlag || 'register'
const tableName = route.query.role || 'yonghu'
const registerFormRef = ref<FormInstance>()
const xingbieOptions = ['男', '女']

const registerForm = reactive<Record<string, any>>({
  zhanghao: '',
  mima: '',
  mima2: '',
  xingming: '',
  xingbie: '',
  touxiang: '',
  shouji: ''
})

const rules = {
  zhanghao: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  mima: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  xingming: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  shouji: [{ required: true, validator: validate.isMobile, trigger: 'blur' }]
}

function touxiangChange(fileUrls: string) {
  registerForm.touxiang = fileUrls
}

function submitForm() {
  registerFormRef.value!.validate((valid) => {
    if (!valid) return
    if (!registerForm.zhanghao) return ElMessage.error('账号不能为空')
    if (registerForm.mima !== registerForm.mima2) return ElMessage.error('两次密码输入不一致')
    if (!registerForm.mima) return ElMessage.error('密码不能为空')
    if (!registerForm.xingming) return ElMessage.error('姓名不能为空')
    if (registerForm.shouji && !validate.isMobile2(registerForm.shouji)) return ElMessage.error('手机应输入手机格式')
    http.post(`${tableName}/register`, registerForm).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ message: '注册成功', type: 'success', duration: 1500, onClose: () => router.push('/login') })
      } else {
        ElMessage.error(res.data.msg)
      }
    })
  })
}

function resetForm() {
  registerFormRef.value?.resetFields()
}
</script>

<style scoped>
.fe-auth-brand {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: 0.4px;
}

.register-box {
  max-width: 420px;
}

.auth-submit {
  width: 100%;
  height: 46px;
  margin-top: 12px;
  font-size: 15px;
}

.form-two {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0 16px;
}

.fe-auth-extra .link {
  cursor: pointer;
}

:deep(.el-form-item) {
  margin-bottom: 0;
}

:deep(.el-form-item__error) {
  position: static;
  padding-top: 2px;
  font-size: 11px;
}

@media (max-width: 520px) {
  .form-two {
    grid-template-columns: 1fr;
  }
}
</style>
