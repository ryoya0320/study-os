import type { SubjectId } from "../types";

/** Study OS オリジナルの専用デッキ初期データ（自作・一般知識のみ）。 */
export type DeckId = "english-words" | "kanji" | "key-terms";

export interface DeckDefinition {
  id: DeckId;
  name: string;
  description: string;
  subject: SubjectId | "other";
}

export interface SeedDeckCard {
  id: string;
  deckId: DeckId;
  deckName: string;
  subject: SubjectId;
  unit: string;
  front: string;
  back: string;
  explanation: string;
  reading?: string;
}

export const deckDefinitions: DeckDefinition[] = [
  { id: "english-words", name: "英単語帳", description: "高校・大学受験基礎の重要英単語40枚", subject: "english" },
  { id: "kanji", name: "漢字帳", description: "評論・小論文で使う漢字語彙30枚", subject: "japanese" },
  { id: "key-terms", name: "重要用語集", description: "5教科の重要用語40枚", subject: "other" }
];

export const seedDeckCards: SeedDeckCard[] = [
  { id: "deck-english-01", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "achieve", back: "達成する", explanation: "目標などを成し遂げること。", reading: "/əˈtʃiːv/・動詞" },
  { id: "deck-english-02", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "consider", back: "よく考える、みなす", explanation: "consider A as B で「AをBとみなす」。", reading: "/kənˈsɪdər/・動詞" },
  { id: "deck-english-03", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "develop", back: "発達する、開発する", explanation: "develop skills で「技能を伸ばす」。", reading: "/dɪˈveləp/・動詞" },
  { id: "deck-english-04", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "environment", back: "環境", explanation: "自然環境・周囲の状況を表す。", reading: "/ɪnˈvaɪrənmənt/・名詞" },
  { id: "deck-english-05", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "increase", back: "増える、増やす", explanation: "反対語は decrease。", reading: "/ɪnˈkriːs/・動詞・名詞" },
  { id: "deck-english-06", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "necessary", back: "必要な", explanation: "It is necessary to do 〜 の形でよく使う。", reading: "/ˈnesəseri/・形容詞" },
  { id: "deck-english-07", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "provide", back: "提供する", explanation: "provide A with B / provide B for A。", reading: "/prəˈvaɪd/・動詞" },
  { id: "deck-english-08", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "require", back: "必要とする、要求する", explanation: "requirement は「要件」。", reading: "/rɪˈkwaɪər/・動詞" },
  { id: "deck-english-09", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "support", back: "支える、支持する", explanation: "supporter は「支持者」。", reading: "/səˈpɔːrt/・動詞・名詞" },
  { id: "deck-english-10", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "available", back: "利用できる", explanation: "available online で「オンラインで利用可能」。", reading: "/əˈveɪləbl/・形容詞" },
  { id: "deck-english-11", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "benefit", back: "利益、恩恵", explanation: "benefit from 〜 で「〜から利益を得る」。", reading: "/ˈbenɪfɪt/・名詞・動詞" },
  { id: "deck-english-12", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "challenge", back: "課題、挑戦", explanation: "challenging は「やりがいのある」。", reading: "/ˈtʃælɪndʒ/・名詞・動詞" },
  { id: "deck-english-13", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "community", back: "地域社会、共同体", explanation: "local community は「地域社会」。", reading: "/kəˈmjuːnəti/・名詞" },
  { id: "deck-english-14", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "decision", back: "決定", explanation: "make a decision で「決定する」。", reading: "/dɪˈsɪʒn/・名詞" },
  { id: "deck-english-15", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "experience", back: "経験", explanation: "experienced は「経験豊富な」。", reading: "/ɪkˈspɪriəns/・名詞・動詞" },
  { id: "deck-english-16", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "government", back: "政府", explanation: "govern（統治する）から派生。", reading: "/ˈɡʌvərnmənt/・名詞" },
  { id: "deck-english-17", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "analyze", back: "分析する", explanation: "analysis は名詞「分析」。", reading: "/ˈænəlaɪz/・動詞" },
  { id: "deck-english-18", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "approach", back: "方法、近づく", explanation: "approach to 〜 で「〜への取り組み方」。", reading: "/əˈproʊtʃ/・名詞・動詞" },
  { id: "deck-english-19", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "assume", back: "仮定する、思い込む", explanation: "assumption は「仮定」。", reading: "/əˈsuːm/・動詞" },
  { id: "deck-english-20", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "circumstance", back: "状況、事情", explanation: "under the circumstances で「その状況では」。", reading: "/ˈsɜːrkəmstæns/・名詞" },
  { id: "deck-english-21", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "consequence", back: "結果、影響", explanation: "as a consequence で「その結果」。", reading: "/ˈkɑːnsəkwens/・名詞" },
  { id: "deck-english-22", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "contribute", back: "貢献する", explanation: "contribute to 〜 で「〜に貢献する」。", reading: "/kənˈtrɪbjuːt/・動詞" },
  { id: "deck-english-23", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "demonstrate", back: "示す、実演する", explanation: "demonstration は「実演・デモ」。", reading: "/ˈdemənstreɪt/・動詞" },
  { id: "deck-english-24", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "determine", back: "決定する、突き止める", explanation: "determined は「決意した」。", reading: "/dɪˈtɜːrmɪn/・動詞" },
  { id: "deck-english-25", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "distinguish", back: "区別する", explanation: "distinguish A from B。", reading: "/dɪˈstɪŋɡwɪʃ/・動詞" },
  { id: "deck-english-26", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "establish", back: "設立する、確立する", explanation: "established は「確立した」。", reading: "/ɪˈstæblɪʃ/・動詞" },
  { id: "deck-english-27", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "evidence", back: "証拠", explanation: "evidence for 〜 で「〜の証拠」。", reading: "/ˈevɪdəns/・名詞" },
  { id: "deck-english-28", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "feature", back: "特徴", explanation: "a key feature は「主な特徴」。", reading: "/ˈfiːtʃər/・名詞・動詞" },
  { id: "deck-english-29", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "indicate", back: "示す", explanation: "indication は「兆候・表示」。", reading: "/ˈɪndɪkeɪt/・動詞" },
  { id: "deck-english-30", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "influence", back: "影響", explanation: "have an influence on 〜。", reading: "/ˈɪnfluəns/・名詞・動詞" },
  { id: "deck-english-31", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "maintain", back: "維持する", explanation: "maintain health で「健康を維持する」。", reading: "/meɪnˈteɪn/・動詞" },
  { id: "deck-english-32", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "occur", back: "起こる", explanation: "It occurred to me that 〜 で「〜と思いついた」。", reading: "/əˈkɜːr/・動詞" },
  { id: "deck-english-33", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "particular", back: "特定の、特別な", explanation: "in particular で「特に」。", reading: "/pərˈtɪkjələr/・形容詞" },
  { id: "deck-english-34", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "potential", back: "可能性、潜在的な", explanation: "potential energy は「位置エネルギー」。", reading: "/pəˈtenʃl/・名詞・形容詞" },
  { id: "deck-english-35", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "previous", back: "前の、以前の", explanation: "previously は「以前に」。", reading: "/ˈpriːviəs/・形容詞" },
  { id: "deck-english-36", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "recognize", back: "認める、認識する", explanation: "recognition は「認識」。", reading: "/ˈrekəɡnaɪz/・動詞" },
  { id: "deck-english-37", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "represent", back: "表す、代表する", explanation: "representative は「代表者」。", reading: "/ˌreprɪˈzent/・動詞" },
  { id: "deck-english-38", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "significant", back: "重要な", explanation: "significantly は「大幅に」。", reading: "/sɪɡˈnɪfɪkənt/・形容詞" },
  { id: "deck-english-39", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "structure", back: "構造", explanation: "sentence structure は「文の構造」。", reading: "/ˈstrʌktʃər/・名詞" },
  { id: "deck-english-40", deckId: "english-words", deckName: "英単語帳", subject: "english", unit: "高校英語・語彙", front: "suggest", back: "提案する、示唆する", explanation: "suggest doing / suggest that 〜。", reading: "/səɡˈdʒest/・動詞" },
  { id: "deck-kanji-01", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "概念", back: "物事の意味内容をまとめた考え", explanation: "「自由の概念」のように使う。", reading: "がいねん" },
  { id: "deck-kanji-02", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "抽象", back: "具体的なものから性質を取り出すこと", explanation: "反対語は「具体」。", reading: "ちゅうしょう" },
  { id: "deck-kanji-03", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "具体", back: "実際に形や内容がはっきりしていること", explanation: "具体例を挙げると分かりやすい。", reading: "ぐたい" },
  { id: "deck-kanji-04", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "論理", back: "考えの筋道", explanation: "論理的に説明する。", reading: "ろんり" },
  { id: "deck-kanji-05", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "根拠", back: "主張のよりどころ", explanation: "根拠を示して主張する。", reading: "こんきょ" },
  { id: "deck-kanji-06", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "矛盾", back: "つじつまが合わないこと", explanation: "前後の説明が矛盾する。", reading: "むじゅん" },
  { id: "deck-kanji-07", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "普遍", back: "すべてに当てはまること", explanation: "普遍的な価値。", reading: "ふへん" },
  { id: "deck-kanji-08", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "秩序", back: "物事の順序や決まりが整っている状態", explanation: "社会の秩序を守る。", reading: "ちつじょ" },
  { id: "deck-kanji-09", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "規範", back: "行動の基準となる決まり", explanation: "社会規範。", reading: "きはん" },
  { id: "deck-kanji-10", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "倫理", back: "人として守るべき道徳", explanation: "倫理的な問題。", reading: "りんり" },
  { id: "deck-kanji-11", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "妥協", back: "互いに譲り合って決めること", explanation: "妥協案を示す。", reading: "だきょう" },
  { id: "deck-kanji-12", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "慎重", back: "注意深く軽々しくしないこと", explanation: "慎重に判断する。", reading: "しんちょう" },
  { id: "deck-kanji-13", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "迅速", back: "すばやいこと", explanation: "迅速に対応する。", reading: "じんそく" },
  { id: "deck-kanji-14", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "正確", back: "間違いがなく正しいこと", explanation: "正確な情報を伝える。", reading: "せいかく" },
  { id: "deck-kanji-15", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "複雑", back: "入り組んでいて分かりにくいこと", explanation: "複雑な仕組み。", reading: "ふくざつ" },
  { id: "deck-kanji-16", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "単純", back: "込み入っていないこと", explanation: "単純な理由。", reading: "たんじゅん" },
  { id: "deck-kanji-17", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "影響", back: "他のものに作用して変化を与えること", explanation: "大きな影響を受ける。", reading: "えいきょう" },
  { id: "deck-kanji-18", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "結果", back: "物事の終わりに現れる状態", explanation: "原因と結果。", reading: "けっか" },
  { id: "deck-kanji-19", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "原因", back: "物事が起こるもと", explanation: "原因を調べる。", reading: "げんいん" },
  { id: "deck-kanji-20", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "目的", back: "目指す事柄", explanation: "目的を達成する。", reading: "もくてき" },
  { id: "deck-kanji-21", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "手段", back: "目的を果たすための方法", explanation: "目的と手段を区別する。", reading: "しゅだん" },
  { id: "deck-kanji-22", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "条件", back: "物事が成り立つための決まり", explanation: "条件を満たす。", reading: "じょうけん" },
  { id: "deck-kanji-23", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "比較", back: "二つ以上を比べること", explanation: "比較して考える。", reading: "ひかく" },
  { id: "deck-kanji-24", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "対照", back: "違いが目立つように比べること", explanation: "対照的な意見。", reading: "たいしょう" },
  { id: "deck-kanji-25", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "象徴", back: "あるものを代表して表すもの", explanation: "平和の象徴。", reading: "しょうちょう" },
  { id: "deck-kanji-26", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "表現", back: "考えや気持ちを表すこと", explanation: "言葉で表現する。", reading: "ひょうげん" },
  { id: "deck-kanji-27", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "解釈", back: "意味を読み取って説明すること", explanation: "文章を解釈する。", reading: "かいしゃく" },
  { id: "deck-kanji-28", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "評価", back: "価値を判断すること", explanation: "正しく評価する。", reading: "ひょうか" },
  { id: "deck-kanji-29", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "批判", back: "物事の良し悪しを検討して述べること", explanation: "批判的に読む。", reading: "ひはん" },
  { id: "deck-kanji-30", deckId: "kanji", deckName: "漢字帳", subject: "japanese", unit: "漢字・語彙", front: "創造", back: "新しいものを作り出すこと", explanation: "創造的な発想。", reading: "そうぞう" },
  { id: "deck-term-01", deckId: "key-terms", deckName: "重要用語集", subject: "math", unit: "高校数学・二次関数", front: "二次関数", back: "y=ax²+bx+c（a≠0）の形の関数", explanation: "グラフは放物線になる。" },
  { id: "deck-term-02", deckId: "key-terms", deckName: "重要用語集", subject: "math", unit: "高校数学・二次方程式", front: "判別式", back: "二次方程式の解の個数を調べる D=b²-4ac", explanation: "D>0で異なる2解、D=0で重解、D<0で実数解なし。" },
  { id: "deck-term-03", deckId: "key-terms", deckName: "重要用語集", subject: "math", unit: "高校数学・場合の数と確率", front: "確率", back: "ある事象が起こる割合", explanation: "起こりうる場合に対する割合で表す。" },
  { id: "deck-term-04", deckId: "key-terms", deckName: "重要用語集", subject: "math", unit: "高校数学・データの分析", front: "平均値", back: "データの合計を個数で割った値", explanation: "外れ値の影響を受けやすい。" },
  { id: "deck-term-05", deckId: "key-terms", deckName: "重要用語集", subject: "math", unit: "高校数学・データの分析", front: "中央値", back: "データを小さい順に並べた中央の値", explanation: "個数が偶数のときは中央2つの平均。" },
  { id: "deck-term-06", deckId: "key-terms", deckName: "重要用語集", subject: "english", unit: "高校英語・関係詞", front: "関係詞", back: "名詞を後ろから修飾する節を作る語", explanation: "who, which, that, whose など。" },
  { id: "deck-term-07", deckId: "key-terms", deckName: "重要用語集", subject: "english", unit: "高校英語・仮定法", front: "仮定法", back: "事実に反する仮定や願望を表す表現", explanation: "If I were you, ... など。" },
  { id: "deck-term-08", deckId: "key-terms", deckName: "重要用語集", subject: "english", unit: "高校英語・受動態", front: "受動態", back: "主語が動作を受ける文の形", explanation: "be動詞＋過去分詞で作る。" },
  { id: "deck-term-09", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・生物", front: "光合成", back: "光エネルギーで二酸化炭素と水から有機物を作る働き", explanation: "葉緑体で行われ、酸素が発生する。" },
  { id: "deck-term-10", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・生物", front: "呼吸", back: "有機物を分解してエネルギーを得る働き", explanation: "主にミトコンドリアで行われる。" },
  { id: "deck-term-11", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・生物", front: "DNA", back: "遺伝情報を担う二重らせん状の物質", explanation: "塩基はA・T・G・C。" },
  { id: "deck-term-12", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・生物", front: "遺伝子", back: "遺伝情報を決めるDNAの部分", explanation: "タンパク質の設計図を含む。" },
  { id: "deck-term-13", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・化学", front: "原子", back: "物質を作る基本的な粒子", explanation: "陽子・中性子・電子からなる。" },
  { id: "deck-term-14", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・化学", front: "分子", back: "原子が結びついてできた粒子", explanation: "水分子はH₂O。" },
  { id: "deck-term-15", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・化学", front: "イオン", back: "電気を帯びた原子や原子団", explanation: "陽イオンと陰イオンがある。" },
  { id: "deck-term-16", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・化学", front: "酸", back: "水溶液中で水素イオンを出す物質", explanation: "pHが7より小さい。" },
  { id: "deck-term-17", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・化学", front: "アルカリ", back: "水に溶けて塩基性を示す物質", explanation: "pHが7より大きい。" },
  { id: "deck-term-18", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・物理", front: "力", back: "物体の運動や形を変える作用", explanation: "単位はニュートン（N）。" },
  { id: "deck-term-19", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・物理", front: "速度", back: "向きと大きさを持つ速さ", explanation: "変位を時間で割る。" },
  { id: "deck-term-20", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・物理", front: "加速度", back: "単位時間あたりの速度の変化", explanation: "単位はm/s²。" },
  { id: "deck-term-21", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・物理", front: "電流", back: "電荷の流れ", explanation: "単位はアンペア（A）。" },
  { id: "deck-term-22", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・物理", front: "電圧", back: "電流を流そうとする働きの大きさ", explanation: "単位はボルト（V）。" },
  { id: "deck-term-23", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・地学", front: "プレート", back: "地球表面を覆う岩盤の板", explanation: "プレートの動きで地震や火山が起こる。" },
  { id: "deck-term-24", deckId: "key-terms", deckName: "重要用語集", subject: "science", unit: "高校理科・地学", front: "地震波", back: "地震の揺れを伝える波", explanation: "P波とS波がある。" },
  { id: "deck-term-25", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校地理", front: "気候", back: "ある地域の長期間の平均的な大気の状態", explanation: "天気は短期間の状態。" },
  { id: "deck-term-26", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校地理", front: "モンスーン", back: "季節によって向きが変わる風", explanation: "日本では夏に南東、冬に北西の風。" },
  { id: "deck-term-27", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校公民", front: "民主主義", back: "国民が政治の主体となる考え方", explanation: "国民主権が基本。" },
  { id: "deck-term-28", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校公民", front: "憲法", back: "国の最高法規", explanation: "法律は憲法に反してはならない。" },
  { id: "deck-term-29", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校公民・経済", front: "需要", back: "買いたいと思う量", explanation: "価格が下がると需要は増えやすい。" },
  { id: "deck-term-30", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校公民・経済", front: "供給", back: "売りたいと思う量", explanation: "価格が上がると供給は増えやすい。" },
  { id: "deck-term-31", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校公民・経済", front: "インフレーション", back: "物価が持続的に上がること", explanation: "お金の価値が下がる。" },
  { id: "deck-term-32", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校歴史", front: "明治維新", back: "1868年頃の近代国家への変革", explanation: "廃藩置県や殖産興業が進んだ。" },
  { id: "deck-term-33", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校歴史", front: "産業革命", back: "機械生産が広がった大きな変化", explanation: "18世紀後半のイギリスから始まった。" },
  { id: "deck-term-34", deckId: "key-terms", deckName: "重要用語集", subject: "social", unit: "高校歴史", front: "冷戦", back: "直接戦争せず対立した米ソの状態", explanation: "第二次世界大戦後に続いた。" },
  { id: "deck-term-35", deckId: "key-terms", deckName: "重要用語集", subject: "japanese", unit: "大学受験基礎・現代文", front: "要約", back: "文章の要点を短くまとめること", explanation: "主張と根拠を中心にまとめる。" },
  { id: "deck-term-36", deckId: "key-terms", deckName: "重要用語集", subject: "japanese", unit: "大学受験基礎・現代文", front: "主張", back: "筆者が最も伝えたい考え", explanation: "根拠とセットで読み取る。" },
  { id: "deck-term-37", deckId: "key-terms", deckName: "重要用語集", subject: "japanese", unit: "大学受験基礎・現代文", front: "比喩", back: "たとえを使って表す表現", explanation: "直喩と隠喩がある。" },
  { id: "deck-term-38", deckId: "key-terms", deckName: "重要用語集", subject: "japanese", unit: "大学受験基礎・現代文", front: "接続詞", back: "文や語句をつなぐ語", explanation: "しかし、したがって、例えばなど。" },
  { id: "deck-term-39", deckId: "key-terms", deckName: "重要用語集", subject: "japanese", unit: "大学受験基礎・現代文", front: "敬語", back: "相手や話題の人への敬意を表す言葉", explanation: "尊敬語・謙譲語・丁寧語がある。" },
  { id: "deck-term-40", deckId: "key-terms", deckName: "重要用語集", subject: "math", unit: "大学受験基礎・微分", front: "微分", back: "関数の変化の割合を求めること", explanation: "接線の傾きを表す。" },
];
