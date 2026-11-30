<script setup lang="ts">
import L from 'leaflet'
import { AlertTriangle } from 'lucide-vue-next'
import type { Recipient } from '~/utils/models'
import { isDelivered } from '~/utils/models'
// Route map (RouteMapView.swift): numbered stops joined by a dashed line; tap a stop for its card.
const props = defineProps<{ stops: Recipient[]; shiftId: string }>()
const store = useStore()
const el = ref<HTMLDivElement | null>(null)
const selection = ref<string | null>(null)
let map: L.Map | null = null
let layer: L.LayerGroup | null = null

const selected = computed(() => {
  const i = props.stops.findIndex((s) => s.id === selection.value)
  return i >= 0 ? { stop: props.stops[i]!, number: i + 1 } : null
})

function markerHTML(stop: Recipient, number: number) {
  const report = store.latestReport(props.shiftId, stop.id)
  const size = selection.value === stop.id ? 46 : 34
  const bg = !report ? 'rgb(var(--accent))' : isDelivered(report.outcome) ? 'rgb(var(--confirmed))' : 'rgb(var(--attention))'
  const label = !report ? String(number) : isDelivered(report.outcome) ? '✓' : '↩'
  return `<div style="width:${size}px;height:${size}px;background:${bg};font-size:${size * 0.45}px" class="flex items-center justify-center rounded-full border-[3px] border-white font-rounded font-bold text-white shadow-[0_2px_6px_rgba(0,0,0,.3)] transition-all">${label}</div>`
}

function draw() {
  if (!map || !layer) return
  layer.clearLayers()
  const points = props.stops.map((s) => L.latLng(s.latitude, s.longitude))
  if (points.length > 1) {
    L.polyline(points, { color: 'rgb(28,115,102)', opacity: 0.55, weight: 4, dashArray: '2 10', lineCap: 'round' }).addTo(layer)
  }
  props.stops.forEach((stop, i) => {
    const size = selection.value === stop.id ? 46 : 34
    L.marker([stop.latitude, stop.longitude], {
      icon: L.divIcon({ html: markerHTML(stop, i + 1), className: '', iconSize: [size, size], iconAnchor: [size / 2, size / 2] }),
      title: displayName(stop),
      keyboard: true,
      zIndexOffset: selection.value === stop.id ? 1000 : 0,
    }).on('click', () => (selection.value = stop.id)).addTo(layer!)
  })
}

onMounted(() => {
  map = L.map(el.value!, { zoomControl: true, attributionControl: true })
  // Standard OpenStreetMap tiles: no API key; attribution is required by the tile usage policy.
  L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 19,
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
  }).addTo(map)
  layer = L.layerGroup().addTo(map)
  map.on('click', () => (selection.value = null))
  const bounds = L.latLngBounds(props.stops.map((s) => [s.latitude, s.longitude]))
  if (bounds.isValid()) map.fitBounds(bounds, { padding: [48, 48] })
  else map.setView([37.8715, -122.273], 13)
  draw()
})
watch([selection, () => store.reports.length, () => props.stops], draw)
onBeforeUnmount(() => map?.remove())
</script>

<template>
  <div class="relative h-[480px] overflow-hidden rounded-card bg-card">
    <div ref="el" class="absolute inset-0" />
    <div class="pointer-events-none absolute inset-x-3 bottom-3 z-[500] flex justify-center">
      <div v-if="selected" class="pointer-events-auto flex w-full flex-col gap-2.5 rounded-card bg-card/90 p-3.5 shadow-lg backdrop-blur-md">
        <div class="flex items-center gap-3">
          <StopNumber :number="selected.number" :report="store.latestReport(shiftId, selected.stop.id)" />
          <div class="min-w-0">
            <p class="font-semibold">{{ displayName(selected.stop) }}</p>
            <p class="truncate text-[15px] text-muted">{{ fullAddress(selected.stop) }}</p>
          </div>
        </div>
        <p v-if="needsReview(selected.stop)" class="flex items-center gap-1.5 text-[15px] font-medium text-attention">
          <AlertTriangle class="size-4" />Notes disagree — open the stop to check
        </p>
        <p v-else-if="headline(selected.stop)" class="line-clamp-2 text-[15px]">{{ headline(selected.stop) }}</p>
        <BigButton :to="`/stop/${shiftId}/${selected.stop.id}`">Open stop</BigButton>
      </div>
      <p v-else class="rounded-full bg-card/90 px-3.5 py-2 text-[13px] font-medium shadow backdrop-blur">Tap a stop to see its instructions</p>
    </div>
  </div>
</template>
