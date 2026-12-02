<script setup lang="ts">
import type { MealType, Recipient } from '~/utils/models'
// Contact and meal details: the fields P2 kept current on the nightly route sheets.
const props = defineProps<{ recipient: Recipient }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const unit = ref(props.recipient.unit ?? '')
const phone = ref(props.recipient.phone)
const emergencyContact = ref(props.recipient.emergencyContact)
const mealType = ref<MealType>(props.recipient.mealType)
const mealCount = ref(props.recipient.mealCount)
const mealTypes: MealType[] = ['With milk', 'Without milk']
const valid = computed(() => mealCount.value >= 1 && mealCount.value <= 10)
function save() {
  if (!valid.value) return
  store.updateRecipientInfo(props.recipient.id, {
    unit: unit.value.trim() || null, phone: phone.value.trim(), emergencyContact: emergencyContact.value.trim(),
    mealType: mealType.value, mealCount: mealCount.value,
  })
  emit('close')
}
</script>
<template>
  <Sheet :title="`${displayName(recipient)}: details`" action-label="Save" :action-disabled="!valid" @close="emit('close')" @action="save">
    <div class="flex flex-col gap-4">
      <UFormField label="Street address" help="Moving to a new street address changes the map pin, so it isn't editable here yet.">
        <UInput :model-value="recipient.address" disabled class="w-full" />
      </UFormField>
      <UFormField label="Apartment / unit" hint="Optional">
        <UInput v-model="unit" placeholder="e.g. Apt 3" class="w-full" />
      </UFormField>
      <UFormField label="Phone">
        <UInput v-model="phone" type="tel" class="w-full" />
      </UFormField>
      <UFormField label="Emergency contact" help="Who to call and how they're related, e.g. Daughter · (510) 555-0100">
        <UInput v-model="emergencyContact" class="w-full" />
      </UFormField>
      <div class="grid grid-cols-[1fr_auto] gap-3">
        <UFormField label="Meal bag">
          <USelect v-model="mealType" :items="mealTypes" class="w-full" />
        </UFormField>
        <UFormField label="Meals" :error="valid ? undefined : '1–10'">
          <UInputNumber v-model="mealCount" :min="1" :max="10" class="w-28" />
        </UFormField>
      </div>
      <p class="text-xs text-muted">Volunteers on {{ store.routesContaining(recipient.id).map(routeName).join(', ') || 'this route' }} see the change the next time they open the stop.</p>
    </div>
  </Sheet>
</template>
