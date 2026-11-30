import React from "react";
import { Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { Caps, Label, Pill } from "../ui/components";
import { Icon } from "../ui/Icon";
import { InlineNav, Phone, Screen } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, tint, type } from "../ui/theme";

const Note: React.FC<{ text: string; meta: string; delay: number }> = ({ text, meta, delay }) => {
  const frame = useCurrentFrame();
  return (
    <div
      style={{
        padding: 12,
        borderRadius: 12,
        background: tint(theme.attention, 0.08),
        boxShadow: `inset 0 0 0 1px ${tint(theme.attention, 0.25)}`,
        display: "flex",
        flexDirection: "column",
        gap: 4,
        opacity: interpolate(frame, [delay, delay + 12], [0, 1], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
        }),
        translate: interpolate(frame, [delay, delay + 18], ["24px 0px", "0px 0px"], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
          easing: Easing.bezier(0.16, 1, 0.3, 1),
        }),
      }}
    >
      <div style={type.headline}>{text}</div>
      <Label icon="clock" color={theme.secondary} iconSize={12} style={type.caption}>
        {meta}
      </Label>
    </div>
  );
};

export const Conflict: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          ONE SHARED RECORD
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Conflicting notes are never hidden
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          An old route sheet says one thing and a handwritten note says another. Volunteers see both side by
          side until the coordinator keeps one.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <Screen>
          <InlineNav title="Stop 3 of 5" />
          <div style={{ padding: "8px 16px", display: "flex", flexDirection: "column", gap: 16 }}>
            <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
              <div style={type.largeTitle}>Rosa M.</div>
              <div style={{ ...type.title3, color: theme.secondary }}>1600 Shattuck Ave, Apt 3</div>
              <div style={{ display: "flex", gap: 8 }}>
                <Pill text="With milk × 1" icon="bag" color={theme.accent} />
              </div>
            </div>
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                gap: 14,
                padding: 18,
                background: theme.card,
                borderRadius: theme.radius,
                boxShadow: `inset 0 0 0 1.5px ${tint(theme.accent, 0.35)}`,
              }}
            >
              <Caps color={theme.accent}>BEFORE YOU GET OUT</Caps>
              <Label icon="key" color={theme.secondary} iconSize={13} style={{ ...type.caption, fontWeight: 700 }}>
                HOW TO GET IN
              </Label>
              <div style={{ display: "flex", gap: 8, alignItems: "flex-start", color: theme.attention }}>
                <Icon name="warning" size={18} strokeWidth={2.4} />
                <div style={{ ...type.subheadline, fontWeight: 600 }}>
                  These notes disagree — check with the coordinator
                </div>
              </div>
              <Note text="Use the front entrance." meta="Printed route sheet · undated" delay={30} />
              <Note text="Side door — front is locked now." meta="Not confirmed · Handwritten note · undated" delay={50} />
              <div style={{ height: 1, background: theme.separator }} />
              <Label icon="bag" color={theme.secondary} iconSize={13} style={{ ...type.caption, fontWeight: 700 }}>
                DROP-OFF
              </Label>
              <div style={{ ...type.title3, fontWeight: 600 }}>Leave at apartment door.</div>
              <Label icon="clipboard" color={theme.secondary} iconSize={13} style={type.caption}>
                Printed route sheet · undated
              </Label>
            </div>
          </div>
        </Screen>
      </Phone>
    }
  />
);
