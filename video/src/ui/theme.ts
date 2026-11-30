// Colors mirror ios/MealsHelper/Views/Shared/Theme.swift and the app's AccentColor asset.
export const theme = {
  accent: "#1C7366",
  attention: "#E87829",
  confirmed: "#299A5C",
  danger: "#D63B38",
  pending: "#5C6BD9",
  card: "#FFFFFF",
  background: "#F2F2F7",
  label: "#000000",
  secondary: "#8A8A8E",
  tertiary: "#C4C4C7",
  separator: "#E3E3E8",
  radius: 20,
};

export const font =
  '-apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", Arial, sans-serif';

/** Color at a given opacity, e.g. tint(theme.accent, 0.14) like SwiftUI's `.opacity(0.14)`. */
export const tint = (hex: string, alpha: number) => {
  const n = parseInt(hex.slice(1), 16);
  return `rgba(${(n >> 16) & 255}, ${(n >> 8) & 255}, ${n & 255}, ${alpha})`;
};

// iOS text styles (points).
export const type = {
  largeTitle: { fontSize: 34, fontWeight: 700 },
  title2: { fontSize: 22, fontWeight: 700 },
  title3: { fontSize: 20, fontWeight: 400 },
  headline: { fontSize: 17, fontWeight: 600 },
  body: { fontSize: 17, fontWeight: 400 },
  subheadline: { fontSize: 15, fontWeight: 400 },
  footnote: { fontSize: 13, fontWeight: 400 },
  caption: { fontSize: 12, fontWeight: 400 },
} as const;
