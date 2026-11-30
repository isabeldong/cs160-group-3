import React from "react";
import { Interactive, interpolate, useCurrentFrame } from "remotion";
import { Avatar, BigButton, Card, Label, Pill } from "../ui/components";
import { LargeTitle, Phone, Screen, TabBar, Tap, volunteerTabs } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, type } from "../ui/theme";

const TAP_PICK_UP = 95;

const ShiftsScreen: React.FC = () => {
  const frame = useCurrentFrame();
  const claimed = frame >= TAP_PICK_UP;
  return (
    <Screen>
      <LargeTitle title="Shifts" />
      <div style={{ padding: "8px 16px", display: "flex", flexDirection: "column", gap: 14 }}>
        <div style={{ ...type.title3, fontWeight: 700, padding: "8px 4px 0" }}>Your shifts</div>
        <div style={{ ...type.subheadline, color: theme.secondary, padding: "0 4px", marginTop: -8 }}>
          Can't make it? Tap a shift to request a swap — other volunteers can pick it up.
        </div>
        <Card>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
            <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
              <div style={type.headline}>Tue, Dec 1 · Route 4 · North Berkeley</div>
              <div style={{ ...type.subheadline, color: theme.secondary }}>Pickup 9:30 AM · 5 stops · ~75 min</div>
            </div>
          </div>
          <div>
            <Pill text="Covered" icon="checkCircle" color={theme.confirmed} />
          </div>
        </Card>

        <div style={{ ...type.title3, fontWeight: 700, padding: "8px 4px 0" }}>Open shifts</div>
        <Card>
          <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
            <div style={type.headline}>Tomorrow · Route 7 · South Berkeley</div>
            <div style={{ ...type.subheadline, color: theme.secondary }}>Pickup 9:30 AM · 4 stops · ~65 min</div>
          </div>
          <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
            <Avatar initials="SP" size={28} />
            <div style={{ ...type.subheadline, fontStyle: "italic" }}>“Family visiting this weekend.” — Sam P.</div>
          </div>
          <Label icon="calendar" color={theme.confirmed} iconSize={13} style={type.caption}>
            You're usually free Saturdays
          </Label>
          {claimed ? (
            <div
              style={{
                display: "flex",
                flexDirection: "column",
                gap: 8,
                opacity: interpolate(frame, [TAP_PICK_UP, TAP_PICK_UP + 10], [0, 1], {
                  extrapolateLeft: "clamp",
                  extrapolateRight: "clamp",
                }),
              }}
            >
              <div>
                <Pill text="Awaiting approval" icon="clock" color={theme.pending} />
              </div>
              <div style={{ ...type.subheadline, color: theme.secondary }}>
                Dana will confirm, and you'll get the same route and stop instructions.
              </div>
            </div>
          ) : (
            <BigButton>Pick up</BigButton>
          )}
        </Card>
      </div>
    </Screen>
  );
};

export const Shifts: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          VOLUNTEER · SHIFTS
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Swap shifts without the phone tag
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          A volunteer who can't make it posts the shift. Someone who's free picks it up, and the coordinator
          confirms.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <ShiftsScreen />
        <TabBar tabs={volunteerTabs} selected={1} />
        <Tap x={195} y={612} at={TAP_PICK_UP} />
      </Phone>
    }
  />
);
