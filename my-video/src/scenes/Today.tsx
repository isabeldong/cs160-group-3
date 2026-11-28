import React from "react";
import { Interactive, interpolate, useCurrentFrame } from "remotion";
import { BigButton, Card, Caps, IconBadge, Label, Pill, Segmented, StopNumber } from "../ui/components";
import { Icon } from "../ui/Icon";
import { LargeTitle, Phone, Screen, TabBar, Tap, volunteerTabs } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, tint, type } from "../ui/theme";

// Frames within this scene.
const CHECK_IN = 75;
const FIRST_DELIVERY = 150;
const TAP_HAROLD = 222;

const ProgressRing: React.FC<{ progress: number }> = ({ progress }) => {
  const r = 28;
  const c = 2 * Math.PI * r;
  return (
    <svg width={64} height={64} viewBox="0 0 64 64" style={{ position: "absolute", inset: 0, rotate: "-90deg" }}>
      <circle cx="32" cy="32" r={r} fill="none" stroke={tint(theme.accent, 0.15)} strokeWidth={8} />
      <circle
        cx="32"
        cy="32"
        r={r}
        fill="none"
        stroke={theme.accent}
        strokeWidth={8}
        strokeLinecap="round"
        strokeDasharray={`${c * Math.max(0.001, progress)} ${c}`}
      />
    </svg>
  );
};

type Stop = { name: string; address: string; headline?: string; review?: boolean };

const stops: Stop[] = [
  { name: "Margaret H.", address: "1520 Walnut St", headline: "Front gate latch sticks — lift it, then push." },
  {
    name: "Harold K.",
    address: "2025 Vine St, Apt 2B",
    headline: "Lobby door is locked. Press buzzer 2B; if he doesn't answer, call Harold and he'll buzz you in.",
  },
  { name: "Rosa M.", address: "1600 Shattuck Ave, Apt 3", review: true },
  {
    name: "Walter B.",
    address: "1712 Cedar St, Unit 3",
    headline: "Ring unit 3 and step back from the door — Walter drops the lobby key from the third-floor window.",
  },
];

const StopRow: React.FC<{ index: number; stop: Stop; delivered: boolean; isNext: boolean }> = ({
  index,
  stop,
  delivered,
  isNext,
}) => (
  <div
    style={{
      display: "flex",
      gap: 14,
      alignItems: "flex-start",
      padding: 14,
      background: theme.card,
      borderRadius: theme.radius,
      boxShadow: isNext ? `inset 0 0 0 2px ${tint(theme.accent, 0.5)}` : undefined,
      opacity: delivered ? 0.7 : 1,
    }}
  >
    <StopNumber number={index + 1} status={delivered ? "delivered" : undefined} />
    <div style={{ flex: 1, display: "flex", flexDirection: "column", gap: 4 }}>
      <div style={{ display: "flex", gap: 8, alignItems: "center", ...type.headline }}>
        {stop.name}
        {isNext ? <Pill text="Next" color={theme.accent} /> : null}
      </div>
      <div style={{ ...type.subheadline, color: theme.secondary }}>{stop.address}</div>
      {delivered ? (
        <Label icon="checkCircle" color={theme.confirmed} style={{ ...type.subheadline, fontWeight: 500 }}>
          Handed to recipient · 10:08 AM
        </Label>
      ) : stop.review ? (
        <Label icon="warning" color={theme.attention} style={{ ...type.subheadline, fontWeight: 500 }}>
          Notes disagree — check before you go
        </Label>
      ) : (
        <div
          style={{
            ...type.subheadline,
            display: "-webkit-box",
            WebkitLineClamp: 2,
            WebkitBoxOrient: "vertical",
            overflow: "hidden",
          }}
        >
          {stop.headline}
        </div>
      )}
    </div>
    <div style={{ color: theme.tertiary, paddingTop: 10 }}>
      <Icon name="chevron" size={16} strokeWidth={2.6} />
    </div>
  </div>
);

const TodayScreen: React.FC = () => {
  const frame = useCurrentFrame();
  const checkedIn = frame >= CHECK_IN;
  const delivered = frame >= FIRST_DELIVERY ? 1 : 0;
  const collapse = interpolate(frame, [CHECK_IN, CHECK_IN + 14], [1, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  return (
    <Screen
      scrollY={interpolate(frame, [FIRST_DELIVERY + 12, FIRST_DELIVERY + 40], [0, 110], {
        extrapolateLeft: "clamp",
        extrapolateRight: "clamp",
      })}
    >
      <LargeTitle title="Today" trailing="phone" />
      <div style={{ padding: "8px 16px", display: "flex", flexDirection: "column", gap: 16 }}>
        <Card padding={18}>
          <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
            <div style={{ flex: 1, display: "flex", flexDirection: "column", gap: 6 }}>
              <Caps>FRIDAY, NOVEMBER 27</Caps>
              <div style={type.title2}>Route 4 · North Berkeley</div>
              <div style={{ display: "flex", gap: 12, ...type.subheadline, color: theme.secondary }}>
                <Label icon="clock">9:30 AM</Label>
                <Label icon="pin">5 stops</Label>
              </div>
            </div>
            <div style={{ position: "relative", width: 64, height: 64 }}>
              <ProgressRing progress={delivered / 5} />
              <div
                style={{
                  position: "absolute",
                  inset: 0,
                  display: "flex",
                  flexDirection: "column",
                  alignItems: "center",
                  justifyContent: "center",
                }}
              >
                <div style={{ ...type.title3, fontWeight: 700, lineHeight: 1 }}>{delivered}</div>
                <div style={{ fontSize: 11, color: theme.secondary }}>of 5</div>
              </div>
            </div>
          </div>
          {checkedIn ? (
            <Label icon="checkCircle" color={theme.confirmed} style={{ ...type.footnote, fontWeight: 500 }}>
              Checked in at 9:32 AM · Deliver 10 AM – 1 PM
            </Label>
          ) : null}
        </Card>

        {collapse > 0 ? (
          <div style={{ opacity: collapse, height: 236 * collapse, marginBottom: -16 * (1 - collapse), overflow: "hidden" }}>
            <Card padding={18}>
              <div style={{ display: "flex", gap: 14, alignItems: "flex-start" }}>
                <IconBadge icon="people" color={theme.attention} size={44} />
                <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
                  <div style={type.headline}>Check in at pickup</div>
                  <div style={{ ...type.subheadline, color: theme.secondary }}>
                    Walk through today's route with Dana at the North Berkeley pickup site. Ask about any stop
                    that's unclear before you head out.
                  </div>
                </div>
              </div>
              <BigButton icon="check">I've checked in</BigButton>
            </Card>
          </div>
        ) : null}

        <Segmented items={["List", "Map"]} selected={0} />

        <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          {stops.map((stop, i) => (
            <StopRow
              key={stop.name}
              index={i}
              stop={stop}
              delivered={i < delivered}
              isNext={i === delivered}
            />
          ))}
        </div>
      </div>
    </Screen>
  );
};

export const Today: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          VOLUNTEER · TODAY
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Check in, then follow the route
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          We kept the in-person check-in at pickup. After that, every stop is in order, and the next one is
          highlighted.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <TodayScreen />
        <TabBar tabs={volunteerTabs} selected={0} />
        <Tap x={195} y={455} at={CHECK_IN} />
        <Tap x={200} y={560} at={TAP_HAROLD} />
      </Phone>
    }
  />
);
