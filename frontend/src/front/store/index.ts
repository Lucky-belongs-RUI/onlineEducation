import { defineStore } from 'pinia'

export const useAppStore = defineStore('app', {
  state: () => ({
    audio: [] as any[],
    audioIndex: -1
  }),
  actions: {
    setAudio() {
      this.audio = []
      this.audioIndex = -1
    }
  }
})
