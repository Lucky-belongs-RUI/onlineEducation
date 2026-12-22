import menu from '@front/config/menu'

export function isAuth(tableName: string, key: string): boolean {
  let role = localStorage.getItem('UserTableName')
  if (!role) role = 'users'
  const menus = menu.list()
  for (let i = 0; i < menus.length; i++) {
    if (menus[i].tableName == role) {
      for (let j = 0; j < menus[i].frontMenu.length; j++) {
        for (let k = 0; k < menus[i].frontMenu[j].child.length; k++) {
          if (tableName == menus[i].frontMenu[j].child[k].tableName) {
            const buttons = menus[i].frontMenu[j].child[k].buttons.join(',')
            return buttons.indexOf(key) !== -1 || false
          }
        }
      }
    }
  }
  return false
}

export function isBackAuth(tableName: string, key: string): boolean {
  const role = localStorage.getItem('UserTableName')
  const menus = menu.list()
  for (let i = 0; i < menus.length; i++) {
    if (menus[i].tableName == role) {
      for (let j = 0; j < menus[i].backMenu.length; j++) {
        for (let k = 0; k < menus[i].backMenu[j].child.length; k++) {
          if (tableName == menus[i].backMenu[j].child[k].tableName) {
            const buttons = menus[i].backMenu[j].child[k].buttons.join(',')
            return buttons.indexOf(key) !== -1 || false
          }
        }
      }
    }
  }
  return false
}

function pad(n: number) {
  return n < 10 ? '0' + n : '' + n
}

export function getCurDateTime(): string {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}

export function getCurDate(): string {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}
