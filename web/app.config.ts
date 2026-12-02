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
    // Buttons follow StyledButtonLink from the platform app: a 2px border one shade darker than
    // the fill, the same colour as a 2px ledge underneath, and a press that sinks onto the ledge.
    // Rings are inset so they don't change the button's size.
    button: {
      slots: { base: 'font-medium' },
      compoundVariants: [
        { variant: ['solid', 'outline', 'soft'], class: 'transition-[background-color,translate,box-shadow] active:translate-y-0.5 active:shadow-none disabled:translate-y-0 aria-disabled:translate-y-0' },
        // Dark brown: darker still on hover.
        // Resting fill sits between brown-700 and the brown-800 hover, so hovering is a small step.
        { color: 'primary', variant: 'solid', class: 'bg-[#5B3D2D] ring-2 ring-inset ring-brown-900 shadow-[0_2px_0_var(--color-brown-900)] hover:bg-brown-800 active:bg-brown-800 disabled:bg-brown-200 disabled:text-brown-500 disabled:ring-brown-200 disabled:shadow-none disabled:opacity-100 aria-disabled:bg-brown-200 aria-disabled:text-brown-500 aria-disabled:ring-brown-200 aria-disabled:shadow-none aria-disabled:opacity-100' },
        { color: 'success', variant: 'solid', class: 'bg-sage-600 text-white ring-2 ring-inset ring-sage-800 shadow-[0_2px_0_var(--color-sage-800)] hover:bg-sage-700 active:bg-sage-700' },
        // White.
        { variant: 'outline', class: 'bg-card ring-2 ring-inset ring-brown-200 shadow-[0_2px_0_var(--color-brown-200)] hover:bg-[var(--card-hover)] active:bg-[var(--card-hover)] disabled:bg-card disabled:shadow-none aria-disabled:bg-card aria-disabled:shadow-none' },
        // Light tints.
        { color: 'error', variant: 'soft', class: 'bg-clay-100 text-clay-700 ring-2 ring-inset ring-clay-200 shadow-[0_2px_0_var(--color-clay-200)] hover:bg-clay-50 active:bg-clay-50' },
        { color: 'primary', variant: 'soft', class: 'bg-brown-100 text-brown-800 ring-2 ring-inset ring-brown-200 shadow-[0_2px_0_var(--color-brown-200)] hover:bg-brown-50 active:bg-brown-50' },
        { color: 'neutral', variant: 'soft', class: 'bg-brown-100 text-brown-700 ring-2 ring-inset ring-brown-200 shadow-[0_2px_0_var(--color-brown-200)] hover:bg-brown-50 active:bg-brown-50' },
      ],
    },
    // Text fields and selects are white on the cream page.
    input: { variants: { variant: { outline: 'text-highlighted bg-card ring ring-inset ring-accented' } } },
    textarea: { variants: { variant: { outline: 'text-highlighted bg-card ring ring-inset ring-accented' } } },
    inputNumber: { variants: { variant: { outline: 'text-highlighted bg-card ring ring-inset ring-accented' } } },
    select: { variants: { variant: { outline: 'text-highlighted bg-card ring ring-inset ring-accented hover:bg-[var(--card-hover)] disabled:bg-card' } } },
    selectMenu: { variants: { variant: { outline: 'text-highlighted bg-card ring ring-inset ring-accented hover:bg-[var(--card-hover)] disabled:bg-card' } } },
    modal: { slots: { content: 'rounded-lg ring-2', title: 'font-serif text-xl font-semibold' } },
  },
})
