import { defineStore } from 'pinia'
import type { RouteLocationNormalized } from 'vue-router'

export interface TagView {
  path: string
  name?: string
  meta: RouteLocationNormalized['meta']
  title?: string
}

interface State {
  visitedViews: TagView[]
  cachedViews: string[]
}

export const useTagsViewStore = defineStore('tagsView', {
  state: (): State => ({
    visitedViews: [],
    cachedViews: []
  }),
  actions: {
    addVisitedView(view: RouteLocationNormalized) {
      if (this.visitedViews.some((v) => v.path === view.path)) return
      this.visitedViews.push({
        ...view,
        title: view.meta.title || 'no-name'
      } as TagView)
    },
    addCachedView(view: RouteLocationNormalized) {
      const name = view.name as string
      if (this.cachedViews.includes(name)) return
      if (!view.meta.noCache) {
        this.cachedViews.push(name)
      }
    },
    addView(view: RouteLocationNormalized) {
      this.addVisitedView(view)
      this.addCachedView(view)
    },
    delVisitedView(view: TagView): TagView[] {
      for (const [i, v] of this.visitedViews.entries()) {
        if (v.path === view.path) {
          this.visitedViews.splice(i, 1)
          break
        }
      }
      return [...this.visitedViews]
    },
    delCachedView(view: TagView): string[] {
      const name = view.name as string
      const index = this.cachedViews.indexOf(name)
      if (index > -1) {
        this.cachedViews.splice(index, 1)
      }
      return [...this.cachedViews]
    },
    delView(view: TagView) {
      this.delVisitedView(view)
      this.delCachedView(view)
      return {
        visitedViews: [...this.visitedViews],
        cachedViews: [...this.cachedViews]
      }
    },
    delOthersVisitedViews(view: TagView) {
      this.visitedViews = this.visitedViews.filter((v) => v.meta.affix || v.path === view.path)
    },
    delOthersCachedViews(view: TagView) {
      const name = view.name as string
      const index = this.cachedViews.indexOf(name)
      if (index > -1) {
        this.cachedViews = this.cachedViews.slice(index, index + 1)
      } else {
        this.cachedViews = []
      }
    },
    delOthersViews(view: TagView) {
      this.delOthersVisitedViews(view)
      this.delOthersCachedViews(view)
    },
    delAllVisitedViews() {
      this.visitedViews = this.visitedViews.filter((tag) => tag.meta.affix)
    },
    delAllCachedViews() {
      this.cachedViews = []
    },
    delAllViews() {
      this.delAllVisitedViews()
      this.delAllCachedViews()
    },
    updateVisitedView(view: TagView) {
      for (let v of this.visitedViews) {
        if (v.path === view.path) {
          Object.assign(v, view)
          break
        }
      }
    }
  }
})
