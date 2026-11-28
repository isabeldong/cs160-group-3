import React from "react";
import { Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { BigButton, Card, Label } from "../ui/components";
import { Icon } from "../ui/Icon";
import { InlineNav, Phone, Screen, Tap } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, tint, type } from "../ui/theme";

const TRANSCRIPT =
  "Rosa's daughter called, front door's locked now, use the side door by the mailboxes and leave it on the mat.";
const TAP_DRAFT = 118;
const TAP_PUBLISH = 228;

const Waveform: React.FC = () => {
  const frame = useCurrentFrame();
  return (
    <div style={{ display: "flex", gap: 3, alignItems: "center", height: 26 }}>
      {Array.from({ length: 22 }, (_, i) => (
        <div
          key={i}
          style={{
            width: 3,
            borderRadius: 2,
            background: theme.danger,
            height: frame < TAP_DRAFT - 14 ? 6 + Math.abs(Math.sin(frame / 3 + i * 1.7)) * 18 : 4,
          }}
        />
      ))}
    </div>
  );
};

const Draft: React.FC<{ title: string; icon: "key" | "bag"; text: string; replaces: string; delay: number }> = ({
  title,
  icon,
  text,
  replaces,
  delay,
}) => {
  const frame = useCurrentFrame();
  return (
    <div
      style={{
        padding: 14,
        borderRadius: 16,
        background: theme.card,
        display: "flex",
        flexDirection: "column",
        gap: 6,
        opacity: interpolate(frame, [delay, delay + 12], [0, 1], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
        }),
        translate: interpolate(frame, [delay, delay + 18], ["0px 18px", "0px 0px"], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
          easing: Easing.bezier(0.16, 1, 0.3, 1),
        }),
      }}
    >
      <Label icon={icon} color={theme.secondary} iconSize={13} style={{ ...type.caption, fontWeight: 700 }}>
        {title}
      </Label>
      <div style={{ ...type.body, fontWeight: 600 }}>{text}</div>
      <div style={{ ...type.caption, color: theme.secondary, textDecoration: "line-through" }}>
        Replaces: {replaces}
      </div>
    </div>
  );
};

const EditorScreen: React.FC = () => {
  const frame = useCurrentFrame();
  const typed = Math.max(0, Math.min(TRANSCRIPT.length, Math.floor((frame - 10) * 1.25)));
  const drafted = frame >= TAP_DRAFT;
  const published = frame >= TAP_PUBLISH;
  return (
    <>
      <Screen
        scrollY={interpolate(frame, [TAP_DRAFT + 10, TAP_DRAFT + 40], [0, 150], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
          easing: Easing.bezier(0.45, 0, 0.2, 1),
        })}
      >
        <InlineNav title="Update Rosa M." leading="Cancel" />
        <div style={{ padding: "8px 16px 160px", display: "flex", flexDirection: "column", gap: 16 }}>
          <Card>
            <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
              <div
                style={{
                  width: 44,
                  height: 44,
                  borderRadius: "50%",
                  background: drafted ? tint(theme.accent, 0.14) : theme.danger,
                  color: drafted ? theme.accent : "white",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                }}
              >
                <Icon name="mic" size={22} strokeWidth={2.3} />
              </div>
              <div style={{ flex: 1, ...type.headline }}>{drafted ? "Recording finished" : "Listening…"}</div>
              <Waveform />
            </div>
            <div style={{ ...type.body, lineHeight: 1.4, minHeight: 96 }}>{TRANSCRIPT.slice(0, typed)}</div>
            <div style={{ ...type.caption, color: theme.secondary }}>Transcribed on your device</div>
          </Card>

          <BigButton kind={drafted ? "secondary" : "primary"} icon="sparkles">
            Draft instructions
          </BigButton>

          {drafted ? (
            <>
              <div style={{ ...type.title3, fontWeight: 700, padding: "6px 4px 0" }}>Review before publishing</div>
              <Label icon="sparkles" color={theme.pending} iconSize={13} style={{ ...type.footnote, marginTop: -8, padding: "0 4px" }}>
                Drafted from voice note · not published yet
              </Label>
              <Draft
                title="HOW TO GET IN"
                icon="key"
                text="Use the side door by the mailboxes. The front door is locked now."
                replaces="Use the front entrance."
                delay={TAP_DRAFT + 14}
              />
              <Draft
                title="DROP-OFF"
                icon="bag"
                text="Leave the meal on the mat."
                replaces="Leave at apartment door."
                delay={TAP_DRAFT + 26}
              />
            </>
          ) : null}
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
          flexDirection: "column",
          gap: 8,
          zIndex: 4,
          opacity: interpolate(frame, [TAP_DRAFT + 30, TAP_DRAFT + 44], [0, 1], {
            extrapolateLeft: "clamp",
            extrapolateRight: "clamp",
          }),
        }}
      >
        <BigButton icon="seal" style={published ? { background: theme.confirmed } : undefined}>
          {published ? "Published" : "Confirm & publish"}
        </BigButton>
        <div style={{ ...type.caption, color: theme.secondary, textAlign: "center" }}>
          Volunteers on Route 4 see this the next time they open the stop.
        </div>
      </div>
    </>
  );
};

export const AiUpdate: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          COORDINATOR · ON-DEVICE AI
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Speak an update, review the draft
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          A phone call becomes clear instructions, drafted with Apple's on-device models. Nothing reaches
          volunteers until the coordinator taps Confirm & publish.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <EditorScreen />
        <Tap x={195} y={428} at={TAP_DRAFT} />
        <Tap x={195} y={770} at={TAP_PUBLISH} />
      </Phone>
    }
  />
);
