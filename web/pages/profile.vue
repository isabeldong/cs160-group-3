<script setup lang="ts">
const store = useStore()
const user = computed(() => store.currentUser!)
const confirmReset = ref(false)
const available = computed(() =>
  user.value.availability.filter((d) => d.isAvailable).sort((a, b) => displayOrder(a.weekday) - displayOrder(b.weekday)).map((d) => weekdayShort(d.weekday)))
function reset() {
  confirmReset.value = false
  void store.loadDemoData()
}
useHead({ title: 'Profile' })
</script>

<template>
  <div class="flex flex-col gap-6">
    <PageHeader title="Profile" />

    <AppCard>
      <div class="flex items-center gap-4 py-1">
        <Avatar :initials="initials(user.name)" :size="60" />
        <div class="flex flex-col items-start gap-1">
          <p class="font-serif text-xl font-bold">{{ user.name }}</p>
          <p class="text-muted">{{ user.email }}</p>
          <Pill :text="roleInfo[user.role].title" :icon="roleInfo[user.role].icon" tone="accent" />
        </div>
      </div>
    </AppCard>

    <template v-if="user.role === 'volunteer'">
      <section class="flex flex-col gap-1.5">
        <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-calendar-clock" class="size-3.5" />Your availability</h2>
        <div class="divide-y divide-default overflow-hidden panel">
          <p class="px-4 py-3">{{ available.length ? available.join(', ') : 'Not set' }}</p>
          <p v-if="user.availabilityNote" class="px-4 py-3 text-muted">{{ user.availabilityNote }}</p>
          <NuxtLink to="/availability" class="tappable flex items-center px-4 py-3 text-primary">Edit availability<UIcon name="i-lucide-chevron-right" class="ml-auto size-5 text-dimmed" /></NuxtLink>
        </div>
      </section>

      <section v-if="store.coordinator" class="flex flex-col gap-1.5">
        <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-user-round" class="size-3.5" />Your coordinator</h2>
        <AppCard>
          <div class="flex items-center gap-3">
            <Avatar :initials="initials(store.coordinator.name)" tone="attention" />
            <div class="flex-1"><p class="font-semibold">{{ store.coordinator.name }}</p><p class="text-muted">{{ store.coordinator.phone }}</p></div>
            <IconButton icon="i-lucide-phone" :label="`Call ${store.coordinator.name}`" :href="phoneLink(store.coordinator.phone)" />
          </div>
        </AppCard>
      </section>
    </template>

    <section class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-book-open" class="size-3.5" />Program guidelines</h2>
      <div class="divide-y divide-default overflow-hidden panel">
        <p v-for="g in guidelines" :key="g.text" class="flex items-start gap-3 px-4 py-3 text-sm">
          <UIcon :name="g.icon" class="mt-0.5 size-5 shrink-0 text-primary" />{{ g.text }}
        </p>
      </div>
    </section>

    <section class="flex flex-col gap-1.5">
      <div class="divide-y divide-default overflow-hidden panel">
        <button v-if="user.role === 'coordinator'" type="button" :disabled="store.isWorking" class="tappable flex w-full items-center gap-3 px-4 py-3 text-left text-primary disabled:opacity-50" @click="confirmReset = true">
          <UIcon name="i-lucide-rotate-ccw" class="size-5" />{{ store.isWorking ? 'Resetting…' : 'Reset demo data' }}
        </button>
        <button type="button" class="tappable flex w-full items-center gap-3 px-4 py-3 text-left text-error" @click="store.signOut()">
          <UIcon name="i-lucide-log-out" class="size-5" />Sign out
        </button>
      </div>
    </section>

    <ConfirmSheet v-if="confirmReset" title="Reset all demo data?" confirm-label="Reset for everyone" destructive
      message="Replaces every route, recipient, shift and delivery report in the database with the sample set, dated from today. Everyone signed in will see the change."
      @close="confirmReset = false" @confirm="reset" />
  </div>
</template>
