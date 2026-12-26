import { Card, ProgressBar } from "../common";
import type { SubjectProgress } from "../../lib/progress";
import { subjectById } from "../../lib/subjects";

export function StatCard({
  label,
  value,
  note
}: {
  label: string;
  value: string;
  note: string;
}) {
  return (
    <Card className="p-4">
      <p className="text-xs font-black tracking-wide text-slate-500 dark:text-slate-400">{label}</p>
      <p className="mt-2 text-2xl font-black tracking-tight text-slate-950 dark:text-white">{value}</p>
      <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">{note}</p>
    </Card>
  );
}

export function SubjectProgressCard({
  progress,
  onOpen
}: {
  progress: SubjectProgress;
  onOpen: () => void;
}) {
  const subject = subjectById[progress.subject];
  return (
    <button
      type="button"
      onClick={onOpen}
      className="rounded-3xl border border-blue-100 bg-white p-5 text-left shadow-card transition hover:border-blue-200 hover:bg-blue-50/50 dark:border-slate-800 dark:bg-slate-900 dark:hover:bg-slate-800"
    >
      <div className="flex items-center gap-3">
        <span className={`grid h-11 w-11 place-items-center rounded-2xl text-lg font-black ${subject.accentClass}`}>
          {subject.shortName}
        </span>
        <span>
          <span className="block text-lg font-black text-slate-950 dark:text-white">{subject.name}</span>
          <span className="block text-sm font-semibold text-slate-500 dark:text-slate-400">{subject.description}</span>
        </span>
        <span className="ml-auto text-xl text-slate-400" aria-hidden="true">›</span>
      </div>
      <div className="mt-5">
        <ProgressBar value={progress.masteryRate} label={`${subject.name}の習熟度`} />
      </div>
      <div className="mt-3 flex justify-between text-xs font-bold text-slate-500 dark:text-slate-400">
        <span>挑戦 {progress.attempted}/{progress.total}問</span>
        <span>覚えた {progress.mastered}問・{progress.masteryRate}%</span>
      </div>
    </button>
  );
}
