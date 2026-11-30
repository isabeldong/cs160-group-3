import React from "react";
import { linearTiming, TransitionSeries } from "@remotion/transitions";
import { fade } from "@remotion/transitions/fade";
import { slide } from "@remotion/transitions/slide";
import { AiUpdate } from "./scenes/AiUpdate";
import { Conflict } from "./scenes/Conflict";
import { Coordinator } from "./scenes/Coordinator";
import { Intro } from "./scenes/Intro";
import { Outro } from "./scenes/Outro";
import { ReportProblem } from "./scenes/ReportProblem";
import { Shifts } from "./scenes/Shifts";
import { StopDetail } from "./scenes/StopDetail";
import { Today } from "./scenes/Today";
import { Welcome } from "./scenes/Welcome";

// 10 scenes (1965 frames) minus 9 transitions of 15 frames = 1830 frames.
export const MealsHelperDemo: React.FC = () => (
  <TransitionSeries name="Scenes">
    <TransitionSeries.Sequence name="Intro" durationInFrames={120}>
      <Intro />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="Welcome" durationInFrames={150}>
      <Welcome />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="Today" durationInFrames={255}>
      <Today />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition
      presentation={slide({ direction: "from-right" })}
      timing={linearTiming({ durationInFrames: 15 })}
    />
    <TransitionSeries.Sequence name="Stop detail" durationInFrames={240}>
      <StopDetail />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="Report a problem" durationInFrames={210}>
      <ReportProblem />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="Conflicting notes" durationInFrames={180}>
      <Conflict />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="Shifts" durationInFrames={165}>
      <Shifts />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition
      presentation={slide({ direction: "from-right" })}
      timing={linearTiming({ durationInFrames: 15 })}
    />
    <TransitionSeries.Sequence name="Coordinator overview" durationInFrames={210}>
      <Coordinator />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="AI update" durationInFrames={270}>
      <AiUpdate />
    </TransitionSeries.Sequence>
    <TransitionSeries.Transition presentation={fade()} timing={linearTiming({ durationInFrames: 15 })} />
    <TransitionSeries.Sequence name="Outro" durationInFrames={165}>
      <Outro />
    </TransitionSeries.Sequence>
  </TransitionSeries>
);
