export default defineAppConfig({
  ui: {
    colors: {
      primary: 'brown',
      neutral: 'stone',
      success: 'sage',
      warning: 'ochre',
      error: 'clay',
      info: 'dusk',
    },
    button: {
      slots: { base: 'font-medium' },
      // Solid primary darkens on hover and press instead of fading to 75%.
      compoundVariants: [{ color: 'primary', variant: 'solid', class: 'hover:bg-brown-800 active:bg-brown-900' }],
    },
    modal: { slots: { content: 'rounded-lg ring-2', title: 'font-serif text-xl font-semibold' } },
  },
})
