import React from "react";
import { AbsoluteFill, Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { Icon, IconName } from "../ui/Icon";
import { font } from "../ui/theme";

const Need: React.FC<{ icon: IconName; text: string; delay: number }> = ({ icon, text, delay }) => {
  const frame = useCurrentFrame();
  return (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        gap: 28,
        fontSize: 46,
        fontWeight: 600,
        opacity: interpolate(frame, [delay, delay + 12], [0, 1], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
        }),
        translate: interpolate(frame, [delay, delay + 18], ["-30px 0px", "0px 0px"], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
          easing: Easing.bezier(0.16, 1, 0.3, 1),
        }),
      }}
    >
      <div
        style={{
          width: 76,
          height: 76,
          borderRadius: 22,
          background: "rgba(255,255,255,0.14)",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Icon name={icon} size={40} color="white" strokeWidth={2} />
      </div>
      {text}
    </div>
  );
};

export const Outro: React.FC = () => (
  <AbsoluteFill
    style={{
      background: "linear-gradient(160deg, #1C7366 0%, #12524A 100%)",
      fontFamily: font,
      color: "white",
      justifyContent: "center",
      padding: "0 220px",
      gap: 34,
    }}
  >
    <Interactive.Div name="Outro title" style={{ fontSize: 88, fontWeight: 800, letterSpacing: -1.5, marginBottom: 16 }}>
      Designed around five volunteer needs
    </Interactive.Div>
    <Need icon="key" text="Entrance and drop-off before carrying the meal" delay={10} />
    <Need icon="seal" text="Instructions that stay current across shifts" delay={20} />
    <Need icon="uturn" text="A clear next step when a delivery fails" delay={30} />
    <Need icon="checkCircle" text="Large, glanceable actions with hands full" delay={40} />
    <Need icon="swap" text="Coverage when someone can't take a route" delay={50} />
  </AbsoluteFill>
);
