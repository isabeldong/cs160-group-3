<template>
  <!-- safeAreaInset(edge: .bottom): pinned above the tab bar on phones. -->
  <div class="sticky bottom-[var(--tabbar-h)] z-10 -mx-4 mt-4 border-t border-line bg-card/85 px-4 pb-3 pt-2.5 backdrop-blur-md md:rounded-b-card">
    <slot />
  </div>
</template>
