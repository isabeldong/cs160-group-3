import React from "react";
import { interpolate, useCurrentFrame } from "remotion";
import { Icon, IconName } from "./Icon";
import { font, theme, tint, type } from "./theme";

export const SCREEN_W = 390;
export const SCREEN_H = 844;

/** An iPhone frame rendering its children at iOS point size, scaled up for 1080p. */
export const Phone: React.FC<{ children: React.ReactNode; scale?: number }> = ({
  children,
  scale = 1.08,
}) => (
  <div
    style={{
      width: SCREEN_W + 28,
      height: SCREEN_H + 28,
      padding: 14,
      borderRadius: 66,
      background: "#111214",
      boxShadow: "0 40px 90px rgba(18, 52, 47, 0.35), inset 0 0 0 2px #3a3b3f",
      scale: String(scale),
      flexShrink: 0,
    }}
  >
    <div
      style={{
        position: "relative",
        width: SCREEN_W,
        height: SCREEN_H,
        borderRadius: 52,
        overflow: "hidden",
        background: theme.background,
        fontFamily: font,
        color: theme.label,
        ...type.body,
      }}
    >
      {children}
      <StatusBar />
    </div>
  </div>
);

const StatusBar: React.FC = () => (
  <div
    style={{
      position: "absolute",
      top: 0,
      left: 0,
      right: 0,
      height: 54,
      display: "flex",
      alignItems: "center",
      justifyContent: "space-between",
      padding: "6px 34px 0 44px",
      fontSize: 16,
      fontWeight: 600,
      zIndex: 10,
    }}
  >
    <span>9:41</span>
    <div
      style={{
        position: "absolute",
        left: "50%",
        top: 11,
        translate: "-50% 0",
        width: 122,
        height: 36,
        borderRadius: 20,
        background: "black",
      }}
    />
    <div style={{ display: "flex", gap: 5, alignItems: "center" }}>
      <div style={{ display: "flex", gap: 2, alignItems: "flex-end" }}>
        {[5, 7, 9, 11].map((h) => (
          <div key={h} style={{ width: 3, height: h, borderRadius: 1, background: "black" }} />
        ))}
      </div>
      <div
        style={{
          width: 25,
          height: 12,
          borderRadius: 4,
          border: "1.5px solid rgba(0,0,0,0.4)",
          padding: 1.5,
        }}
      >
        <div style={{ width: "80%", height: "100%", borderRadius: 2, background: "black" }} />
      </div>
    </div>
  </div>
);

/** Screen content below the status bar, with an optional scroll offset. */
export const Screen: React.FC<{
  children: React.ReactNode;
  scrollY?: number;
  background?: string;
}> = ({ children, scrollY = 0, background = theme.background }) => (
  <div style={{ position: "absolute", inset: 0, background, overflow: "hidden" }}>
    <div
      style={{
        paddingTop: 54,
        translate: `0px ${-scrollY}px`,
      }}
    >
      {children}
    </div>
  </div>
);

export const LargeTitle: React.FC<{ title: string; trailing?: IconName }> = ({ title, trailing }) => (
  <div style={{ padding: "6px 16px 8px" }}>
    <div style={{ height: 40, display: "flex", justifyContent: "flex-end", alignItems: "center" }}>
      {trailing ? (
        <div
          style={{
            width: 38,
            height: 38,
            borderRadius: "50%",
            background: "white",
            color: theme.accent,
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            boxShadow: "0 1px 4px rgba(0,0,0,0.08)",
          }}
        >
          <Icon name={trailing} size={18} strokeWidth={2.4} />
        </div>
      ) : null}
    </div>
    <div style={{ ...type.largeTitle }}>{title}</div>
  </div>
);

export const InlineNav: React.FC<{ title: string; leading?: string; trailing?: string }> = ({
  title,
  leading = "‹",
  trailing,
}) => (
  <div
    style={{
      height: 50,
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      position: "relative",
      ...type.headline,
    }}
  >
    <div
      style={{
        position: "absolute",
        left: 16,
        color: theme.accent,
        fontSize: leading === "‹" ? 32 : 17,
        fontWeight: 400,
      }}
    >
      {leading}
    </div>
    {title}
    {trailing ? (
      <div style={{ position: "absolute", right: 16, color: theme.accent, fontWeight: 600 }}>
        {trailing}
      </div>
    ) : null}
  </div>
);

export const TabBar: React.FC<{
  tabs: { title: string; icon: IconName }[];
  selected: number;
}> = ({ tabs, selected }) => (
  <div
    style={{
      position: "absolute",
      left: 20,
      right: 20,
      bottom: 26,
      height: 62,
      borderRadius: 31,
      background: "rgba(255,255,255,0.86)",
      boxShadow: "0 6px 24px rgba(0,0,0,0.12)",
      display: "flex",
      alignItems: "center",
      justifyContent: "space-around",
      padding: "0 8px",
      zIndex: 5,
    }}
  >
    {tabs.map((tab, i) => (
      <div
        key={tab.title}
        style={{
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          gap: 3,
          fontSize: 10,
          fontWeight: 600,
          color: i === selected ? theme.accent : "#3c3c43",
          padding: "6px 14px",
          borderRadius: 24,
          background: i === selected ? tint(theme.accent, 0.1) : "transparent",
        }}
      >
        <Icon name={tab.icon} size={22} strokeWidth={2.1} />
        {tab.title}
      </div>
    ))}
  </div>
);

export const volunteerTabs: { title: string; icon: IconName }[] = [
  { title: "Today", icon: "sun" },
  { title: "Shifts", icon: "calendar" },
  { title: "Profile", icon: "person" },
];

export const coordinatorTabs: { title: string; icon: IconName }[] = [
  { title: "Overview", icon: "grid" },
  { title: "Coverage", icon: "calendar" },
  { title: "Recipients", icon: "people" },
  { title: "Follow-ups", icon: "bubble" },
];

/** Bottom sheet that slides up over the screen. */
export const Sheet: React.FC<{ children: React.ReactNode; progress: number }> = ({
  children,
  progress,
}) => (
  <>
    <div
      style={{
        position: "absolute",
        inset: 0,
        background: "black",
        opacity: progress * 0.25,
        zIndex: 6,
      }}
    />
    <div
      style={{
        position: "absolute",
        left: 0,
        right: 0,
        top: 62,
        bottom: 0,
        borderRadius: "26px 26px 0 0",
        background: theme.background,
        translate: `0px ${(1 - progress) * SCREEN_H}px`,
        overflow: "hidden",
        zIndex: 7,
      }}
    >
      {children}
    </div>
  </>
);

/** A finger-tap indicator at (x, y) in screen points, appearing at frame `at`. */
export const Tap: React.FC<{ x: number; y: number; at: number }> = ({ x, y, at }) => {
  const frame = useCurrentFrame();
  return (
    <div
      style={{
        position: "absolute",
        left: x - 28,
        top: y - 28,
        width: 56,
        height: 56,
        borderRadius: "50%",
        background: "rgba(255,255,255,0.45)",
        border: "3px solid rgba(28,115,102,0.75)",
        zIndex: 20,
        opacity: interpolate(frame, [at - 8, at, at + 6, at + 16], [0, 1, 1, 0], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
        }),
        scale: interpolate(frame, [at - 8, at, at + 16], [1.3, 0.85, 1.25], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
        }),
      }}
    />
  );
};
