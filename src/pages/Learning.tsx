import { useEffect, useState } from "react";
import { PageHeader } from "../components/common";
import { QuizPanel, type LearningMode, type SubjectFilter } from "../components/learning";
import { FlashcardsPanel, FormatPractice, NotesPanel } from "../components/learning/extra";
import { LibraryPanel } from "../components/learning/library";
import { practiceFormatLabels, type PracticeFormat } from "../lib";
import type { Question, StudyState, SubjectId } from "../types";

const subjectIds: SubjectId[] = ["japanese", "math", "english", "science", "social"];
type LearningTab = "quiz" | "formats" | "cards" | "notes" | "library";

export function Learning({
  studyState,
  onAnswer,
  onCardReview,
  onNoteCreated,
  onLastLearning,
  params
}: {
  studyState: StudyState;
  onAnswer: (question: Question, isCorrect: boolean) => void;
  onCardReview: (cardId: string, reviews: number) => void;
  onNoteCreated: (noteId: string) => void;
  onLastLearning: (path: string, label: string) => void;
  params: URLSearchParams;
}) {
  const subjectParam = params.get("subject");
  const initialSubject: SubjectFilter = subjectIds.includes(subjectParam as SubjectId)
    ? (subjectParam as SubjectId)
    : "all";
  const initialMode: LearningMode =
    params.get("mode") === "review" ? "review" : params.get("mode") === "weak" ? "weak" : "normal";
  const tabParam = params.get("tab");
  const [tab, setTab] = useState<LearningTab>(
    tabParam === "formats" || tabParam === "cards" || tabParam === "notes" || tabParam === "library"
      ? tabParam
      : "quiz"
  );
  const [customQuestions, setCustomQuestions] = useState<Question[] | null>(null);
  const [mockSetId, setMockSetId] = useState<string | undefined>(params.get("set") ?? undefined);
  useEffect(() => {
    setMockSetId(params.get("set") ?? undefined);
  }, [params]);
  useEffect(() => {
    if (tabParam === "formats" || tabParam === "cards" || tabParam === "notes" || tabParam === "library") {
      setTab(tabParam);
    } else if (tabParam === null) {
      setTab("quiz");
    }
  }, [tabParam]);
  const formatParam = params.get("format") as PracticeFormat | null;
  const initialFormat: PracticeFormat =
    formatParam && formatParam in practiceFormatLabels ? formatParam : "short";

  const tabs: { id: LearningTab; label: string }[] = [
    { id: "quiz", label: "四択・復習" },
    { id: "formats", label: "形式別・模試" },
    { id: "cards", label: "暗記カード" },
    { id: "notes", label: "ノート" },
    { id: "library", label: "検索・セット・履歴" }
  ];

  return (
    <>
      <PageHeader
        eyebrow="Learning"
        title="学習"
        description="中3・高校・大学受験基礎の四択・復習・難易度別・弱点克服に加え、形式別演習、専用デッキ暗記カード、ノート、問題検索・セット・模試履歴が端末内で使えます。"
      />
      <div className="mb-4 flex gap-2 overflow-x-auto pb-1" role="tablist" aria-label="学習メニュー">
        {tabs.map((item) => (
          <button
            key={item.id}
            type="button"
            role="tab"
            aria-selected={tab === item.id}
            onClick={() => {
              setTab(item.id);
              onLastLearning(
                item.id === "quiz" ? "/learning" : `/learning?tab=${item.id}`,
                `${item.label}を続ける`
              );
            }}
            className={`shrink-0 rounded-full px-4 py-2.5 text-sm font-black transition ${
              tab === item.id
                ? "bg-brand-600 text-white"
                : "bg-white text-brand-700 ring-1 ring-blue-200 hover:bg-blue-50 dark:bg-slate-900 dark:text-blue-200 dark:ring-slate-700"
            }`}
          >
            {item.label}
          </button>
        ))}
      </div>

      {tab === "quiz" ? (
        <QuizPanel
          key={`${initialSubject}-${initialMode}-${customQuestions?.map((q) => q.id).join(",") ?? ""}`}
          studyState={studyState}
          onAnswer={onAnswer}
          initialSubject={initialSubject}
          initialMode={initialMode}
          customQuestions={customQuestions}
        />
      ) : null}
      {tab === "formats" ? (
        <FormatPractice
          key={`${initialFormat}-${mockSetId ?? ""}`}
          initialFormat={initialFormat}
          mockSetId={mockSetId}
          onAnswer={onAnswer}
          onSessionStart={(format) =>
            onLastLearning(
              `/learning?tab=formats&format=${format}`,
              `${practiceFormatLabels[format]}を続ける`
            )
          }
        />
      ) : null}
      {tab === "cards" ? (
        <FlashcardsPanel
          onReview={onCardReview}
          onSessionStart={() => onLastLearning("/learning?tab=cards", "暗記カードを続ける")}
        />
      ) : null}
      {tab === "notes" ? <NotesPanel onCreated={onNoteCreated} /> : null}
      {tab === "library" ? (
        <LibraryPanel
          onStartMock={(setId, label) => {
            setMockSetId(setId);
            setTab("formats");
            onLastLearning(`/learning?tab=formats&format=mock&set=${setId}`, label);
          }}
          onStartQuestions={(selected, label) => {
            setCustomQuestions(selected);
            setTab("quiz");
            onLastLearning("/learning?tab=library", label);
          }}
        />
      ) : null}
    </>
  );
}
