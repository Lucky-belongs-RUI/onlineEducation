<template>
  <div>
    <div class="panel">
      <el-table
        :data="timetable"
        :span-method="objectSpanMethod"
        border
        :header-cell-style="{ background: '#d9e5fd', color: 'black', fontWeight: 1000 }"
        :cell-style="tableCellStyle"
      >
        <el-table-column prop="sjd" label="时间段" width="80" align="center" />
        <el-table-column prop="jc" label="节次" width="120" align="center">
          <template #default="scope">
            <div v-html="scope.row.jc" />
          </template>
        </el-table-column>
        <el-table-column v-for="(w, wi) in weeks" :key="wi" :prop="w" :label="weekLabels[wi]" align="center">
          <template #default="scope">
            <div @click="timetableClick(scope.row[w].id)">
              <h4>{{ scope.row[w].title }}</h4>
              <div v-html="scope.row[w].content" />
            </div>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, watch } from 'vue'

const props = defineProps({
  afternoonLength: { type: [String, Number], default: 4 },
  morningLength: { type: [String, Number], default: 4 },
  length: { type: [String, Number], default: 12 },
  events: { type: Array as () => any[], default: () => [] },
  time: { type: Array as () => any[], default: () => [] }
})
const emit = defineEmits(['timetableClick'])

const weeks = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun']
const weekLabels = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日']
const timetable = ref<any[]>([])
const allPalette = ['#f05261', '#48a8e4', '#ffd061', '#52db9a', '#70d3e6', '#3f51b5', '#f3d147', '#4adbc3', '#673ab7', '#f3db49', '#76bfcd', '#b495e1', '#ff9800', '#8bc34a']

function getRandomInt(min: number, max: number) {
  return Math.floor(Math.random() * (Math.floor(max) - Math.ceil(min) + 1)) + Math.ceil(min)
}

function timetableClick(e: any) {
  emit('timetableClick', e)
}

function tableCellStyle({ row, column }: any) {
  if (column.property !== 'jc' && column.property !== 'sjd' && row[column.property] && row[column.property].title !== undefined) {
    return `background-color:${allPalette[getRandomInt(0, allPalette.length - 1)]};color: #fff; border-radius:10px`
  }
}

function makeTimetable() {
  timetable.value = props.time.map((t: any) => ({
    sjd: t.sjd,
    jc: Number(t.sectionnum) + '<br><div style="font-size: 12px">(' + t.starttime + '-' + t.endtime + ')</div>',
    jc1: 0,
    mon: {}, tue: {}, wed: {}, thu: {}, fri: {}, sat: {}, sun: {}
  }))
  timetable.value.forEach((t, i) => (t.jc1 = i + 1))
  mergeData()
}

function mergeData() {
  if (props.events.length > 0 && timetable.value.length > 0) {
    props.events.forEach((ev) => {
      const week = weeks[ev.week - 1]
      timetable.value[ev.start - 1][week] = ev
    })
  }
}

function objectSpanMethod({ row, columnIndex }: any) {
  const w = weeks[columnIndex - 2]
  if (columnIndex === 0) {
    const ml = Number(props.morningLength)
    const al = Number(props.afternoonLength)
    const len = Number(props.length)
    const ri = timetable.value.indexOf(row)
    if (ri < ml) return ri === 0 ? { rowspan: ml, colspan: 1 } : { rowspan: 0, colspan: 0 }
    if (ri >= ml && ri < ml + al) return ri === ml ? { rowspan: al, colspan: 1 } : { rowspan: 0, colspan: 0 }
    if (ri === ml + al) return { rowspan: len - ml - al, colspan: 1 }
    return { rowspan: 0, colspan: 0 }
  }
  if (columnIndex >= 2) {
    if (row[w].title !== undefined && row.jc1 === row[w].start) {
      return { rowspan: row[w].end - row[w].start + 1, colspan: 1 }
    } else if (timetable.value.some((r) => r[w].start <= row.jc1 && r[w].end >= row.jc1)) {
      return { rowspan: 0, colspan: 1 }
    }
  }
}

watch(() => props.events, mergeData, { deep: true })
watch(() => props.time, makeTimetable, { deep: true })

makeTimetable()
</script>
