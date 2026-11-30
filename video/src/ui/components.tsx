import React from "react";
import { Icon, IconName } from "./Icon";
import { theme, tint, type } from "./theme";

// React versions of ios/MealsHelper/Views/Shared/Components.swift.

export const Card: React.FC<{
  children: React.ReactNode;
  padding?: number;
  style?: React.CSSProperties;
}> = ({ children, padding = 16, style }) => (
  <div
    style={{
      display: "flex",
      flexDirection: "column",
      gap: 12,
      padding,
      background: theme.card,
      borderRadius: theme.radius,
      ...style,
    }}
  >
    {children}
  </div>
);

export const Pill: React.FC<{ text: string; icon?: IconName; color?: string }> = ({
  text,
  icon,
  color = theme.secondary,
}) => (
  <div
    style={{
      display: "inline-flex",
      alignItems: "center",
      gap: 4,
      padding: "5px 10px",
      borderRadius: 999,
      background: tint(color, 0.14),
      color,
      ...type.caption,
      fontWeight: 600,
      whiteSpace: "nowrap",
    }}
  >
    {icon ? <Icon name={icon} size={12} strokeWidth={2.4} /> : null}
    {text}
  </div>
);

export const IconBadge: React.FC<{ icon: IconName; color?: string; size?: number }> = ({
  icon,
  color = theme.accent,
  size = 36,
}) => (
  <div
    style={{
      width: size,
      height: size,
      borderRadius: size * 0.3,
      background: tint(color, 0.14),
      color,
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      flexShrink: 0,
    }}
  >
    <Icon name={icon} size={size * 0.5} strokeWidth={2.3} />
  </div>
);

export const Avatar: React.FC<{ initials: string; size?: number; color?: string }> = ({
  initials,
  size = 40,
  color = theme.accent,
}) => (
  <div
    style={{
      width: size,
      height: size,
      borderRadius: "50%",
      background: `linear-gradient(${tint(color, 0.8)}, ${color})`,
      color: "white",
      fontSize: size * 0.38,
      fontWeight: 600,
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      flexShrink: 0,
    }}
  >
    {initials}
  </div>
);

export const StopNumber: React.FC<{
  number: number;
  status?: "delivered" | "revisit";
  size?: number;
}> = ({ number, status, size = 36 }) => (
  <div
    style={{
      width: size,
      height: size,
      borderRadius: "50%",
      flexShrink: 0,
      background:
        status === "delivered" ? theme.confirmed : status === "revisit" ? theme.attention : theme.accent,
      color: "white",
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      fontSize: size * 0.45,
      fontWeight: 700,
    }}
  >
    {status === "delivered" ? (
      <Icon name="check" size={size * 0.5} strokeWidth={3} />
    ) : status === "revisit" ? (
      <Icon name="uturn" size={size * 0.5} strokeWidth={3} />
    ) : (
      number
    )}
  </div>
);

export const BigButton: React.FC<{
  children: React.ReactNode;
  kind?: "primary" | "secondary" | "danger";
  icon?: IconName;
  style?: React.CSSProperties;
}> = ({ children, kind = "primary", icon, style }) => {
  const fg = kind === "primary" ? "white" : kind === "danger" ? theme.danger : theme.accent;
  const bg =
    kind === "primary"
      ? theme.accent
      : kind === "danger"
        ? tint(theme.danger, 0.12)
        : tint(theme.accent, 0.12);
  return (
    <div
      style={{
        minHeight: 56,
        borderRadius: 16,
        background: bg,
        color: fg,
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        gap: 8,
        padding: "0 12px",
        flex: 1,
        ...type.headline,
        ...style,
      }}
    >
      {icon ? <Icon name={icon} size={18} strokeWidth={2.4} /> : null}
      {children}
    </div>
  );
};

export const QuickAction: React.FC<{ title: string; icon: IconName; color?: string }> = ({
  title,
  icon,
  color = theme.accent,
}) => (
  <div
    style={{
      flex: 1,
      minHeight: 72,
      borderRadius: 16,
      background: tint(color, 0.12),
      color,
      display: "flex",
      flexDirection: "column",
      alignItems: "center",
      justifyContent: "center",
      gap: 6,
      ...type.caption,
      fontWeight: 600,
    }}
  >
    <Icon name={icon} size={24} strokeWidth={2.2} />
    {title}
  </div>
);

export const Label: React.FC<{
  icon: IconName;
  children: React.ReactNode;
  color?: string;
  style?: React.CSSProperties;
  iconSize?: number;
}> = ({ icon, children, color, style, iconSize = 15 }) => (
  <div style={{ display: "flex", alignItems: "center", gap: 6, color, ...style }}>
    <Icon name={icon} size={iconSize} strokeWidth={2.3} />
    <span>{children}</span>
  </div>
);

export const Caps: React.FC<{ children: React.ReactNode; color?: string }> = ({
  children,
  color = theme.secondary,
}) => (
  <div style={{ ...type.caption, fontWeight: 700, color, letterSpacing: 0.3 }}>{children}</div>
);

export const Segmented: React.FC<{ items: string[]; selected: number }> = ({ items, selected }) => (
  <div style={{ display: "flex", background: "#E4E4EA", borderRadius: 9, padding: 2 }}>
    {items.map((item, i) => (
      <div
        key={item}
        style={{
          flex: 1,
          textAlign: "center",
          padding: "6px 0",
          borderRadius: 7,
          fontSize: 13,
          fontWeight: 600,
          background: i === selected ? "white" : "transparent",
          boxShadow: i === selected ? "0 2px 6px rgba(0,0,0,0.12)" : undefined,
        }}
      >
        {item}
      </div>
    ))}
  </div>
);
