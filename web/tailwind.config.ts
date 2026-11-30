import type { Config } from 'tailwindcss'

// Colors mirror ios/MealsHelper/Views/Shared/Theme.swift. Each is an RGB triple in a CSS
// variable (see assets/css/main.css) so dark mode and `bg-accent/15`-style tints both work.
const token = (name: string) => `rgb(var(--${name}) / <alpha-value>)`

export default {
  darkMode: 'media',
  theme: {
    extend: {
      colors: {
        accent: token('accent'),
        attention: token('attention'),
        confirmed: token('confirmed'),
        danger: token('danger'),
        pending: token('pending'),
        surface: token('surface'),
        card: token('card'),
        ink: token('ink'),
        muted: token('muted'),
        faint: token('faint'),
        line: token('line'),
      },
      borderRadius: { card: '20px' },
      fontFamily: {
        sans: ['-apple-system', 'BlinkMacSystemFont', '"SF Pro Text"', '"Segoe UI"', 'Roboto', '"Helvetica Neue"', 'Arial', 'sans-serif'],
        rounded: ['ui-rounded', '"SF Pro Rounded"', '-apple-system', 'BlinkMacSystemFont', 'sans-serif'],
      },
      spacing: { safe: 'env(safe-area-inset-bottom)' },
    },
  },
} satisfies Partial<Config>
