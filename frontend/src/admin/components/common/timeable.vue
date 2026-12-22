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
            <div v-html="scope.row.jc"></div>
          </template>
        </el-table-column>
        <el-table-column v-for="w in weeks" :key="w" :prop="w" :label="weekLabel[w]" align="center">
          <template #default="scope">
            <h4>{{ scope.row[w].title }}</h4>
            <div v-html="scope.row[w].content"></div>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'

const props = defineProps({
  afternoonLength: { type: [String, Number], default: 4 },
  morningLength: { type: [String, Number], default: 4 },
  length: { type: [String, Number], default: 12 },
  events: { type: Array as () => any[], default: () => [] },
  time: { type: Array as () => any[], default: () => [] }
})

const timetable = ref<any[]>([])
const weeks = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun']
const weekLabel: Record<string, string> = {
  mon: '星期一',
  tue: '星期二',
  wed: '星期三',
  thu: '星期四',
  fri: '星期五',
  sat: '星期六',
  sun: '星期日'
}
const allPalette = [
  '#f05261', '#48a8e4', '#ffd061', '#52db9a', '#70d3e6', '#52db9a', '#3f51b5',
  '#f3d147', '#4adbc3', '#673ab7', '#f3db49', '#76bfcd', '#b495e1', '#ff9800', '#8bc34a'
]

function getRandomInt(min: number, max: number) {
  min = Math.ceil(min)
  max = Math.floor(max)
  return Math.floor(Math.random() * (max - min + 1)) + min
}

function tableCellStyle(data: any) {
  const row = data.row
  const column = data.column
  if (column.property !== 'jc' && column.property !== 'sjd' && row[column.property].title !== undefined) {
    return `background-color:${allPalette[getRandomInt(0, allPalette.length - 1)]};color: #fff; border-radius:10px`
  }
}

function makeTimetable() {
  timetable.value = []
  for (let i = 0; i < props.time.length; i++) {
    const one: any = {
      sjd: props.time[i].sjd,
      jc: Number(props.time[i].sectionnum) + '<br><div style="font-size: 12px">(' + props.time[i].starttime + '-' + props.time[i].endtime + ')</div>',
      jc1: i + 1,
      mon: {}, tue: {}, wed: {}, thu: {}, fri: {}, sat: {}, sun: {}
    }
    timetable.value.push(one)
  }
  mergeData()
}

function mergeData() {
  if (props.events.length > 0 && timetable.value.length > 0) {
    for (let i = 0; i < props.events.length; i++) {
      const week = weeks[props.events[i].week - 1]
      timetable.value[props.events[i].start - 1][week] = props.events[i]
    }
  }
}

function objectSpanMethod(data: any) {
  const { row, columnIndex, rowIndex } = data
  const w = weeks[columnIndex - 2]
  if (columnIndex === 0) {
    if (rowIndex < props.morningLength) {
      if (rowIndex === 0) return { rowspan: props.morningLength, colspan: 1 }
      return { rowspan: 0, colspan: 0 }
    } else if (rowIndex > props.morningLength - 1 && rowIndex < Number(props.morningLength) + Number(props.afternoonLength)) {
      if (rowIndex === props.morningLength) return { rowspan: props.afternoonLength, colspan: 1 }
      return { rowspan: 0, colspan: 0 }
    } else {
      if (rowIndex === Number(props.morningLength) + Number(props.afternoonLength)) {
        return { rowspan: Number(props.length) - Number(props.morningLength) - Number(props.afternoonLength), colspan: 1 }
      }
      return { rowspan: 0, colspan: 0 }
    }
  }
  if (columnIndex >= 2) {
    if (row[w].title !== undefined && row.jc1 === row[w].start) {
      return { rowspan: row[w].end - row[w].start + 1, colspan: 1 }
    } else if (timetable.value.some((r) => r[w].start <= row.jc1 && r[w].end >= row.jc1)) {
      return { rowspan: 0, colspan: 1 }
    }
  }
}

onMounted(makeTimetable)
watch(() => props.events, mergeData, { deep: true })
watch(() => props.time, makeTimetable, { deep: true })
</script>
