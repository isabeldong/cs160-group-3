<script setup lang="ts">
// The signed-in shell: bottom tab bar on phones, sidebar on wider screens.
const store = useStore()
const route = useRoute()

interface Tab { to: string; label: string; icon: string; badge?: number }
const tabs = computed<Tab[]>(() => {
  const me = store.currentUser
  if (!me) return []
  if (me.role === 'volunteer') {
    return [
      { to: '/today', label: 'Today', icon: 'i-lucide-sun' },
      { to: '/shifts', label: 'Shifts', icon: 'i-lucide-calendar', badge: store.openShifts(me.id).length },
      { to: '/profile', label: 'Profile', icon: 'i-lucide-circle-user' },
    ]
  }
  return [
    { to: '/overview', label: 'Overview', icon: 'i-lucide-layout-grid' },
    { to: '/coverage', label: 'Coverage', icon: 'i-lucide-calendar', badge: store.shiftsNeedingAttention().length },
    { to: '/recipients', label: 'Recipients', icon: 'i-lucide-users' },
    { to: '/follow-ups', label: 'Follow-ups', icon: 'i-lucide-inbox', badge: store.openIssues.length + store.recipientsNeedingReview.length },
    { to: '/profile', label: 'Profile', icon: 'i-lucide-circle-user' },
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
  <div class="min-h-dvh [--tabbar-h:calc(60px+env(safe-area-inset-bottom))] md:[--tabbar-h:0px]">
    <!-- Sidebar (tablet / desktop) -->
    <nav class="fixed inset-y-0 left-0 z-30 hidden w-56 flex-col border-r border-default bg-card px-3 py-5 md:flex" aria-label="Main">
      <p class="mb-6 px-2.5 text-sm font-semibold text-highlighted">Meals on Wheels <span class="font-normal text-muted">Helper</span></p>
      <div class="flex flex-col gap-0.5">
        <NuxtLink v-for="tab in tabs" :key="tab.to" :to="tab.to"
          :class="['flex items-center gap-2.5 rounded-md px-2.5 py-2 text-sm transition-colors', isActive(tab) ? 'bg-elevated font-medium text-highlighted' : 'text-muted hover:bg-elevated/60 hover:text-default']">
          <UIcon :name="tab.icon" class="size-4" />
          <span class="flex-1">{{ tab.label }}</span>
          <UBadge v-if="tab.badge" :label="String(tab.badge)" color="error" variant="subtle" size="sm" />
        </NuxtLink>
      </div>
      <SaveStatus v-if="store.isCoordinator" class="mt-auto px-2.5 pb-3" />
      <div v-if="store.currentUser" :class="['flex items-center gap-2.5 border-t border-default px-2.5 pt-4', store.isCoordinator ? '' : 'mt-auto']">
        <Avatar :initials="initials(store.currentUser.name)" :size="30" />
        <div class="min-w-0 text-xs">
          <p class="truncate font-medium text-highlighted">{{ store.currentUser.name }}</p>
          <p class="text-muted">{{ roleInfo[store.currentUser.role].title }}</p>
        </div>
      </div>
    </nav>

    <!-- Save state on phones: only while saving or after a failure. -->
    <div v-if="store.isCoordinator && (store.pendingSaves > 0 || store.saveFailure)"
      class="fixed right-3 top-[max(0.75rem,env(safe-area-inset-top))] z-40 rounded-full border border-default bg-card px-2.5 py-1 shadow-sm md:hidden">
      <SaveStatus />
    </div>

    <main class="px-4 pb-[calc(var(--tabbar-h)+1.5rem)] md:ml-56 md:px-10">
      <div class="mx-auto w-full max-w-3xl">
        <slot />
      </div>
    </main>

    <!-- Tab bar (phones) -->
    <nav class="fixed inset-x-0 bottom-0 z-30 flex border-t border-default bg-card pb-[env(safe-area-inset-bottom)] md:hidden" aria-label="Main">
      <NuxtLink v-for="tab in tabs" :key="tab.to" :to="tab.to"
        :class="['relative flex h-[60px] flex-1 flex-col items-center justify-center gap-1 text-[11px]', isActive(tab) ? 'font-medium text-primary' : 'text-muted']">
        <UIcon :name="tab.icon" class="size-5" />
        {{ tab.label }}
        <span v-if="tab.badge" class="absolute left-1/2 top-2 ml-1.5 min-w-4 rounded-full bg-error px-1 text-center text-[10px] font-semibold leading-4 text-white">{{ tab.badge }}</span>
      </NuxtLink>
    </nav>
  </div>
</template>
