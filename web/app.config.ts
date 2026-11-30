export default defineAppConfig({
  ui: {
    colors: {
      primary: 'teal',
      neutral: 'stone',
      success: 'green',
      warning: 'amber',
      error: 'red',
      info: 'indigo',
    },
    button: { slots: { base: 'font-medium' } },
    card: { slots: { root: 'rounded-lg', body: 'p-4 sm:p-4', header: 'p-4 sm:px-4', footer: 'p-4 sm:px-4' } },
  },
})
