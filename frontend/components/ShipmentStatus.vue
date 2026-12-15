<script setup lang="ts">
import { computed } from "vue";

const props = defineProps<{ status: string }>();

const labels: Record<string, string> = {
  pending: "Pending",
  in_transit: "In transit",
  delivered: "Delivered",
};

const label = computed(() => labels[props.status] ?? "Unknown");
</script>

<template>
  <span class="shipment-status" :data-status="status">{{ label }}</span>
</template>
