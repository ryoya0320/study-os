// @types/node を追加せず、静的監査テストで使う readFileSync だけを宣言する
declare module "node:fs" {
  export function readFileSync(path: string, encoding: "utf8"): string;
}
