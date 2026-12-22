const storage = {
  set(key: string, value: unknown) {
    localStorage.setItem(key, JSON.stringify(value))
  },
  get(key: string): string {
    const v = localStorage.getItem(key)
    return v ? v.replace('"', '').replace('"', '') : ''
  },
  getObj<T = any>(key: string): T | null {
    const v = localStorage.getItem(key)
    return v ? (JSON.parse(v) as T) : null
  },
  remove(key: string) {
    localStorage.removeItem(key)
  },
  clear() {
    localStorage.clear()
  }
}

export default storage
