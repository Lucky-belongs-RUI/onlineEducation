import { createRouter, createWebHashHistory } from 'vue-router'

const Index = () => import('@front/pages/index.vue')
const Home = () => import('@front/pages/home/home.vue')
const Login = () => import('@front/pages/login/login.vue')
const Register = () => import('@front/pages/register/register.vue')
const Center = () => import('@front/pages/center/center.vue')
const Forum = () => import('@front/pages/forum/list.vue')
const ForumAdd = () => import('@front/pages/forum/add.vue')
const ForumDetail = () => import('@front/pages/forum/detail.vue')
const MyForumList = () => import('@front/pages/forum/myForumList.vue')
const Storeup = () => import('@front/pages/storeup/list.vue')
const News = () => import('@front/pages/news/news-list.vue')
const NewsDetail = () => import('@front/pages/news/news-detail.vue')
const Pay = () => import('@front/pages/pay.vue')

const YonghuList = () => import('@front/pages/yonghu/list.vue')
const YonghuDetail = () => import('@front/pages/yonghu/detail.vue')
const YonghuAdd = () => import('@front/pages/yonghu/add.vue')
const KechengfenleiList = () => import('@front/pages/kechengfenlei/list.vue')
const KechengfenleiDetail = () => import('@front/pages/kechengfenlei/detail.vue')
const KechengfenleiAdd = () => import('@front/pages/kechengfenlei/add.vue')
const KechengxinxiList = () => import('@front/pages/kechengxinxi/list.vue')
const KechengxinxiDetail = () => import('@front/pages/kechengxinxi/detail.vue')
const KechengxinxiAdd = () => import('@front/pages/kechengxinxi/add.vue')
const XianxiakechengList = () => import('@front/pages/xianxiakecheng/list.vue')
const XianxiakechengDetail = () => import('@front/pages/xianxiakecheng/detail.vue')
const AiAssistant = () => import('@front/pages/ai/index.vue')
const GoumaixinxiList = () => import('@front/pages/goumaixinxi/list.vue')
const GoumaixinxiDetail = () => import('@front/pages/goumaixinxi/detail.vue')
const GoumaixinxiAdd = () => import('@front/pages/goumaixinxi/add.vue')
const KechengwenjianList = () => import('@front/pages/kechengwenjian/list.vue')
const KechengwenjianDetail = () => import('@front/pages/kechengwenjian/detail.vue')
const KechengwenjianAdd = () => import('@front/pages/kechengwenjian/add.vue')
const AboutusList = () => import('@front/pages/aboutus/list.vue')
const AboutusDetail = () => import('@front/pages/aboutus/detail.vue')
const AboutusAdd = () => import('@front/pages/aboutus/add.vue')
const DiscussList = () => import('@front/pages/discussgoumaixinxi/list.vue')
const DiscussDetail = () => import('@front/pages/discussgoumaixinxi/detail.vue')
const DiscussAdd = () => import('@front/pages/discussgoumaixinxi/add.vue')

const router = createRouter({
  history: createWebHashHistory(),
  routes: [
    { path: '/', redirect: '/index/home' },
    {
      path: '/index',
      component: Index,
      children: [
        { path: 'home', component: Home },
        { path: 'center', component: Center },
        { path: 'pay', component: Pay },
        { path: 'forum', component: Forum },
        { path: 'forumAdd', component: ForumAdd },
        { path: 'forumDetail', component: ForumDetail },
        { path: 'myForumList', component: MyForumList },
        { path: 'storeup', component: Storeup },
        { path: 'news', component: News },
        { path: 'newsDetail', component: NewsDetail },
        { path: 'yonghu', component: YonghuList },
        { path: 'yonghuDetail', component: YonghuDetail },
        { path: 'yonghuAdd', component: YonghuAdd },
        { path: 'kechengfenlei', component: KechengfenleiList },
        { path: 'kechengfenleiDetail', component: KechengfenleiDetail },
        { path: 'kechengfenleiAdd', component: KechengfenleiAdd },
        { path: 'kechengxinxi', component: KechengxinxiList },
        { path: 'kechengxinxiDetail', component: KechengxinxiDetail },
        { path: 'kechengxinxiAdd', component: KechengxinxiAdd },
        { path: 'xianxiakecheng', component: XianxiakechengList },
        { path: 'xianxiakechengDetail', component: XianxiakechengDetail },
        { path: 'ai', component: AiAssistant },
        { path: 'goumaixinxi', component: GoumaixinxiList },
        { path: 'goumaixinxiDetail', component: GoumaixinxiDetail },
        { path: 'goumaixinxiAdd', component: GoumaixinxiAdd },
        { path: 'kechengwenjian', component: KechengwenjianList },
        { path: 'kechengwenjianDetail', component: KechengwenjianDetail },
        { path: 'kechengwenjianAdd', component: KechengwenjianAdd },
        { path: 'aboutus', component: AboutusList },
        { path: 'aboutusDetail', component: AboutusDetail },
        { path: 'aboutusAdd', component: AboutusAdd },
        { path: 'discussgoumaixinxi', component: DiscussList },
        { path: 'discussgoumaixinxiDetail', component: DiscussDetail },
        { path: 'discussgoumaixinxiAdd', component: DiscussAdd }
      ]
    },
    { path: '/login', component: Login },
    { path: '/register', component: Register }
  ]
})

export default router
