import type { Question, StudyState } from "../types";
import { questions } from "./questionAdapter";
import { reviewQuestions, subjectProgress, weakestSubject } from "./progress";
import { subjectById } from "./subjects";

export interface TutorResult {
  title: string;
  body: string[];
  relatedQuestions: Question[];
}

const topicGuides: { keywords: string[]; title: string; body: string[] }[] = [
  {
    keywords: ["熊谷商業", "熊商"],
    title: "熊谷商業高校は、進学も就職も狙える商業高校です",
    body: [
      "結論として、商業・情報・資格に少しでも興味があるなら、志望校に入れる価値はかなりあります。普通科だけでは取りにくい簿記や情報処理の資格を、高校の授業の中で目指せるのが強みです。",
      "総合ビジネス科で、1年生は普通科目と商業科目の基礎を学び、2年生以降は総合進学群・商業群・情報処理群に分かれます。大学進学、資格を活かした進学、就職のどれにも進める形です。",
      "向いているのは、パソコンや数字、商売・お金の仕組みに興味がある人、資格を取って進学や就職に活かしたい人、部活や行事にも積極的に参加したい人です。",
      "注意点は、普通科より商業科目と資格勉強の比重が大きいことです。大学の一般受験だけを最優先にしたい場合や、簿記・情報にまったく興味がない場合は、普通科と比べてから決めた方がいいです。",
      "決める前に、学校説明会で授業と校風を見て、通学時間、入りたい部活、2年生からの群、卒業後の進路を確認しましょう。入試基準や説明会日程は変わるので、最新情報は学校と埼玉県の公式ページで確認してください。"
    ]
  },
  {
    keywords: ["高校に行こう", "高校へ行こう", "志望校", "進路相談", "どの高校"],
    title: "高校選びは、卒業後に何をしたいかで比べましょう",
    body: [
      "まず、大学進学・専門学校・就職のどれを考えているか、得意科目と苦手科目、通学時間、入りたい部活を書き出しましょう。",
      "普通科は大学進学の選択肢を広く残しやすく、商業・工業などの専門学科は資格や専門技術を高校で学べます。どちらが上ではなく、卒業後に使いたい力で選ぶのが大事です。",
      "候補を2〜3校に絞り、説明会で授業・校風・通学・部活・進路実績を同じ項目で比べると決めやすくなります。",
      "学校名を入れて質問すると、端末内ガイドにある学校については特徴と注意点を整理します。入試日程や選抜基準は公式情報で最新版を確認してください。"
    ]
  },
  {
    keywords: ["因数分解"],
    title: "因数分解の考え方",
    body: [
      "まず共通因数でくくれないか確認します。",
      "x²＋(a＋b)x＋ab の形なら、和と積に合う2数を探して (x＋a)(x＋b) にします。",
      "x²－a² は (x＋a)(x－a) です。最後に展開して元に戻るか確かめましょう。"
    ]
  },
  {
    keywords: ["平方根", "√", "ルート"],
    title: "平方根の考え方",
    body: [
      "√の中を、平方数×残りの数に分けます。例：√50＝√(25×2)＝5√2。",
      "足し算・引き算は、√の中が同じもの同士だけまとめられます。",
      "分母に√があるときは、分母と分子に同じ√をかけて有理化します。"
    ]
  },
  {
    keywords: ["二次方程式"],
    title: "二次方程式の考え方",
    body: [
      "まず右辺を0にします。",
      "因数分解できる形なら、(x－a)(x－b)＝0 として x＝a、x＝b と求めます。",
      "因数分解が難しいときは平方完成や解の公式を使います。解は2つあることが多いので、符号の落とし忘れに注意しましょう。"
    ]
  },
  {
    keywords: ["現在完了", "have lived", "since", "for"],
    title: "現在完了の考え方",
    body: [
      "現在完了は have / has ＋過去分詞です。",
      "since の後には開始時点、for の後には期間が来ます。",
      "already は肯定文、yet は疑問文・否定文でよく使われます。"
    ]
  },
  {
    keywords: ["受動態", "受け身", "was built"],
    title: "受動態の考え方",
    body: [
      "受動態は be動詞＋過去分詞です。",
      "主語が動作を受ける側になっているか確認しましょう。",
      "過去の出来事なら was / were、現在の一般的な事実なら is / are を使います。"
    ]
  },
  {
    keywords: ["関係代名詞", "who", "which"],
    title: "関係代名詞の考え方",
    body: [
      "先行詞が人で主格なら who、物なら which が基本です。",
      "関係代名詞の後ろの文で、主語や目的語が欠けているかを確認しましょう。",
      "whose は所有を表します。"
    ]
  },
  {
    keywords: ["中和", "酸", "アルカリ", "ph"],
    title: "中和の考え方",
    body: [
      "酸性の水溶液にはH⁺、アルカリ性の水溶液にはOH⁻が多く含まれます。",
      "H⁺とOH⁻が結びつくと水ができ、残りのイオンから塩ができます。",
      "pH7が中性で、7より小さいと酸性、大きいとアルカリ性です。"
    ]
  },
  {
    keywords: ["憲法", "国民主権", "平和主義", "基本的人権"],
    title: "日本国憲法の三大原則",
    body: [
      "三大原則は国民主権、基本的人権の尊重、平和主義です。",
      "第9条は戦争放棄などを定め、平和主義を具体化しています。",
      "国会は立法、内閣は行政、裁判所は司法を担当します。"
    ]
  },
  {
    keywords: ["古文", "をかし", "あはれ", "けり"],
    title: "古文の読み方",
    body: [
      "まず主語と述語を探し、だれの動作・気持ちかを確認します。",
      "をかしは趣がある、あはれはしみじみした感動を表します。",
      "けりは過去や詠嘆、ずは打消しです。助動詞の意味を文脈に合わせて選びましょう。"
    ]
  }
];

function relatedQuestionsFor(input: string): Question[] {
  const normalized = input.toLowerCase();
  const tokens = normalized
    .split(/[\s、。・「」『』()（）?？!！]+/)
    .map((token) => token.trim())
    .filter((token) => token.length >= 2);

  return questions
    .map((question) => {
      const haystack = `${question.unit} ${question.prompt} ${question.explanation}`.toLowerCase();
      const score = tokens.reduce((sum, token) => sum + (haystack.includes(token) ? 1 : 0), 0);
      return { question, score };
    })
    .filter((item) => item.score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, 5)
    .map((item) => item.question);
}

function schoolConsultation(input: string): TutorResult | null {
  const match = input.match(/([^\s、。・「」『』()（）?？!！]{2,30}?(?:高等学校|高校))/);
  const asksAboutSchool =
    /行こう|行きたい|志望|進学|受験|どう思|どう？|どうですか|について|教えて|向いて|合って/.test(input);
  if (!match || !asksAboutSchool) return null;

  const schoolName = match[1].replace(/^(?:埼玉県立|県立|私立|国立)/, "");
  const typeGuides: { keywords: string[]; label: string; strengths: string; caution: string }[] = [
    {
      keywords: ["商業", "ビジネス"],
      label: "商業系",
      strengths: "簿記・情報処理・ビジネス系の資格や実務を学び、進学にも就職にも活かしやすい",
      caution: "普通科より商業科目と資格勉強の比重が大きい"
    },
    {
      keywords: ["工業", "技術", "工科"],
      label: "工業系",
      strengths: "機械・電気・建築・情報などの専門技術や資格を学び、就職や専門進学に活かしやすい",
      caution: "学科によって学ぶ内容が大きく違うため、希望する分野と合うか確認が必要"
    },
    {
      keywords: ["農業", "農芸", "園芸"],
      label: "農業系",
      strengths: "栽培・食品・環境などを実習中心に学び、専門進学や関連分野への就職に活かしやすい",
      caution: "実習や屋外活動が多い場合があるため、作業内容と通学条件の確認が必要"
    },
    {
      keywords: ["総合"],
      label: "総合学科系",
      strengths: "幅広い選択科目から進路に合わせて学び方を組み立てやすい",
      caution: "自由度が高い分、自分で科目選択と進路計画を考える力が必要"
    },
    {
      keywords: ["国際", "外国語"],
      label: "国際・外国語系",
      strengths: "語学や国際理解を重点的に学び、語学系進学や留学につなげやすい",
      caution: "英語以外の普通科目も必要で、留学費用や選抜方法は学校ごとに確認が必要"
    },
    {
      keywords: ["理数", "科学"],
      label: "理数系",
      strengths: "数学・理科を重点的に学び、理工系大学への進学につなげやすい",
      caution: "理数科目の進度や課題量が合うか確認が必要"
    },
    {
      keywords: ["芸術", "美術", "音楽"],
      label: "芸術系",
      strengths: "専門実技を継続して伸ばし、芸術系進学につなげやすい",
      caution: "実技試験や作品準備が必要な場合があり、普通科目との両立も必要"
    },
    {
      keywords: ["体育", "スポーツ"],
      label: "体育・スポーツ系",
      strengths: "競技やスポーツ科学を重点的に学び、体育系進学や競技継続につなげやすい",
      caution: "競技実績・実技・部活動の負担と、けがをした時の進路も確認が必要"
    },
    {
      keywords: ["福祉", "看護"],
      label: "福祉・看護系",
      strengths: "専門知識と実習を通じて、関連分野への進学や資格取得につなげやすい",
      caution: "実習先・資格取得までの年数・進学先を事前に確認が必要"
    }
  ];
  const typeGuide = typeGuides.find((item) =>
    item.keywords.some((keyword) => schoolName.includes(keyword))
  );

  return {
    title: `${schoolName}を選ぶ前に確認したいこと`,
    body: [
      typeGuide
        ? `${schoolName}は学校名から${typeGuide.label}の特色が考えられます。一般的には、${typeGuide.strengths}のが強みです。`
        : `${schoolName}の学科や校風は学校名だけでは断定できません。普通科か専門学科か、卒業後に大学・専門学校・就職のどれへ進む生徒が多いかを最初に確認しましょう。`,
      typeGuide
        ? `注意点は、${typeGuide.caution}ことです。興味が続く内容かどうかが大事です。`
        : "普通科なら大学進学の選択肢を広く残しやすく、専門学科なら資格や専門技術を高校で学べます。どちらが上ではなく、卒業後に使いたい力で比べましょう。",
      "候補として残すかは、通学時間、入りたい部活、授業の進度、説明会で感じた校風、卒業後の進路、学費や制服・教材費を、他の候補校と同じ項目で比べて決めましょう。",
      "偏差値、倍率、入試日程、選抜基準は年度で変わり、端末内ガイドだけでは断定しません。学校と都道府県・入試実施校の公式ページで最新情報を確認してください。",
      "次に、卒業後は大学・専門学校・就職のどれを考えているか、得意科目、通学時間、入りたい部活を教えてくれると、合うかどうかをさらに絞って整理できます。"
    ],
    relatedQuestions: []
  };
}

export function answerWithLocalTutor(input: string): TutorResult {
  const trimmed = input.trim();
  const isKumagayaCommercial = /熊谷商業|熊商/.test(trimmed);
  const schoolResult = isKumagayaCommercial ? null : schoolConsultation(trimmed);
  if (schoolResult) return schoolResult;

  const guide = topicGuides.find((item) =>
    item.keywords.some((keyword) => trimmed.toLowerCase().includes(keyword.toLowerCase()))
  );
  const relatedQuestions = relatedQuestionsFor(trimmed);

  if (guide) {
    return { title: guide.title, body: guide.body, relatedQuestions };
  }

  if (relatedQuestions.length) {
    return {
      title: "関連する問題と解説を見つけました",
      body: [
        "この家庭教師は外部AIではなく、端末内のルールと問題データで動いています。",
        "自由な文章へ万能に答えることはできませんが、下の関連問題を解くと近い内容を確認できます。",
        "単元名やキーワードを短く入れると、対応している解説ガイドを探しやすくなります。"
      ],
      relatedQuestions
    };
  }

  return {
    title: "この質問にはまだ対応していません",
    body: [
      "外部AI APIや有料サービスは使っていないため、知らない内容を推測して答えることはしません。",
      "「因数分解」「現在完了」「中和」のような単元名・キーワードで検索するか、学習画面で教科を選んでください。",
      "対応ガイドは今後、端末内で動くルールとして少しずつ増やします。"
    ],
    relatedQuestions: []
  };
}

export function hintForQuestion(question: Question): TutorResult {
  const unitHints: Record<string, string> = {
    "漢字の読み": "音読み・訓読みのどちらか、熟語全体の意味から考えましょう。",
    "漢字の書き": "同じ読みの漢字と意味の違いを比べましょう。",
    "文法": "文の中で、その語が何を説明しているかを確認しましょう。",
    "古文": "主語、助動詞、古語の意味を分けて考えましょう。",
    "因数分解": "共通因数、和と積、平方の差の順に確認しましょう。",
    "平方根": "√の中を平方数と残りの数に分けましょう。",
    "二次方程式": "右辺を0にして、因数分解できないか確認しましょう。",
    "関数": "xの値を代入し、符号と2乗を丁寧に計算しましょう。",
    "英単語": "品詞と、文の中で必要な意味を考えましょう。",
    "化学": "イオンの電気、電子の出入り、反応前後の物質を確認しましょう。",
    "運動とエネルギー": "公式の単位と、何が何に変わっているかを確認しましょう。",
    "地理": "位置、気候、産業、人口のどれを聞かれているか分けましょう。",
    "歴史": "年代の前後関係と、原因・結果を結びつけましょう。",
    "公民": "国会・内閣・裁判所など、担当する機関を分けましょう。"
  };

  return {
    title: `${subjectById[question.subject].name}・${question.unit}のヒント`,
    body: [
      unitHints[question.unit] ?? "問題文の条件を分け、選択肢を1つずつ消していきましょう。",
      "答えそのものはまだ出しません。まず自分の考えで1つ選んでから、解説で確認してください。"
    ],
    relatedQuestions: [question]
  };
}

export function analyzeWeakness(state: StudyState): TutorResult {
  const weakest = weakestSubject(state);
  const review = reviewQuestions(state);
  const progress = subjectProgress(state);
  const attempted = progress.reduce((sum, item) => sum + item.attempts, 0);

  if (!attempted) {
    return {
      title: "弱点分析には学習記録が必要です",
      body: [
        "まだ回答記録がないため、弱点を推測しません。",
        "まず今日の10問を解くと、教科ごとの正答率と復習待ちから分析できます。"
      ],
      relatedQuestions: []
    };
  }

  const body = [
    `これまでに${attempted}回回答し、復習待ちは${review.length}問です。`,
    weakest
      ? `3回以上解いた教科では、${subjectById[weakest.subject].name}の正答率が${weakest.accuracy}%で最も低くなっています。`
      : "教科ごとの回答数がまだ少ないため、弱点教科は確定していません。",
    review.length
      ? "新しい問題へ進む前に、間違い・復習を先に解くのがおすすめです。"
      : "復習待ちはないので、未挑戦の問題や苦手単元へ進めます。"
  ];

  return { title: "端末内の記録による弱点分析", body, relatedQuestions: review.slice(0, 5) };
}

export function makeLocalStudyPlan(state: StudyState): TutorResult {
  const weakest = weakestSubject(state);
  const review = reviewQuestions(state);
  const focus = weakest ? subjectById[weakest.subject].name : "5教科ミックス";

  return {
    title: "無料・端末内ルールによる7日間計画",
    body: [
      `1日目：復習待ち${review.length}問を優先し、残り時間で今日の10問を解く。`,
      `2日目：${focus}を10問解き、解説を読んで間違い理由を1行でメモする。`,
      "3日目：5教科ミックス10問と、前日の間違いを解き直す。",
      "4日目：正答率が低い単元を選び、同じ単元を集中して解く。",
      "5日目：タイマーで25分集中し、休憩後に復習問題を解く。",
      "6日目：5教科ミックス25問で、時間配分とケアレスミスを確認する。",
      "7日目：1週間の正答率と復習待ちを見直し、次週の重点教科を1つ決める。"
    ],
    relatedQuestions: review.slice(0, 5)
  };
}

export interface TemplateQuestion {
  prompt: string;
  choices: string[];
  correctAnswer: string;
  explanation: string;
}

export function generateTemplateQuestion(seed = Date.now()): TemplateQuestion {
  const a = 2 + (seed % 8);
  const b = 2 + (Math.floor(seed / 8) % 8);
  const sum = a + b;
  const product = a * b;
  const correct = `(x + ${a})(x + ${b})`;
  const choices = [
    correct,
    `(x + ${a - 1})(x + ${b + 1})`,
    `(x - ${a})(x - ${b})`,
    `(x + ${product})(x + 1)`
  ];

  return {
    prompt: `x² + ${sum}x + ${product} を因数分解すると？`,
    choices,
    correctAnswer: correct,
    explanation: `和が${sum}、積が${product}になる2数は${a}と${b}です。`
  };
}
