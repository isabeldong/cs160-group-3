import React from "react";
import { Easing, Interactive, interpolate, useCurrentFrame } from "remotion";
import { BigButton, IconBadge } from "../ui/components";
import { Icon, IconName } from "../ui/Icon";
import { Phone, Screen, Tap } from "../ui/Phone";
import { SceneLayout } from "../ui/SceneLayout";
import { theme, tint, type } from "../ui/theme";

const Feature: React.FC<{ icon: IconName; text: string; delay: number }> = ({ icon, text, delay }) => {
  const frame = useCurrentFrame();
  return (
    <div
      style={{
        display: "flex",
        alignItems: "center",
        gap: 14,
        ...type.subheadline,
        fontWeight: 500,
        opacity: interpolate(frame, [delay, delay + 12], [0, 1], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
        }),
        translate: interpolate(frame, [delay, delay + 16], ["16px 0px", "0px 0px"], {
          extrapolateLeft: "clamp",
          extrapolateRight: "clamp",
          easing: Easing.bezier(0.16, 1, 0.3, 1),
        }),
      }}
    >
      <IconBadge icon={icon} size={34} />
      {text}
    </div>
  );
};

const DemoButton: React.FC<{ title: string; icon: IconName }> = ({ title, icon }) => (
  <div
    style={{
      flex: 1,
      minHeight: 44,
      borderRadius: 999,
      background: "rgba(255,255,255,0.75)",
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      gap: 8,
      ...type.subheadline,
      fontWeight: 600,
    }}
  >
    <Icon name={icon} size={17} strokeWidth={2.2} />
    {title}
  </div>
);

export const Welcome: React.FC = () => (
  <SceneLayout
    caption={
      <>
        <Interactive.Div name="Step" style={{ fontSize: 30, fontWeight: 700, color: "#1C7366", letterSpacing: 2 }}>
          ONE APP, TWO ROLES
        </Interactive.Div>
        <Interactive.Div
          name="Headline"
          style={{ fontSize: 84, fontWeight: 800, lineHeight: 1.05, color: "#0E1F1C", letterSpacing: -1.5 }}
        >
          Built for volunteers and coordinators
        </Interactive.Div>
        <Interactive.Div name="Body" style={{ fontSize: 40, lineHeight: 1.35, color: "#4A5652" }}>
          Volunteers get clear stop instructions. Coordinators keep one shared record current. Everything
          syncs live through Supabase.
        </Interactive.Div>
      </>
    }
    phone={
      <Phone>
        <Screen
          background={`linear-gradient(${tint(theme.accent, 0.18)}, ${theme.background} 50%)`}
        >
          <div
            style={{
              height: 790,
              padding: 24,
              display: "flex",
              flexDirection: "column",
              justifyContent: "space-between",
            }}
          >
            <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 20, marginTop: 56 }}>
              <div
                style={{
                  width: 112,
                  height: 112,
                  borderRadius: 32,
                  background: `linear-gradient(#2A8F80, ${theme.accent})`,
                  boxShadow: `0 10px 20px ${tint(theme.accent, 0.35)}`,
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                }}
              >
                <Icon name="takeout" size={58} color="white" strokeWidth={1.9} />
              </div>
              <div style={{ ...type.largeTitle, textAlign: "center" }}>Meals on Wheels Helper</div>
              <div style={{ ...type.title3, color: theme.secondary, textAlign: "center", marginTop: -10 }}>
                Current instructions for every stop.
                <br />
                Covered routes for every day.
              </div>
              <div style={{ display: "flex", flexDirection: "column", gap: 14, marginTop: 12, alignSelf: "stretch" }}>
                <Feature icon="key" text="Know how to get in before you leave the car" delay={22} />
                <Feature icon="seal" text="See who confirmed each instruction, and when" delay={30} />
                <Feature icon="swap" text="Swap shifts without the phone tag" delay={38} />
              </div>
            </div>
            <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
              <BigButton>Create an account</BigButton>
              <BigButton kind="secondary">Sign in with email</BigButton>
              <div
                style={{
                  ...type.footnote,
                  fontWeight: 600,
                  color: theme.secondary,
                  textAlign: "center",
                  marginTop: 8,
                }}
              >
                Explore the demo
              </div>
              <div style={{ display: "flex", gap: 10 }}>
                <DemoButton title="Volunteer" icon="car" />
                <DemoButton title="Coordinator" icon="clipboard" />
              </div>
            </div>
          </div>
        </Screen>
        <Tap x={105} y={790} at={120} />
      </Phone>
    }
  />
);
