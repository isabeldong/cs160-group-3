import React from "react";
import { Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { BigButton, Card, Label } from "../ui/components";
import { Icon, IconName } from "../ui/Icon";
import { InlineNav, Phone, Sheet, Tap } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, type } from "../ui/theme";

const TAP_NO_ANSWER = 48;
const NOTE_START = 110;
const NOTE = "Knocked twice and called — no answer.";

const Tile: React.FC<{ title: string; icon: IconName; color: string; selected: boolean }> = ({
  title,
  icon,
  color,
  selected,
}) => (
  <div
    style={{
      minHeight: 92,
      padding: 14,
      borderRadius: 16,
      display: "flex",
      flexDirection: "column",
      gap: 10,
      color: selected ? "white" : color,
      background: selected ? color : theme.card,
      boxShadow: selected ? undefined : `inset 0 0 0 1px ${color}4D`,
      ...type.subheadline,
      fontWeight: 600,
    }}
  >
    <Icon name={icon} size={24} strokeWidth={2.2} />
    {title}
  </div>
);

const ProblemSheet: React.FC = () => {
  const frame = useCurrentFrame();
  const selected = frame >= TAP_NO_ANSWER;
  const typed = Math.max(0, Math.min(NOTE.length, Math.floor((frame - NOTE_START) * 1.1)));
  return (
    <Sheet
      progress={interpolate(frame, [0, 18], [0, 1], {
        extrapolateLeft: "clamp",
        extrapolateRight: "clamp",
        easing: Easing.bezier(0.16, 1, 0.3, 1),
      })}
    >
      <InlineNav title="Report a problem" leading="Cancel" />
      <div style={{ padding: 16, display: "flex", flexDirection: "column", gap: 20 }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 10 }}>
          <Tile title="No one answered" icon="bubble" color={theme.attention} selected={selected} />
          <Tile title="Couldn't get in" icon="key" color={theme.attention} selected={false} />
          <Tile title="Concern about recipient" icon="heart" color={theme.danger} selected={false} />
          <Tile title="Something else" icon="info" color={theme.secondary} selected={false} />
        </div>

        <div
          style={{
            opacity: interpolate(frame, [TAP_NO_ANSWER, TAP_NO_ANSWER + 12], [0, 1], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
            }),
            translate: interpolate(frame, [TAP_NO_ANSWER, TAP_NO_ANSWER + 16], ["0px -14px", "0px 0px"], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
              easing: Easing.bezier(0.16, 1, 0.3, 1),
            }),
          }}
        >
          <Card>
            <Label icon="uturn" color={theme.attention} style={type.headline} iconSize={18}>
              What to do next
            </Label>
            <div style={{ lineHeight: 1.35 }}>
              Keep the meal with you and continue your route. The coordinator will follow up, and this stop
              will stay on your list to come back to.
            </div>
            <BigButton kind="secondary" icon="phone">
              Call Dana
            </BigButton>
          </Card>
        </div>

        <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
          <div style={type.headline}>Add a note</div>
          <div
            style={{
              minHeight: 74,
              padding: 14,
              borderRadius: 14,
              background: theme.card,
              color: typed > 0 ? theme.label : theme.secondary,
            }}
          >
            {typed > 0 ? NOTE.slice(0, typed) : "e.g. Knocked twice and called — no answer."}
          </div>
          <Label icon="mic" color={theme.secondary} iconSize={12} style={type.caption}>
            Tip: tap the mic on your keyboard to dictate.
          </Label>
        </div>
      </div>
    </Sheet>
  );
};

export const ReportProblem: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          VOLUNTEER · WHEN THINGS GO WRONG
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          No one answers? The next step is right there
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          One tap records the problem and the time, tells the volunteer what to do, and puts the stop on a
          "Come back to" list.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <div style={{ position: "absolute", inset: 0, background: theme.background }} />
        <ProblemSheet />
        <Tap x={102} y={175} at={TAP_NO_ANSWER} />
      </Phone>
    }
  />
);
