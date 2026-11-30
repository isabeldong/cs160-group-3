import { Composition } from "remotion";
import { MealsHelperDemo } from "./MealsHelperDemo";

export const RemotionRoot: React.FC = () => {
  return (
    <>
      <Composition
        id="MealsHelperDemo"
        component={MealsHelperDemo}
        durationInFrames={1830}
        fps={30}
        width={1920}
        height={1080}
      />
    </>
  );
};
