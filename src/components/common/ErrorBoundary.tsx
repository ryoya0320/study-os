import { Component, type ErrorInfo, type ReactNode } from "react";

interface State {
  error: Error | null;
}

/** 画面の一部が壊れても真っ白にせず、再読み込みとデータ保全の案内を出す。 */
export class ErrorBoundary extends Component<{ children: ReactNode }, State> {
  state: State = { error: null };

  static getDerivedStateFromError(error: Error): State {
    return { error };
  }

  componentDidCatch(error: Error, info: ErrorInfo): void {
    console.error("Study OS画面エラー", error, info.componentStack);
  }

  render(): ReactNode {
    if (!this.state.error) return this.props.children;
    return (
      <div className="mx-auto max-w-xl rounded-3xl border border-rose-200 bg-rose-50 p-6 dark:border-rose-900 dark:bg-rose-950/40" role="alert">
        <h2 className="text-xl font-black text-rose-900 dark:text-rose-100">画面の表示で問題が起きました</h2>
        <p className="mt-2 leading-7 text-rose-800 dark:text-rose-200">
          学習記録はこの端末に保存されたままです。再読み込みしても直らない場合は、マイページのデータ管理からバックアップを取ってください。
        </p>
        <p className="mt-3 break-words rounded-2xl bg-white/70 p-3 font-mono text-xs leading-5 text-rose-700 dark:bg-slate-950/60 dark:text-rose-300">
          {this.state.error.message}
        </p>
        <div className="mt-5 flex flex-wrap gap-3">
          <button
            type="button"
            onClick={() => window.location.reload()}
            className="inline-flex min-h-11 items-center rounded-2xl bg-brand-600 px-4 py-2.5 text-sm font-bold text-white"
          >
            再読み込みする
          </button>
          <button
            type="button"
            onClick={() => {
              window.location.hash = "/";
              this.setState({ error: null });
            }}
            className="inline-flex min-h-11 items-center rounded-2xl border border-rose-300 bg-white px-4 py-2.5 text-sm font-bold text-rose-700 dark:border-rose-800 dark:bg-slate-900 dark:text-rose-200"
          >
            ホームへ戻る
          </button>
        </div>
      </div>
    );
  }
}
