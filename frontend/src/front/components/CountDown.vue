<template>
  <div>
    <p v-if="msTime.show" style="margin: 0">
      <span v-if="tipShow">{{ tipText }}:</span>
      <span v-if="!tipShow">{{ tipTextEnd }}:</span>
      <span v-if="msTime.day > 0"><span>{{ msTime.day }}</span><i>{{ dayTxt }}</i></span>
      <span>{{ msTime.hour }}</span><i>{{ hourTxt }}</i>
      <span>{{ msTime.minutes }}</span><i>{{ minutesTxt }}</i>
      <span>{{ msTime.seconds }}</span><i>{{ secondsTxt }}</i>
    </p>
    <p v-if="!msTime.show">{{ endText }}</p>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'

const props = defineProps({
  tipText: { type: String, default: '距离开始' },
  tipTextEnd: { type: String, default: '距离结束' },
  id: { type: String, default: '1' },
  currentTime: { type: Number, default: 0 },
  startTime: { type: Number, default: 0 },
  endTime: { type: Number, default: 0 },
  endText: { type: String, default: '已结束' },
  dayTxt: { type: String, default: ':' },
  hourTxt: { type: String, default: ':' },
  minutesTxt: { type: String, default: ':' },
  secondsTxt: { type: String, default: ':' },
  secondsFixed: { type: Boolean, default: false }
})
const emit = defineEmits(['start_callback', 'end_callback'])

const tipShow = ref(true)
const msTime = reactive({ show: false, day: '' as any, hour: '', minutes: '', seconds: '' })
let star = 0
let end = 0
let current = 0

watch(
  () => props.currentTime,
  () => gogogo()
)

onMounted(gogogo)

function gogogo() {
  star = props.startTime.toString().length === 10 ? props.startTime * 1000 : props.startTime
  end = props.endTime.toString().length === 10 ? props.endTime * 1000 : props.endTime
  if (props.currentTime) {
    current = props.currentTime.toString().length === 10 ? props.currentTime * 1000 : props.currentTime
  } else {
    current = new Date().getTime()
  }

  if (end < current) {
    msTime.show = false
    endMessage()
  } else if (current < star) {
    tipShow.value = true
    setTimeout(() => runTime(star, current, startMessage), 1)
  } else if ((end > current && star < current) || star === current) {
    tipShow.value = false
    msTime.show = true
    emit('start_callback', msTime.show)
    setTimeout(() => runTime(end, current, endMessage, true), 1)
  }
}

function runTime(startTime: number, endTime: number, callFun: () => void, type?: boolean) {
  let timeDistance = startTime - endTime
  if (timeDistance > 0) {
    msTime.show = true
    msTime.day = Math.floor(timeDistance / 86400000)
    timeDistance -= msTime.day * 86400000
    msTime.hour = Math.floor(timeDistance / 3600000) as any
    timeDistance -= Number(msTime.hour) * 3600000
    msTime.minutes = Math.floor(timeDistance / 60000) as any
    timeDistance -= Number(msTime.minutes) * 60000
    msTime.seconds = Math.floor(timeDistance / 1000).toFixed(0) as any
    if (Number(msTime.hour) < 10) msTime.hour = ('0' + msTime.hour) as any
    if (Number(msTime.minutes) < 10) msTime.minutes = ('0' + msTime.minutes) as any
    if (Number(msTime.seconds) < 10) msTime.seconds = ('0' + msTime.seconds) as any
    const s = Date.now()
    setTimeout(() => {
      if (type) runTime(end, endTime + 1000, callFun, true)
      else runTime(star, endTime + 1000, callFun)
    }, 1000 - (Date.now() - s))
  } else {
    callFun()
  }
}

function startMessage() {
  tipShow.value = false
  emit('start_callback', msTime.show)
  setTimeout(() => runTime(end, star, endMessage, true), 1)
}

function endMessage() {
  msTime.show = false
  if (props.currentTime <= 0) return
  emit('end_callback', msTime.show)
}
</script>
