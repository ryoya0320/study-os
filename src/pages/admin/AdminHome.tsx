import { PageHeader } from "../../components/common";
import { AdminGuardNotice } from "../../components/admin";

export function AdminHome() {
  return (
    <>
      <PageHeader
        eyebrow="Admin"
        title="管理画面"
        description="22メニューを用意し、サーバー側で管理ロールと権限を確認できた範囲だけ操作できます。"
      />
      <AdminGuardNotice />
    </>
  );
}
