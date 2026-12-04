<script setup lang="ts">
import { ref } from 'vue'

const props = withDefaults(defineProps<{ text: string, label?: string }>(), { label: 'Shell' })

const copied = ref(false)

async function copy() {
  try {
    await navigator.clipboard.writeText(props.text)
    copied.value = true
    setTimeout(() => { copied.value = false }, 1600)
  }
  catch { /* clipboard blocked: the text is selectable anyway */ }
}
</script>

<template>
  <div class="code">
    <div class="code-bar">
      <span>{{ label }}</span>
      <button type="button" class="copy" :data-copied="copied" @click="copy">
        {{ copied ? 'Copied' : 'Copy' }}
      </button>
    </div>
    <pre><code>{{ text }}</code></pre>
  </div>
</template>
