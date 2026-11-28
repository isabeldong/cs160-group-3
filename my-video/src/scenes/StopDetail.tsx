import React from "react";
import { Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { BigButton, Card, Caps, Label, Pill, QuickAction } from "../ui/components";
import { InlineNav, Phone, Screen, Tap } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, tint, type } from "../ui/theme";

const TAP_PROBLEM = 222;

const Instruction: React.FC<{ title: string; icon: "key" | "bag"; text: string; stamp: string }> = ({
  title,
  icon,
  text,
  stamp,
}) => (
  <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
    <Label icon={icon} color={theme.secondary} iconSize={13} style={{ ...type.caption, fontWeight: 700 }}>
      {title}
    </Label>
    <div style={{ ...type.title3, fontWeight: 600, lineHeight: 1.3 }}>{text}</div>
    <Label icon="seal" color={theme.confirmed} iconSize={13} style={type.caption}>
      {stamp}
    </Label>
  </div>
);

const StopScreen: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <>
      <Screen
        scrollY={interpolate(frame, [110, 150], [0, 300], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
          easing: Easing.bezier(0.45, 0, 0.2, 1),
        })}
      >
        <InlineNav title="Stop 2 of 5" />
        <div style={{ padding: "8px 16px 140px", display: "flex", flexDirection: "column", gap: 16 }}>
          <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
            <div style={type.largeTitle}>Harold K.</div>
            <div style={{ ...type.title3, color: theme.secondary }}>2025 Vine St, Apt 2B</div>
            <div style={{ display: "flex", gap: 8 }}>
              <Pill text="Without milk × 1" icon="bag" color={theme.accent} />
              <Pill text="Low sodium" icon="fork" color={theme.pending} />
            </div>
          </div>

          <div
            style={{
              display: "flex",
              flexDirection: "column",
              gap: 16,
              padding: 18,
              background: theme.card,
              borderRadius: theme.radius,
              boxShadow: `inset 0 0 0 1.5px ${tint(theme.accent, 0.35)}`,
            }}
          >
            <Caps color={theme.accent}>BEFORE YOU GET OUT</Caps>
            <Instruction
              title="HOW TO GET IN"
              icon="key"
              text="Lobby door is locked. Press buzzer 2B; if he doesn't answer, call Harold and he'll buzz you in."
              stamp="Confirmed by Dana R. · Nov 21"
            />
            <div style={{ height: 1, background: theme.separator }} />
            <Instruction
              title="DROP-OFF"
              icon="bag"
              text="Second floor, left of the stairs. Place the meal on the small table just inside his door."
              stamp="Confirmed by Dana R. · Nov 21"
            />
          </div>

          <div style={{ display: "flex", gap: 10 }}>
            <QuickAction title="Directions" icon="directions" />
            <QuickAction title="Call Harold" icon="phone" />
            <QuickAction title="Coordinator" icon="shield" color={theme.attention} />
          </div>

          <Card>
            <Label icon="info" style={type.headline} iconSize={18}>
              If no one answers
            </Label>
            {[
              "Knock, then call the recipient once.",
              "Still no answer? Call the coordinator.",
              "Keep the meal with you and continue your route. The office will follow up.",
            ].map((step, i) => (
              <div key={step} style={{ display: "flex", gap: 10, alignItems: "flex-start" }}>
                <div
                  style={{
                    width: 22,
                    height: 22,
                    borderRadius: "50%",
                    background: tint(theme.accent, 0.14),
                    color: theme.accent,
                    ...type.caption,
                    fontWeight: 700,
                    display: "flex",
                    alignItems: "center",
                    justifyContent: "center",
                    flexShrink: 0,
                  }}
                >
                  {i + 1}
                </div>
                <div>{step}</div>
              </div>
            ))}
            <div style={{ ...type.caption, color: theme.secondary }}>Program guidance</div>
          </Card>

          <Card>
            <Label icon="info" style={type.headline} iconSize={18}>
              Good to know
            </Label>
            <div>
              <Pill text="Limited mobility — may take a few minutes" icon="roll" color={theme.pending} />
            </div>
          </Card>
        </div>
      </Screen>

      <div
        style={{
          position: "absolute",
          left: 0,
          right: 0,
          bottom: 0,
          padding: "10px 16px 34px",
          background: "rgba(249,249,251,0.94)",
          borderTop: `0.5px solid ${theme.separator}`,
          display: "flex",
          gap: 12,
          zIndex: 4,
        }}
      >
        <BigButton kind="danger" icon="warning" style={{ flex: "0 0 150px" }}>
          Problem
        </BigButton>
        <BigButton icon="checkCircle">Delivered</BigButton>
      </div>
    </>
  );
};

export const StopDetail: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          VOLUNTEER · STOP SCREEN
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Know how to get in before you get out
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          Entrance and drop-off come first, in large type, with who confirmed them and when. Big buttons
          work even with your hands full.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <StopScreen />
        <Tap x={91} y={790} at={TAP_PROBLEM} />
      </Phone>
    }
  />
);

