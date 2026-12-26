import { useMemo, useState } from "react";
import { Button, Card, EmptyState } from "../common";
import {
  difficultyLabels,
  questionById,
  searchQuestions,
  subjectById,
  subjects
} from "../../lib";
import { loadExtras, saveExtras } from "../../services/storage";
import { communityService } from "../../services/connected";
import type { Difficulty, LocalExtras, Question, SubjectId } from "../../types";
import { createId, formatClock } from "../../utils";

const inputClass =
  "mt-2 w-full min-w-0 rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";
const chipClass = (active: boolean) =>
  `rounded-full px-3 py-2 text-sm font-black transition ${
    active
      ? "bg-brand-600 text-white"
      : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
  }`;

type ListFilter = "all" | "favorites" | "bookmarks";

export function LibraryPanel({
  onStartQuestions,
  onStartMock
}: {
  onStartQuestions: (questions: Question[], label: string) => void;
  onStartMock?: (setId: string, label: string) => void;
}) {
  const [extras, setExtras] = useState<LocalExtras>(() => loadExtras());
  const [query, setQuery] = useState("");
  const [subject, setSubject] = useState<SubjectId | "all">("all");
  const [unit, setUnit] = useState("");
  const [difficulty, setDifficulty] = useState<Difficulty | "all">("all");
  const [listFilter, setListFilter] = useState<ListFilter>("all");
  const [historyQuery, setHistoryQuery] = useState("");
  const [setName, setSetName] = useState("");
  const [editingSetId, setEditingSetId] = useState<string | null>(null);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [message, setMessage] = useState("");
  const [entranceSubject, setEntranceSubject] = useState<SubjectId | "all">("all");
  const [shareCloudId, setShareCloudId] = useState("");
  const [shareVisibility, setShareVisibility] = useState<"private" | "shared" | "public">("shared");
  const [shareRecipient, setShareRecipient] = useState("");
  const [shareGroup, setShareGroup] = useState("");
  const [shareInvite, setShareInvite] = useState(false);
  const [createdShareCode, setCreatedShareCode] = useState("");
  const [acceptShareCode, setAcceptShareCode] = useState("");

  const persist = (next: LocalExtras) => {
    setExtras(next);
    saveExtras(next);
  };

  const pool = useMemo(() => {
    const generated = extras.generatedQuestions;
    const { questions: baseQuestions } = { questions: searchQuestions({}) };
    return [...baseQuestions, ...generated];
  }, [extras.generatedQuestions]);
  const resolveQuestion = (id: string) => pool.find((question) => question.id === id) ?? questionById.get(id);
  const units = useMemo(
    () =>
      Array.from(
        new Set(
          searchQuestions({ subject, pool }).map((question) => question.unit)
        )
      ).sort(),
    [subject, pool]
  );

  const onlyIds =
    listFilter === "favorites"
      ? extras.favoriteQuestionIds
      : listFilter === "bookmarks"
        ? extras.bookmarkedQuestionIds
        : null;
  const results = searchQuestions({ query, subject, unit, difficulty, onlyIds, pool });

  const toggleList = (key: "favoriteQuestionIds" | "bookmarkedQuestionIds", id: string) => {
    const list = extras[key].includes(id)
      ? extras[key].filter((item) => item !== id)
      : [...extras[key], id];
    persist({ ...extras, [key]: list });
  };

  const saveSet = () => {
    if (!setName.trim() || selectedIds.length === 0) {
      setMessage("セット名と、入れる問題（チェック）を選んでください。");
      return;
    }
    if (editingSetId) {
      persist({
        ...extras,
        questionSets: extras.questionSets.map((set) =>
          set.id === editingSetId
            ? { ...set, name: setName.trim(), questionIds: selectedIds, updatedAt: Date.now() }
            : set
        )
      });
      setMessage("問題セットを更新しました。");
    } else {
      persist({
        ...extras,
        questionSets: [
          {
            id: createId("set"),
            name: setName.trim(),
            questionIds: selectedIds,
            createdAt: Date.now(),
            updatedAt: Date.now()
          },
          ...extras.questionSets
        ]
      });
      setMessage("問題セットを作成しました。");
    }
    setEditingSetId(null);
    setSetName("");
    setSelectedIds([]);
  };

  const history = [...extras.answerHistory].reverse().filter((entry) => {
    const q = historyQuery.trim().toLowerCase();
    if (!q) return true;
    const question = resolveQuestion(entry.questionId);
    return `${subjectById[entry.subject].name} ${entry.unit} ${question?.prompt ?? ""}`
      .toLowerCase()
      .includes(q);
  });
  const reviewHistory = history.filter((entry) => entry.wasReview);

  return (
    <div className="space-y-4">
      <Card>
        <h2 className="text-xl font-black text-slate-950 dark:text-white">問題検索・お気に入り・ブックマーク</h2>
        <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
          教科名・単元・問題文・解説から検索できます。オリジナル教材は実難易度、ゼロ勉分は推定です。
        </p>
        <div className="mt-4 grid gap-3 sm:grid-cols-2">
          <label className="block sm:col-span-2">
            <span className="text-sm font-black">キーワード（教科・単元・問題文）</span>
            <input
              value={query}
              onChange={(event) => setQuery(event.target.value)}
              className={inputClass}
              placeholder="例：数学 因数分解／apple"
            />
          </label>
          <label className="block">
            <span className="text-sm font-black">教科</span>
            <select
              value={subject}
              onChange={(event) => {
                setSubject(event.target.value as SubjectId | "all");
                setUnit("");
              }}
              className={inputClass}
            >
              <option value="all">すべての教科</option>
              {subjects.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
            </select>
          </label>
          <label className="block">
            <span className="text-sm font-black">単元</span>
            <select value={unit} onChange={(event) => setUnit(event.target.value)} className={inputClass}>
              <option value="">すべての単元</option>
              {units.map((item) => (
                <option key={item} value={item}>
                  {item}
                </option>
              ))}
            </select>
          </label>
          <label className="block">
            <span className="text-sm font-black">難易度（ゼロ勉分は推定）</span>
            <select
              value={difficulty}
              onChange={(event) => setDifficulty(event.target.value as Difficulty | "all")}
              className={inputClass}
            >
              <option value="all">すべて</option>
              {(Object.keys(difficultyLabels) as Difficulty[]).map((value) => (
                <option key={value} value={value}>
                  {difficultyLabels[value]}
                </option>
              ))}
            </select>
          </label>
          <div>
            <span className="text-sm font-black">一覧</span>
            <div className="mt-2 flex flex-wrap gap-2">
              {(
                [
                  ["all", "すべて"],
                  ["favorites", `お気に入り ${extras.favoriteQuestionIds.length}`],
                  ["bookmarks", `ブックマーク ${extras.bookmarkedQuestionIds.length}`]
                ] as const
              ).map(([value, label]) => (
                <button key={value} type="button" onClick={() => setListFilter(value)} className={chipClass(listFilter === value)}>
                  {label}
                </button>
              ))}
            </div>
          </div>
        </div>
        <p className="mt-4 font-black text-slate-700 dark:text-slate-200">{results.length}問見つかりました</p>
        <div className="mt-3 flex flex-wrap gap-3">
          <Button
            disabled={results.length === 0}
            onClick={() => onStartQuestions(results.slice(0, 20), "検索結果を解く")}
          >
            検索結果を四択で解く（最大20問）
          </Button>
          <Button
            variant="secondary"
            disabled={selectedIds.length === 0}
            onClick={() =>
              onStartQuestions(
                selectedIds
                  .map((id) => resolveQuestion(id))
                  .filter((question): question is Question => Boolean(question)),
                "選んだ問題を解く"
              )
            }
          >
            チェックした{selectedIds.length}問を解く
          </Button>
        </div>
        {message ? <p className="mt-3 font-bold text-brand-700 dark:text-blue-200">{message}</p> : null}

        <div className="mt-5 max-h-[32rem] space-y-3 overflow-y-auto pr-1">
          {results.length === 0 ? (
            <EmptyState title="問題が見つかりません" description="検索条件を変えてください。" />
          ) : (
            results.slice(0, 60).map((question) => (
              <article key={question.id} className="rounded-2xl border border-blue-100 p-4 dark:border-slate-800">
                <div className="flex items-start gap-3">
                  <input
                    type="checkbox"
                    checked={selectedIds.includes(question.id)}
                    onChange={() =>
                      setSelectedIds((current) =>
                        current.includes(question.id)
                          ? current.filter((id) => id !== question.id)
                          : [...current, question.id]
                      )
                    }
                    className="mt-1 h-5 w-5 shrink-0 accent-blue-600"
                    aria-label="問題セットに入れる"
                  />
                  <div className="min-w-0 flex-1">
                    <p className="text-xs font-black text-slate-500 dark:text-slate-400">
                      {subjectById[question.subject].name}・{question.unit}・難易度
                      {difficultyLabels[question.difficulty]}{question.source === "zero-study-v1" ? "（推定）" : ""}
                      {extras.explanationRatings[question.id]
                        ? `・解説評価 ${extras.explanationRatings[question.id] === 1 ? "分かりやすい" : "分かりにくい"}`
                        : ""}
                    </p>
                    <p className="mt-1 break-words font-bold leading-6 text-slate-900 dark:text-white">
                      {question.prompt}
                    </p>
                    <div className="mt-2 flex flex-wrap gap-2">
                      <button
                        type="button"
                        onClick={() => toggleList("favoriteQuestionIds", question.id)}
                        className="rounded-full bg-rose-50 px-3 py-1.5 text-xs font-black text-rose-700 dark:bg-rose-950/40 dark:text-rose-200"
                      >
                        {extras.favoriteQuestionIds.includes(question.id) ? "♥ お気に入り済み" : "♡ お気に入り"}
                      </button>
                      <button
                        type="button"
                        onClick={() => toggleList("bookmarkedQuestionIds", question.id)}
                        className="rounded-full bg-blue-50 px-3 py-1.5 text-xs font-black text-brand-700 dark:bg-slate-800 dark:text-blue-200"
                      >
                        {extras.bookmarkedQuestionIds.includes(question.id) ? "ブックマーク済み" : "ブックマーク"}
                      </button>
                      <button
                        type="button"
                        onClick={() => onStartQuestions([question], "この問題を解く")}
                        className="rounded-full bg-emerald-50 px-3 py-1.5 text-xs font-black text-emerald-700 dark:bg-emerald-950/40 dark:text-emerald-200"
                      >
                        この問題を解く
                      </button>
                    </div>
                  </div>
                </div>
              </article>
            ))
          )}
        </div>
        {results.length > 60 ? (
          <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">表示は先頭60問までです。条件を絞ってください。</p>
        ) : null}
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">問題セット</h2>
        <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
          上で問題にチェックを入れて、名前を付けるとセットにできます。共有は招待・友達・グループ・公開範囲を選べますが、クラウド保存済みセットとログインが必要です。
        </p>
        <div className="mt-4 flex flex-wrap items-end gap-3">
          <label className="min-w-0 flex-1">
            <span className="text-sm font-black">セット名</span>
            <input
              value={setName}
              onChange={(event) => setSetName(event.target.value)}
              className={inputClass}
              placeholder="例：テスト前の数学"
            />
          </label>
          <Button onClick={saveSet}>{editingSetId ? "セットを更新" : `チェックした${selectedIds.length}問で作成`}</Button>
          {editingSetId ? (
            <Button
              variant="ghost"
              onClick={() => {
                setEditingSetId(null);
                setSetName("");
                setSelectedIds([]);
              }}
            >
              編集をやめる
            </Button>
          ) : null}
        </div>
        <div className="mt-5 space-y-3">
          {extras.questionSets.length === 0 ? (
            <EmptyState title="問題セットはまだありません" description="苦手問題やテスト範囲をまとめておけます。" />
          ) : (
            extras.questionSets.map((set) => (
              <article
                key={set.id}
                className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-blue-100 p-4 dark:border-slate-800"
              >
                <div className="min-w-0">
                  <p className="break-words font-black text-slate-950 dark:text-white">{set.name}</p>
                  <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
                    {set.questionIds.length}問
                    {set.kind === "mock" ? `・模試セット${set.minutes ? `・制限${set.minutes}分` : ""}` : ""}
                  </p>
                </div>
                <div className="flex flex-wrap gap-2">
                  {set.kind === "mock" && onStartMock ? (
                    <Button onClick={() => onStartMock(set.id, `${set.name}を受ける`)}>
                      時間付きで受ける
                    </Button>
                  ) : null}
                  <Button
                    variant={set.kind === "mock" ? "secondary" : "primary"}
                    onClick={() =>
                      onStartQuestions(
                        set.questionIds
                          .map((id) => resolveQuestion(id))
                          .filter((question): question is Question => Boolean(question)),
                        `${set.name}を解く`
                      )
                    }
                  >
                    解く
                  </Button>
                  <Button
                    variant="secondary"
                    onClick={() => {
                      setEditingSetId(set.id);
                      setSetName(set.name);
                      setSelectedIds(set.questionIds);
                      window.scrollTo({ top: 0, behavior: "smooth" });
                    }}
                  >
                    編集
                  </Button>
                  <Button
                    variant="danger"
                    onClick={() =>
                      persist({ ...extras, questionSets: extras.questionSets.filter((item) => item.id !== set.id) })
                    }
                  >
                    削除
                  </Button>
                </div>
              </article>
            ))
          )}
        </div>
      </Card>


      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">自作・入試形式模擬セット</h2>
        <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
          権利不明の過去問は入れていません。Study OSの自作教材（中3・高校・大学受験基礎）から、入試形式を想定した25問セットを作ります。実際の過去問ではありません。
        </p>
        <label className="mt-4 block">
          <span className="text-sm font-black">教科</span>
          <select value={entranceSubject} onChange={(event) => setEntranceSubject(event.target.value as SubjectId | "all")} className={inputClass}>
            <option value="all">5教科ミックス</option>
            {subjects.map((item) => <option key={item.id} value={item.id}>{item.name}</option>)}
          </select>
        </label>
        <Button className="mt-4" onClick={() => {
          const candidates = searchQuestions({ subject: entranceSubject, pool });
          const picked = [...candidates].sort((a, b) => a.id.localeCompare(b.id)).filter((_, index) => index % Math.max(1, Math.floor(candidates.length / 25)) === 0).slice(0, 25);
          onStartQuestions(picked.length ? picked : candidates.slice(0, 25), "自作・入試形式模擬セットを解く");
        }}>自作模擬25問をはじめる</Button>
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">問題セット共有</h2>
        <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
          初期は非公開です。クラウドへ保存済みの問題セットIDを使い、友達・招待制グループ・招待コード・公開範囲を指定します。RLSで相手以外は読めません。
        </p>
        <div className="mt-4 grid gap-3 sm:grid-cols-2">
          <label className="block"><span className="text-sm font-black">クラウド問題セットID</span>
            <input value={shareCloudId} onChange={(event) => setShareCloudId(event.target.value)} className={inputClass} /></label>
          <label className="block"><span className="text-sm font-black">公開範囲</span>
            <select value={shareVisibility} onChange={(event) => setShareVisibility(event.target.value as typeof shareVisibility)} className={inputClass}>
              <option value="private">非公開</option><option value="shared">指定相手だけ</option><option value="public">公開</option>
            </select></label>
          <label className="block"><span className="text-sm font-black">友達のユーザーID（任意）</span>
            <input value={shareRecipient} onChange={(event) => setShareRecipient(event.target.value)} className={inputClass} /></label>
          <label className="block"><span className="text-sm font-black">グループID（任意）</span>
            <input value={shareGroup} onChange={(event) => setShareGroup(event.target.value)} className={inputClass} /></label>
        </div>
        <label className="mt-4 flex items-center gap-2 font-bold">
          <input type="checkbox" checked={shareInvite} onChange={(event) => setShareInvite(event.target.checked)} className="h-5 w-5 accent-blue-600" />
          招待コードも作る
        </label>
        <Button className="mt-4" onClick={() => void communityService.shareQuestionSet({
          questionSetId: shareCloudId,
          visibility: shareVisibility,
          recipientUserId: shareRecipient || undefined,
          recipientGroupId: shareGroup || undefined,
          invite: shareInvite
        }).then((result: any) => {
          setCreatedShareCode(result.invite_code ?? "");
          setMessage("問題セット共有を保存しました。");
        }).catch((error) => setMessage(error instanceof Error ? error.message : "共有できませんでした。"))}>共有設定を保存</Button>
        {createdShareCode ? <p className="mt-3 break-all rounded-2xl bg-amber-50 p-4 font-mono text-sm dark:bg-amber-950/40">共有コード: {createdShareCode}</p> : null}
        <div className="mt-6 flex flex-col gap-2 sm:flex-row">
          <input value={acceptShareCode} onChange={(event) => setAcceptShareCode(event.target.value)} placeholder="受け取った共有コード" className={inputClass} />
          <Button variant="secondary" onClick={() => void communityService.acceptQuestionSetShare(acceptShareCode)
            .then(() => setMessage("共有問題セットを受け取りました。"))
            .catch((error) => setMessage(error instanceof Error ? error.message : "受け取れませんでした。"))}>受け取る</Button>
        </div>
        {message ? <p className="mt-4 font-semibold leading-7 text-slate-600 dark:text-slate-300">{message}</p> : null}
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">解答・学習・復習履歴</h2>
        <label className="mt-4 block">
          <span className="text-sm font-black">履歴検索</span>
          <input
            value={historyQuery}
            onChange={(event) => setHistoryQuery(event.target.value)}
            className={inputClass}
            placeholder="教科・単元・問題文で検索"
          />
        </label>
        <p className="mt-3 text-sm font-semibold text-slate-500 dark:text-slate-400">
          解答履歴 {history.length}件／うち復習 {reviewHistory.length}件（この端末の記録）
        </p>
        <div className="mt-4 max-h-80 space-y-2 overflow-y-auto pr-1">
          {history.length === 0 ? (
            <EmptyState title="履歴はまだありません" description="問題を解くと、ここに解答履歴が残ります。" />
          ) : (
            history.slice(0, 80).map((entry) => {
              const question = resolveQuestion(entry.questionId);
              return (
                <article key={entry.id} className="rounded-2xl bg-slate-50 p-3 dark:bg-slate-800">
                  <p className="break-words font-bold leading-6 text-slate-900 dark:text-white">
                    {entry.isCorrect ? "○" : "×"} {question?.prompt ?? entry.questionId}
                  </p>
                  <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
                    {new Date(entry.answeredAt).toLocaleString("ja-JP")}・{subjectById[entry.subject].name}・
                    {entry.unit}
                    {entry.wasReview ? "・復習" : ""}
                  </p>
                </article>
              );
            })
          )}
        </div>

        <h3 className="mt-6 font-black text-slate-950 dark:text-white">模擬試験履歴</h3>
        {extras.mockHistory.length === 0 ? (
          <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
            形式別演習の模擬試験を終えると、ここに履歴が残ります。
          </p>
        ) : (
          <ul className="mt-3 space-y-2">
            {[...extras.mockHistory].reverse().map((entry) => (
              <li key={entry.id} className="rounded-2xl bg-blue-50 p-3 leading-7 dark:bg-slate-800">
                {entry.title ? `${entry.title}・` : ""}
                {new Date(entry.takenAt).toLocaleString("ja-JP")}・
                {entry.subject === "all" ? "5教科" : subjectById[entry.subject].name}・{entry.correct}/
                {entry.total}問正解・使用時間{formatClock(entry.secondsUsed)}
                {entry.subjectBreakdown?.length
                  ? `・${entry.subjectBreakdown.map((item) => `${subjectById[item.subject].name}${item.correct}/${item.total}`).join("、")}`
                  : ""}
                {entry.weakUnits?.length ? `・復習単元：${entry.weakUnits.join("、")}` : ""}
              </li>
            ))}
          </ul>
        )}
      </Card>
    </div>
  );
}
