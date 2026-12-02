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
    button: { slots: { base: 'font-medium' } },
    modal: { slots: { content: 'rounded-lg ring-2', title: 'font-serif text-xl font-semibold' } },
  },
})
