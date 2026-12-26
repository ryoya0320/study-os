import type { ButtonHTMLAttributes, ReactNode } from "react";
import { useState } from "react";

export function Card({ children, className = "" }: { children: ReactNode; className?: string }) {
  return (
    <section
      className={`rounded-3xl border border-blue-100 bg-white p-5 shadow-card dark:border-slate-800 dark:bg-slate-900 ${className}`}
    >
      {children}
    </section>
  );
}

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: "primary" | "secondary" | "ghost" | "danger";
}

export function Button({ variant = "primary", className = "", type = "button", ...props }: ButtonProps) {
  const variants = {
    primary: "bg-brand-600 text-white hover:bg-brand-700 disabled:bg-slate-300 dark:disabled:bg-slate-700",
    secondary:
      "border border-blue-200 bg-white text-brand-700 hover:bg-blue-50 dark:border-slate-700 dark:bg-slate-900 dark:text-blue-200 dark:hover:bg-slate-800",
    ghost: "text-slate-600 hover:bg-blue-50 dark:text-slate-300 dark:hover:bg-slate-800",
    danger: "bg-rose-50 text-rose-700 hover:bg-rose-100 dark:bg-rose-950/50 dark:text-rose-200"
  } as const;

  return (
    <button
      type={type}
      className={`inline-flex min-h-11 items-center justify-center gap-2 rounded-2xl px-4 py-2.5 text-sm font-bold transition disabled:cursor-not-allowed disabled:opacity-60 ${variants[variant]} ${className}`}
      {...props}
    />
  );
}

export function PageHeader({
  eyebrow,
  title,
  description,
  action
}: {
  eyebrow: string;
  title: string;
  description: string;
  action?: ReactNode;
}) {
  return (
    <div className="mb-5 flex flex-wrap items-end justify-between gap-4">
      <div>
        <p className="text-xs font-black uppercase tracking-[0.18em] text-brand-600 dark:text-blue-300">
          {eyebrow}
        </p>
        <h1 className="mt-1 text-3xl font-black tracking-tight text-slate-950 dark:text-white">{title}</h1>
        <p className="mt-2 max-w-2xl leading-7 text-slate-600 dark:text-slate-300">{description}</p>
      </div>
      {action}
    </div>
  );
}

export function ProgressBar({ value, label }: { value: number; label: string }) {
  const clamped = Math.max(0, Math.min(100, value));
  return (
    <div>
      <div
        className="h-2.5 overflow-hidden rounded-full bg-blue-100 dark:bg-slate-800"
        role="progressbar"
        aria-label={label}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={Math.round(clamped)}
      >
        <div className="h-full rounded-full bg-brand-600 transition-[width]" style={{ width: `${clamped}%` }} />
      </div>
    </div>
  );
}

export function ConnectionNotice({
  title,
  description,
  steps,
  buttonLabel = "接続手順を見る"
}: {
  title: string;
  description: string;
  steps: readonly string[];
  buttonLabel?: string;
}) {
  const [open, setOpen] = useState(false);
  return (
    <Card className="border-dashed">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="max-w-2xl">
          <span className="rounded-full bg-amber-100 px-3 py-1 text-xs font-black text-amber-800 dark:bg-amber-950 dark:text-amber-200">
            接続待ち
          </span>
          <h2 className="mt-3 text-xl font-black text-slate-950 dark:text-white">{title}</h2>
          <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">{description}</p>
        </div>
        <Button variant="secondary" onClick={() => setOpen((value) => !value)} aria-expanded={open}>
          {open ? "手順を閉じる" : buttonLabel}
        </Button>
      </div>
      {open ? (
        <ol className="mt-5 list-decimal space-y-2 rounded-2xl bg-blue-50 p-5 pl-9 leading-7 text-slate-700 dark:bg-slate-800 dark:text-slate-200">
          {steps.map((step) => (
            <li key={step}>{step}</li>
          ))}
        </ol>
      ) : null}
    </Card>
  );
}

export function EmptyState({
  title,
  description,
  action
}: {
  title: string;
  description: string;
  action?: ReactNode;
}) {
  return (
    <div className="rounded-3xl border border-dashed border-blue-200 bg-blue-50/60 p-6 text-center dark:border-slate-700 dark:bg-slate-900">
      <h2 className="font-black text-slate-950 dark:text-white">{title}</h2>
      <p className="mx-auto mt-2 max-w-lg leading-7 text-slate-600 dark:text-slate-300">{description}</p>
      {action ? <div className="mt-4">{action}</div> : null}
    </div>
  );
}
