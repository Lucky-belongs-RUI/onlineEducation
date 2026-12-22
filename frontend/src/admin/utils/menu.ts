const menu = {
  list(): any[] {
    return [
      {
        backMenu: [
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-form', buttons: ['新增', '查看', '修改', '删除'], menu: '用户', menuJump: '列表', tableName: 'yonghu' }
            ],
            menu: '用户管理'
          },
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-phone', buttons: ['新增', '查看', '修改', '删除'], menu: '课程分类', menuJump: '列表', tableName: 'kechengfenlei' }
            ],
            menu: '课程分类管理'
          },
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除', '购买课程'], appFrontIcon: 'cuIcon-skin', buttons: ['新增', '查看', '修改', '删除'], menu: '课程信息', menuJump: '列表', tableName: 'kechengxinxi' },
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-location', buttons: ['新增', '查看', '修改', '删除'], menu: '线下课程', menuJump: '列表', tableName: 'xianxiakecheng' },
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-tag', buttons: ['新增', '查看', '修改', '删除'], menu: '线下课程分类', menuJump: '列表', tableName: 'xianxiakechengfenlei' }
            ],
            menu: '课程信息管理'
          },
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除', '支付', '查看评论', '发送文件'], appFrontIcon: 'cuIcon-album', buttons: ['查看', '修改', '删除', '发送文件', '查看评论'], menu: '购买信息', menuJump: '列表', tableName: 'goumaixinxi' }
            ],
            menu: '购买信息管理'
          },
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-skin', buttons: ['查看', '修改', '删除'], menu: '课程文件', menuJump: '列表', tableName: 'kechengwenjian' }
            ],
            menu: '课程文件管理'
          },
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-group', buttons: ['查看', '修改', '删除'], menu: '互动交流', tableName: 'forum' }
            ],
            menu: '互动交流'
          },
          {
            child: [
              { allButtons: ['查看', '修改'], appFrontIcon: 'cuIcon-list', buttons: ['查看', '修改'], menu: '关于我们', tableName: 'aboutus' },
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-shop', buttons: ['查看', '修改'], menu: '轮播图管理', tableName: 'config' },
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-news', buttons: ['新增', '查看', '修改', '删除'], menu: '公告信息', tableName: 'news' }
            ],
            menu: '系统管理'
          }
        ],
        frontMenu: [
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除', '购买课程'], appFrontIcon: 'cuIcon-send', buttons: ['查看', '购买课程'], menu: '课程信息列表', menuJump: '列表', tableName: 'kechengxinxi' }
            ],
            menu: '课程信息模块'
          }
        ],
        hasBackLogin: '是',
        hasBackRegister: '否',
        hasFrontLogin: '否',
        hasFrontRegister: '否',
        roleName: '管理员',
        tableName: 'users'
      },
      {
        backMenu: [
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除', '支付', '查看评论', '发送文件'], appFrontIcon: 'cuIcon-album', buttons: ['查看', '支付'], menu: '购买信息', menuJump: '列表', tableName: 'goumaixinxi' }
            ],
            menu: '购买信息管理'
          },
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除'], appFrontIcon: 'cuIcon-skin', buttons: ['查看'], menu: '课程文件', menuJump: '列表', tableName: 'kechengwenjian' }
            ],
            menu: '课程文件管理'
          }
        ],
        frontMenu: [
          {
            child: [
              { allButtons: ['新增', '查看', '修改', '删除', '购买课程'], appFrontIcon: 'cuIcon-send', buttons: ['查看', '购买课程'], menu: '课程信息列表', menuJump: '列表', tableName: 'kechengxinxi' }
            ],
            menu: '课程信息模块'
          }
        ],
        hasBackLogin: '否',
        hasBackRegister: '否',
        hasFrontLogin: '是',
        hasFrontRegister: '是',
        roleName: '用户',
        tableName: 'yonghu'
      }
    ]
  }
}

export default menu
