<script setup lang="ts">
import { LogOut, Phone, RotateCcw, ChevronRight } from 'lucide-vue-next'
const store = useStore()
const user = computed(() => store.currentUser!)
const confirmReset = ref(false)
const available = computed(() =>
  user.value.availability.filter((d) => d.isAvailable).sort((a, b) => displayOrder(a.weekday) - displayOrder(b.weekday)).map((d) => weekdayShort(d.weekday)))
function reset() {
  confirmReset.value = false
  void store.loadDemoData()
}
</script>

<template>
  <div class="flex flex-col gap-6">
    <PageHeader title="Profile" />

    <AppCard>
      <div class="flex items-center gap-4 py-1">
        <Avatar :initials="initials(user.name)" :size="60" />
        <div class="flex flex-col items-start gap-1">
          <p class="text-xl font-bold">{{ user.name }}</p>
          <p class="text-muted">{{ user.email }}</p>
          <Pill :text="roleInfo[user.role].title" :icon="roleInfo[user.role].icon" tone="accent" />
        </div>
      </div>
    </AppCard>

    <template v-if="user.role === 'volunteer'">
      <section class="flex flex-col gap-1.5">
        <h2 class="caption-title px-1">Your availability</h2>
        <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
          <p class="px-4 py-3">{{ available.length ? available.join(', ') : 'Not set' }}</p>
          <p v-if="user.availabilityNote" class="px-4 py-3 text-muted">{{ user.availabilityNote }}</p>
          <NuxtLink to="/availability" class="flex items-center px-4 py-3 text-accent">Edit availability<ChevronRight class="ml-auto size-5 text-faint" /></NuxtLink>
        </div>
      </section>

      <section v-if="store.coordinator" class="flex flex-col gap-1.5">
        <h2 class="caption-title px-1">Your coordinator</h2>
        <AppCard>
          <div class="flex items-center gap-3">
            <Avatar :initials="initials(store.coordinator.name)" tone="attention" />
            <div class="flex-1"><p class="font-semibold">{{ store.coordinator.name }}</p><p class="text-muted">{{ store.coordinator.phone }}</p></div>
            <IconButton :icon="Phone" :label="`Call ${store.coordinator.name}`" :href="phoneLink(store.coordinator.phone)" />
          </div>
        </AppCard>
      </section>
    </template>

    <section class="flex flex-col gap-1.5">
      <h2 class="caption-title px-1">Program guidelines</h2>
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <p v-for="g in guidelines" :key="g.text" class="flex items-start gap-3 px-4 py-3 text-[15px]">
          <component :is="g.icon" class="mt-0.5 size-5 shrink-0 text-accent" />{{ g.text }}
        </p>
      </div>
    </section>

    <section class="flex flex-col gap-1.5">
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <button v-if="user.role === 'coordinator'" type="button" :disabled="store.isWorking" class="flex w-full items-center gap-3 px-4 py-3 text-left text-accent disabled:opacity-50" @click="confirmReset = true">
          <RotateCcw class="size-5" />{{ store.isWorking ? 'Resetting…' : 'Reset demo data' }}
        </button>
        <button type="button" class="flex w-full items-center gap-3 px-4 py-3 text-left text-danger" @click="store.signOut()">
          <LogOut class="size-5" />Sign out
        </button>
      </div>
      <p class="px-1 text-[13px] text-muted">{{ Program.name }} · Synced with Supabase. Demo recipients and contact details are fictional.</p>
    </section>

    <ConfirmSheet v-if="confirmReset" title="Reset all demo data?" confirm-label="Reset for everyone" destructive
      message="Replaces every route, recipient, shift and delivery report in the database with the sample set, dated from today. Everyone signed in will see the change."
      @close="confirmReset = false" @confirm="reset" />
  </div>
</template>
