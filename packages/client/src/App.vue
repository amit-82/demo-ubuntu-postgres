<script setup lang="ts">
import { ref } from "vue";

const pingResult = ref<string>("");
const loading = ref(false);

async function ping() {
  loading.value = true;
  try {
    const res = await fetch("/api/ping");
    pingResult.value = await res.text();
  } catch (err) {
    pingResult.value = `Error: ${String(err)}`;
  } finally {
    loading.value = false;
  }
}
</script>

<template>
  <main>
    <h1>Express + Vue</h1>
    <p>A TypeScript app using npm workspaces.</p>
    <button :disabled="loading" @click="ping">
      {{ loading ? "Pinging…" : "Ping the server" }}
    </button>
    <p v-if="pingResult">
      Server replied: <strong>{{ pingResult }}</strong>
    </p>
  </main>
</template>

<style scoped>
main {
  font-family: system-ui, sans-serif;
  max-width: 480px;
  margin: 4rem auto;
  text-align: center;
}
button {
  padding: 0.5rem 1rem;
  font-size: 1rem;
  cursor: pointer;
}
</style>
