import React from "react";
import { Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { Avatar, BigButton, Card, Pill } from "../ui/components";
import { Icon, IconName } from "../ui/Icon";
import { coordinatorTabs, LargeTitle, Phone, Screen, TabBar, Tap } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, type } from "../ui/theme";

const TAP_CONFIRM = 150;

const Stat: React.FC<{ value: string; label: string; icon: IconName; color: string }> = ({
  value,
  label,
  icon,
  color,
}) => (
  <div
    style={{
      padding: 16,
      borderRadius: theme.radius,
      background: theme.card,
      display: "flex",
      flexDirection: "column",
      gap: 8,
    }}
  >
    <div style={{ color }}>
      <Icon name={icon} size={22} strokeWidth={2.2} />
    </div>
    <div style={{ fontSize: 34, fontWeight: 700, lineHeight: 1 }}>{value}</div>
    <div style={{ ...type.subheadline, fontWeight: 500, color: theme.secondary, minHeight: 40 }}>{label}</div>
  </div>
);

const OverviewScreen: React.FC = () => {
  const frame = useCurrentFrame();
  const confirmed = frame >= TAP_CONFIRM;
  return (
    <Screen
      scrollY={interpolate(frame, [70, 105], [0, 330], {
        extrapolateLeft: "clamp",
        extrapolateRight: "clamp",
        easing: Easing.bezier(0.45, 0, 0.2, 1),
      })}
    >
      <LargeTitle title="Overview" />
      <div style={{ padding: "8px 16px", display: "flex", flexDirection: "column", gap: 16 }}>
        <div>
          <div style={type.title2}>Good morning, Dana</div>
          <div style={{ color: theme.secondary }}>Here's what needs you today.</div>
        </div>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12 }}>
          <Stat value="2/3" label="Checked in today" icon="checkCircle" color={theme.accent} />
          <Stat value={confirmed ? "1" : "2"} label="Shifts need coverage" icon="calendar" color={theme.danger} />
          <Stat value="2" label="Changes to confirm" icon="seal" color={theme.attention} />
          <Stat value="1" label="Delivery problems" icon="bubble" color={theme.pending} />
        </div>

        <div style={{ ...type.title3, fontWeight: 700, padding: "8px 4px 0" }}>Needs attention</div>
        <Card>
          <div style={{ display: "flex", flexDirection: "column", gap: 6 }}>
            <div style={type.headline}>Tomorrow · Route 7 · South Berkeley</div>
            <div>
              {confirmed ? (
                <Pill text="Covered" icon="checkCircle" color={theme.confirmed} />
              ) : (
                <Pill text="Awaiting approval" icon="clock" color={theme.pending} />
              )}
            </div>
          </div>
          <div style={{ display: "flex", gap: 10, alignItems: "center", ...type.subheadline }}>
            <Avatar initials="JL" size={32} color={theme.pending} />
            <div>
              <b>Jordan L.</b> offered to cover for Sam P.
            </div>
          </div>
          <div style={{ ...type.subheadline, fontStyle: "italic" }}>“Family visiting this weekend.”</div>
          {confirmed ? (
            <div style={{ ...type.subheadline, color: theme.confirmed, fontWeight: 600 }}>
              Jordan is now on Route 7 for tomorrow.
            </div>
          ) : (
            <div style={{ display: "flex", gap: 10 }}>
              <BigButton kind="secondary">Decline</BigButton>
              <BigButton>Confirm</BigButton>
            </div>
          )}
        </Card>
        <Card>
          <div style={{ display: "flex", flexDirection: "column", gap: 6 }}>
            <div style={type.headline}>Wed, Dec 2 · Route 2 · West Berkeley</div>
            <div>
              <Pill text="Needs coverage" icon="warning" color={theme.danger} />
            </div>
          </div>
          <div style={{ ...type.subheadline, color: theme.secondary }}>2 volunteers marked available: Priya, Marcus</div>
          <BigButton icon="people">Assign a volunteer</BigButton>
        </Card>
      </div>
    </Screen>
  );
};

export const Coordinator: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          COORDINATOR · OVERVIEW
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Everything that needs you, in one place
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          Check-ins, coverage gaps, changes to confirm, and delivery problems. Approving a pickup syncs to the
          volunteer's phone instantly.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <OverviewScreen />
        <TabBar tabs={coordinatorTabs} selected={0} />
        <Tap x={285} y={445} at={TAP_CONFIRM} />
      </Phone>
    }
  />
);
