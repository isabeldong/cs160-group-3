<script setup lang="ts">
import type { Component } from 'vue'
import { Sun, Calendar, CircleUser, LayoutGrid, Users, MessageSquareWarning, ShoppingBag } from 'lucide-vue-next'
// The signed-in shell: bottom tab bar on phones (like the iOS TabView), sidebar on wider screens.
const store = useStore()
const route = useRoute()

interface Tab { to: string; label: string; icon: Component; badge?: number }
const tabs = computed<Tab[]>(() => {
  const me = store.currentUser
  if (!me) return []
  if (me.role === 'volunteer') {
    return [
      { to: '/today', label: 'Today', icon: Sun },
      { to: '/shifts', label: 'Shifts', icon: Calendar, badge: store.openShifts(me.id).length },
      { to: '/profile', label: 'Profile', icon: CircleUser },
    ]
  }
  return [
    { to: '/overview', label: 'Overview', icon: LayoutGrid },
    { to: '/coverage', label: 'Coverage', icon: Calendar, badge: store.shiftsNeedingAttention().length },
    { to: '/recipients', label: 'Recipients', icon: Users },
    { to: '/follow-ups', label: 'Follow-ups', icon: MessageSquareWarning, badge: store.openIssues.length + store.recipientsNeedingReview.length },
    { to: '/profile', label: 'Profile', icon: CircleUser },
  ]
})

// Detail pages belong to the tab they were opened from.
const sections: Record<string, string> = { stop: '/today', availability: '/shifts', routes: '/overview' }
function isActive(tab: Tab) {
  const first = '/' + (route.path.split('/')[1] ?? '')
  return first === tab.to || sections[first.slice(1)] === tab.to
}
</script>

<template>
  <div class="min-h-dvh bg-surface [--tabbar-h:calc(56px+env(safe-area-inset-bottom))] md:[--tabbar-h:0px]">
    <!-- Sidebar (tablet / desktop) -->
    <nav class="fixed inset-y-0 left-0 z-30 hidden w-60 flex-col gap-1 border-r border-line bg-card/60 px-3 py-6 backdrop-blur md:flex" aria-label="Main">
      <div class="mb-6 flex items-center gap-2.5 px-2">
        <span class="inline-flex size-9 items-center justify-center rounded-[10px] bg-accent text-white"><ShoppingBag class="size-5" :stroke-width="2.5" /></span>
        <span class="font-semibold leading-tight">Meals on Wheels<br><span class="text-sm font-normal text-muted">Helper</span></span>
      </div>
      <NuxtLink v-for="tab in tabs" :key="tab.to" :to="tab.to"
        :class="['flex items-center gap-3 rounded-xl px-3 py-2.5 text-[15px] font-medium transition', isActive(tab) ? 'bg-accent/15 text-accent' : 'text-ink hover:bg-line/50']">
        <component :is="tab.icon" class="size-5" :stroke-width="2.25" />
        <span class="flex-1">{{ tab.label }}</span>
        <span v-if="tab.badge" class="min-w-5 rounded-full bg-danger px-1.5 text-center text-xs font-semibold leading-5 text-white">{{ tab.badge }}</span>
      </NuxtLink>
      <p class="mt-auto px-3 text-xs text-muted">{{ store.currentUser?.name }}<br>{{ store.currentUser ? roleInfo[store.currentUser.role].title : '' }}</p>
    </nav>

    <main class="px-4 pb-[calc(var(--tabbar-h)+1.5rem)] md:ml-60 md:px-8">
      <div class="mx-auto w-full max-w-3xl">
        <slot />
      </div>
    </main>

    <!-- Tab bar (phones) -->
    <nav class="fixed inset-x-0 bottom-0 z-30 flex border-t border-line bg-card/85 pb-[env(safe-area-inset-bottom)] backdrop-blur-md md:hidden" aria-label="Main">
      <NuxtLink v-for="tab in tabs" :key="tab.to" :to="tab.to"
        :class="['relative flex h-14 flex-1 flex-col items-center justify-center gap-0.5 text-[10px] font-medium', isActive(tab) ? 'text-accent' : 'text-muted']">
        <component :is="tab.icon" class="size-6" :stroke-width="2.25" />
        {{ tab.label }}
        <span v-if="tab.badge" class="absolute left-1/2 top-1 ml-2 min-w-[18px] rounded-full bg-danger px-1 text-center text-[11px] font-semibold leading-[18px] text-white">{{ tab.badge }}</span>
      </NuxtLink>
    </nav>
  </div>
</template>
