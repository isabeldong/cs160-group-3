export default defineAppConfig({
  ui: {
    colors: {
      primary: 'brown',
      neutral: 'stone',
      success: 'green',
      warning: 'amber',
      error: 'red',
      info: 'sky',
    },
    button: { slots: { base: 'font-medium' } },
    modal: { slots: { content: 'rounded-lg ring-2', title: 'font-serif text-xl font-semibold' } },
  },
})
