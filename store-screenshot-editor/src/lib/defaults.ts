import { DEFAULT_LOCALE } from "./locale";
import type { Device, ProjectState, Slide } from "./types";

let _id = 0;
export const nid = () => `s_${Date.now().toString(36)}_${(_id++).toString(36)}`;

const en = (s: string) => ({ [DEFAULT_LOCALE]: s });
const zh = (s: string) => ({ "zh-Hans": s, [DEFAULT_LOCALE]: s });

function makeStarterSlides(): Slide[] {
  return [
    {
      id: nid(),
      layout: "hero",
      label: zh("宠物档案"),
      headline: zh("把每只毛孩子\n都照顾得清清楚楚"),
      screenshot: "/screenshots/apple/iphone/{locale}/01.png",
    },
    {
      id: nid(),
      layout: "device-bottom",
      label: zh("账本"),
      headline: zh("看懂每一笔\n养宠花费"),
      screenshot: "/screenshots/apple/iphone/{locale}/02.png",
    },
    {
      id: nid(),
      layout: "two-devices",
      label: zh("日记"),
      headline: zh("记录陪伴里的\n闪光瞬间"),
      screenshot: "/screenshots/apple/iphone/{locale}/03.png",
      screenshotSecondary: "/screenshots/apple/iphone/{locale}/01.png",
    },
    {
      id: nid(),
      layout: "device-top",
      label: zh("提醒"),
      headline: zh("疫苗驱虫洗护\n一件都不忘"),
      screenshot: "/screenshots/apple/iphone/{locale}/04.png",
    },
  ];
}

function ipadStarter(): Slide[] {
  return [
    {
      id: nid(),
      layout: "hero",
      label: en("MEET YOUR APP"),
      headline: en("Made for\nthe big screen."),
      screenshot: "",
    },
    {
      id: nid(),
      layout: "device-bottom",
      label: en("FEATURE 01"),
      headline: en("Built for\nfocus."),
      screenshot: "",
    },
    {
      id: nid(),
      layout: "device-top",
      label: en("FEATURE 02"),
      headline: en("Always within reach."),
      screenshot: "",
      inverted: true,
    },
  ];
}

function tabletStarter(kind: "7" | "10"): Slide[] {
  return [
    {
      id: nid(),
      layout: "hero",
      label: en("MEET YOUR APP"),
      headline: en(kind === "7" ? "Pocket-sized\npower." : "Made for\nthe big screen."),
      screenshot: "",
    },
    {
      id: nid(),
      layout: "split-landscape",
      label: en("FEATURE 01"),
      headline: en("Wide canvas,\nbigger ideas."),
      screenshot: "",
    },
  ];
}

function fgStarter(): Slide[] {
  return [
    {
      id: nid(),
      layout: "feature-graphic",
      label: {},
      headline: en("Your tagline goes here."),
      screenshot: "",
    },
  ];
}

export const DEFAULT_PROJECT: ProjectState = {
  appName: "宠昵",
  themeId: "clean-light",
  locales: ["zh-Hans"],
  locale: "zh-Hans",
  device: "iphone",
  orientation: "portrait",
  appIcon: "/app-icon.png",
  slidesByDevice: {
    iphone: makeStarterSlides(),
    android: makeStarterSlides(),
    ipad: ipadStarter(),
    "android-7": tabletStarter("7"),
    "android-10": tabletStarter("10"),
    "feature-graphic": fgStarter(),
  },
};

export function newSlide(layout: Slide["layout"] = "device-bottom"): Slide {
  return {
    id: nid(),
    layout,
    label: en("NEW"),
    headline: en("Edit this\nheadline."),
    screenshot: "",
  };
}

export function detectPlatform(device: Device): "ios" | "android" {
  return device === "iphone" || device === "ipad" ? "ios" : "android";
}
