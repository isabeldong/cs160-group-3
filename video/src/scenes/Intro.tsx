import React from "react";
import { AbsoluteFill, Easing, Interactive, interpolate, useCurrentFrame, useVideoConfig } from "remotion";
import { Icon } from "../ui/Icon";
import { font } from "../ui/theme";

export const Intro: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  return (
    <AbsoluteFill
      style={{
        background: "linear-gradient(160deg, #1C7366 0%, #12524A 100%)",
        fontFamily: font,
        alignItems: "center",
        justifyContent: "center",
        gap: 44,
        color: "white",
      }}
    >
      <div
        style={{
          width: 220,
          height: 220,
          borderRadius: 62,
          background: "linear-gradient(#2A8F80, #1C7366)",
          boxShadow: "0 30px 70px rgba(0,0,0,0.3), inset 0 0 0 2px rgba(255,255,255,0.15)",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          scale: interpolate(frame, [0, 0.8 * fps], [0.4, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.spring({ damping: 12 }),
            output: "perceptual-scale",
          }),
          opacity: interpolate(frame, [0, 8], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
          }),
        }}
      >
        <Icon name="takeout" size={120} color="white" strokeWidth={1.8} />
      </div>
      <Interactive.Div
        name="App name"
        style={{
          fontSize: 120,
          fontWeight: 800,
          letterSpacing: -2,
          opacity: interpolate(frame, [12, 30], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
          }),
          translate: interpolate(frame, [12, 36], ["0px 40px", "0px 0px"], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
        }}
      >
        Meals on Wheels Helper
      </Interactive.Div>
      <Interactive.Div
        name="Tagline"
        style={{
          fontSize: 48,
          fontWeight: 500,
          color: "rgba(255,255,255,0.82)",
          textAlign: "center",
          lineHeight: 1.35,
          opacity: interpolate(frame, [26, 44], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
          }),
        }}
      >
        Current instructions for every stop. Covered routes for every day.
      </Interactive.Div>
      <Interactive.Div
        name="Team"
        style={{
          fontSize: 34,
          fontWeight: 600,
          letterSpacing: 3,
          color: "rgba(255,255,255,0.6)",
          marginTop: 20,
          opacity: interpolate(frame, [40, 58], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
          }),
        }}
      >
        EAST BAY MEALS ON WHEELS · GROUP 3 · GO BEARS
      </Interactive.Div>
    </AbsoluteFill>
  );
};
