<script setup lang="ts">
defineProps<{ eyebrow?: string, title: string, lede?: string }>()
</script>

<template>
  <header class="hero" style="grid-template-columns: minmax(0, 1fr)">
    <div>
      <span v-if="eyebrow" class="eyebrow">{{ eyebrow }}</span>
      <h1 class="h-page">{{ title }}</h1>
      <p v-if="lede" class="lede" style="margin-top: 1.1rem">{{ lede }}</p>
      <slot />
    </div>
  </header>
</template>
