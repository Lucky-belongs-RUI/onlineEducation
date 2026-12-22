const base = {
  get() {
    return {
      // 走 Vite 代理/同源部署，避免把后端地址写死成 localhost:8080
      url: '/onlineEducation/',
      name: 'onlineEducation',
      indexUrl: '/#/'
    }
  },
  getProjectName() {
    return {
      projectName: '课栈 CourseStack 在线课程商城'
    }
  }
}

export default base
