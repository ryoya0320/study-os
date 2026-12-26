import { PageHeader } from "../components/common";
import { AiConnectionPanel } from "../components/ai";
import type { StudyState } from "../types";

export function AI({ studyState }: { studyState: StudyState }) {
  return (
    <>
      <PageHeader
        eyebrow="Free Local Tutor"
        title="AI家庭教師"
        description="有料AI APIは使わず、端末内のルール、問題データ、学習記録で支援します。"
      />
      <AiConnectionPanel studyState={studyState} />
    </>
  );
}
