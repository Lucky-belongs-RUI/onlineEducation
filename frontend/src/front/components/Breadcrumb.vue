<template>
  <div class="breadcrumb">
    <el-breadcrumb :separator="separator">
      <el-breadcrumb-item>首页</el-breadcrumb-item>
      <el-breadcrumb-item v-for="(item, index) in breadcrumbItem" :key="index">{{ item.name }}</el-breadcrumb-item>
    </el-breadcrumb>
  </div>
</template>

<script setup lang="ts">
defineProps({
  separator: { type: String, default: '/' },
  breadcrumbItem: { type: Array as () => any[], default: () => [] }
})
</script>

<style scoped>
.breadcrumb {
  width: 1000px;
  height: 60px;
  line-height: 60px;
  margin: 15px auto 50px;
  padding-left: 10px;
  border-radius: 5px;
  background-color: #f90;
}
</style>
