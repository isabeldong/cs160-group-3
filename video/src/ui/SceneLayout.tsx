import React from "react";
import { AbsoluteFill, Easing, interpolate, useCurrentFrame } from "remotion";
import { font, theme } from "./theme";

/** Caption on the left, phone on the right. Both ease in when the scene starts. */
export const SceneLayout: React.FC<{
  caption: React.ReactNode;
  phone: React.ReactNode;
}> = ({ caption, phone }) => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill
      style={{
        background: `linear-gradient(135deg, #E9F3F1 0%, ${theme.background} 55%, #FFFFFF 100%)`,
        fontFamily: font,
        flexDirection: "row",
        alignItems: "center",
        padding: "0 140px",
        gap: 120,
      }}
    >
      <div
        style={{
          flex: 1,
          display: "flex",
          flexDirection: "column",
          gap: 28,
          opacity: interpolate(frame, [6, 24], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
          }),
          translate: interpolate(frame, [6, 30], ["0px 40px", "0px 0px"], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
        }}
      >
        {caption}
      </div>
      <div
        style={{
          width: 470,
          display: "flex",
          justifyContent: "center",
          translate: interpolate(frame, [0, 26], ["0px 60px", "0px 0px"], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
            easing: Easing.bezier(0.16, 1, 0.3, 1),
          }),
        }}
      >
        {phone}
      </div>
    </AbsoluteFill>
  );
};
