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
    button: { slots: { base: 'font-medium rounded-full' } },
    badge: { slots: { base: 'rounded-full' } },
    card: { slots: { root: 'rounded-2xl', body: 'p-4 sm:p-4', header: 'p-4 sm:px-4', footer: 'p-4 sm:px-4' } },
    modal: { slots: { content: 'rounded-2xl', title: 'font-serif text-lg' } },
  },
})
