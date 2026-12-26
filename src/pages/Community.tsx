import { PageHeader } from "../components/common";
import { CommunityConnectionPanel } from "../components/community";

export function Community() {
  return (
    <>
      <PageHeader
        eyebrow="Community"
        title="コミュニティ"
        description="友達、非公開グループ、学習ルーム、任意参加ランキング、通知を、認証・RLS・通報・ブロック前提で接続します。"
      />
      <CommunityConnectionPanel />
    </>
  );
}
