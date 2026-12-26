import type { Subject, SubjectId } from "../types";

export const subjects: Subject[] = [
  {
    id: "japanese",
    name: "国語",
    shortName: "国",
    description: "漢字・文法・古文・文学",
    accentClass: "bg-rose-50 text-rose-700 dark:bg-rose-950/50 dark:text-rose-200"
  },
  {
    id: "math",
    name: "数学",
    shortName: "数",
    description: "計算・関数・図形・確率",
    accentClass: "bg-blue-50 text-blue-700 dark:bg-blue-950/50 dark:text-blue-200"
  },
  {
    id: "english",
    name: "英語",
    shortName: "英",
    description: "単語・文法・表現",
    accentClass: "bg-violet-50 text-violet-700 dark:bg-violet-950/50 dark:text-violet-200"
  },
  {
    id: "science",
    name: "理科",
    shortName: "理",
    description: "化学・運動とエネルギー・生命・地球",
    accentClass: "bg-emerald-50 text-emerald-700 dark:bg-emerald-950/50 dark:text-emerald-200"
  },
  {
    id: "social",
    name: "社会",
    shortName: "社",
    description: "地理・歴史・公民",
    accentClass: "bg-amber-50 text-amber-700 dark:bg-amber-950/50 dark:text-amber-200"
  }
];

export const subjectById = Object.fromEntries(
  subjects.map((subject) => [subject.id, subject])
) as Record<SubjectId, Subject>;
