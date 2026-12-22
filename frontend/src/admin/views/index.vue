<template>
  <el-container class="index-container">
    <index-main />
  </el-container>
</template>

<script setup lang="ts">
import IndexMain from '@admin/components/index/IndexMain.vue'
</script>

<style lang="scss" scoped>
.index-container {
  position: absolute;
  width: 100%;
  top: 0;
  left: 0;
  bottom: 0;
  display: block;
}
</style>
