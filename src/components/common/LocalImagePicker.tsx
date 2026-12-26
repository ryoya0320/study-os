import { useState } from "react";
import { readLocalImagePreview, type LocalImagePreview } from "../../services/connected";
import { Button } from "./ui";

export function LocalImagePicker({
  label,
  value,
  onChange
}: {
  label: string;
  value?: string;
  onChange: (dataUrl: string | undefined, preview?: LocalImagePreview) => void;
}) {
  const [message, setMessage] = useState("");
  const [meta, setMeta] = useState("");

  const pick = async (file: File | undefined) => {
    if (!file) return;
    setMessage("");
    try {
      const preview = await readLocalImagePreview(file);
      setMeta(`${preview.name}・${preview.width}×${preview.height}・${Math.ceil(preview.size / 1024)}KB`);
      onChange(preview.dataUrl, preview);
      setMessage("端末内プレビューを表示しています。外部へ送信していません。クラウド保存はStorage設定待ちです。");
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "画像を読み込めませんでした。");
    }
  };

  return (
    <div className="rounded-3xl bg-blue-50 p-4 dark:bg-slate-800">
      <p className="font-black">{label}</p>
      <p className="mt-1 text-sm leading-6 text-slate-500 dark:text-slate-400">
        JPEG・PNG・WebP・GIF、2MB以内、4096px以内。個人写真は外部送信しません。
      </p>
      {value ? <img src={value} alt={`${label}の端末内プレビュー`} className="mt-3 max-h-64 w-full rounded-2xl object-contain bg-white dark:bg-slate-950" /> : null}
      {meta ? <p className="mt-2 break-all text-sm text-slate-500">{meta}</p> : null}
      <div className="mt-3 flex flex-wrap items-center gap-2">
        <label className="inline-flex min-h-11 cursor-pointer items-center rounded-2xl bg-brand-600 px-4 py-2.5 text-sm font-bold text-white">
          画像を選ぶ
          <input type="file" accept="image/jpeg,image/png,image/webp,image/gif" className="sr-only" onChange={(e) => void pick(e.target.files?.[0])} />
        </label>
        {value ? <Button variant="secondary" onClick={() => { onChange(undefined); setMeta(""); setMessage("画像プレビューを外しました。"); }}>外す</Button> : null}
      </div>
      {message ? <p className="mt-2 text-sm font-semibold leading-6 text-slate-600 dark:text-slate-300">{message}</p> : null}
    </div>
  );
}
