import storage from './storage'
import menu from './menu'

interface MenuItem {
  roleName: string
  backMenu: { child: { tableName: string; buttons: string[] }[] }[]
}

/**
 * 是否有权限
 */
export function isAuth(tableName: string, key: string): boolean {
  let role = storage.get('role')
  if (!role) {
    role = '管理员'
  }
  const menus = menu.list() as unknown as MenuItem[]
  for (const m of menus) {
    if (m.roleName === role) {
      for (const bm of m.backMenu) {
        for (const child of bm.child) {
          if (tableName === child.tableName) {
            const buttons = child.buttons.join(',')
            return buttons.indexOf(key) !== -1 || false
          }
        }
      }
    }
  }
  return false
}

function pad(n: number): string {
  return n < 10 ? '0' + n : String(n)
}

/**
 * 当前时间 yyyy-MM-dd HH:mm:ss
 */
export function getCurDateTime(): string {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ` +
    `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}

/**
 * 当前日期 yyyy-MM-dd
 */
export function getCurDate(): string {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}
