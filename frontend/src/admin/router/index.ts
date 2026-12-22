import { createRouter, createWebHashHistory, type RouteRecordRaw } from 'vue-router'

import Index from '@admin/views/index.vue'
import Home from '@admin/views/home.vue'
import Login from '@admin/views/login.vue'
import NotFound from '@admin/views/404.vue'
import UpdatePassword from '@admin/views/update-password.vue'
import Pay from '@admin/views/pay.vue'
import Register from '@admin/views/register.vue'
import Center from '@admin/views/center.vue'

import ForumList from '@admin/views/modules/forum/list.vue'
import NewsList from '@admin/views/modules/news/list.vue'
import AboutusList from '@admin/views/modules/aboutus/list.vue'
import KechengwenjianList from '@admin/views/modules/kechengwenjian/list.vue'
import KechengfenleiList from '@admin/views/modules/kechengfenlei/list.vue'
import YonghuList from '@admin/views/modules/yonghu/list.vue'
import KechengxinxiList from '@admin/views/modules/kechengxinxi/list.vue'
import XianxiakechengList from '@admin/views/modules/xianxiakecheng/list.vue'
import XianxiakechengfenleiList from '@admin/views/modules/xianxiakechengfenlei/list.vue'
import ConfigList from '@admin/views/modules/config/list.vue'
import DiscussgoumaixinxiList from '@admin/views/modules/discussgoumaixinxi/list.vue'
import GoumaixinxiList from '@admin/views/modules/goumaixinxi/list.vue'
import NewstypeList from '@admin/views/modules/newstype/list.vue'

export const routes: RouteRecordRaw[] = [
  {
    path: '/',
    name: '系统首页',
    component: Index,
    children: [
      {
        path: '/',
        // 子路由不能与父路由同名，Vue Router 4 会直接抛错
        name: '首页',
        component: Home,
        meta: { icon: '', title: 'center', affix: true }
      },
      {
        path: '/updatePassword',
        name: '修改密码',
        component: UpdatePassword,
        meta: { icon: '', title: 'updatePassword' }
      },
      {
        path: '/pay',
        name: '支付',
        component: Pay,
        meta: { icon: '', title: 'pay' }
      },
      {
        path: '/center',
        name: '个人信息',
        component: Center,
        meta: { icon: '', title: 'center' }
      },
      { path: '/forum', name: '互动交流', component: ForumList },
      { path: '/news', name: '公告信息', component: NewsList },
      { path: '/aboutus', name: '关于我们', component: AboutusList },
      { path: '/kechengwenjian', name: '课程文件', component: KechengwenjianList },
      { path: '/kechengfenlei', name: '课程分类', component: KechengfenleiList },
      { path: '/yonghu', name: '用户', component: YonghuList },
      { path: '/kechengxinxi', name: '课程信息', component: KechengxinxiList },
      { path: '/xianxiakecheng', name: '线下课程', component: XianxiakechengList },
      { path: '/xianxiakechengfenlei', name: '线下课程分类', component: XianxiakechengfenleiList },
      { path: '/config', name: '轮播图管理', component: ConfigList },
      { path: '/discussgoumaixinxi', name: '购买信息评论', component: DiscussgoumaixinxiList },
      { path: '/goumaixinxi', name: '购买信息', component: GoumaixinxiList },
      { path: '/newstype', name: '公告信息分类', component: NewstypeList }
    ]
  },
  {
    path: '/login',
    name: 'login',
    component: Login,
    meta: { icon: '', title: 'login' }
  },
  {
    path: '/register',
    name: 'register',
    component: Register,
    meta: { icon: '', title: 'register' }
  },
  {
    path: '/:pathMatch(.*)*',
    component: NotFound
  }
]

const router = createRouter({
  history: createWebHashHistory(),
  routes
})

export default router
