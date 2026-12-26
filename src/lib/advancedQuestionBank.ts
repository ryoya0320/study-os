import type { Question } from "../types";

/**
 * Study OS オリジナル教材（高校・大学受験基礎）。
 * 既存 Question 型の source に "study-os-original" が追加されれば、そのまま Question[] として扱えます。
 * それまでは型を壊さないよう AdvancedQuestion として公開します。
 */
export type AdvancedQuestion = Omit<Question, "source"> & {
  source: "study-os-original";
};

export const advancedQuestions: AdvancedQuestion[] = [
  {
    id: "hs-math-01", subject: "math", unit: "高校数学・二次関数", difficulty: "easy",
    prompt: "y=(x-2)²+3 の頂点はどれ？",
    choices: ["(2, 3)", "(−2, 3)", "(2, −3)", "(−2, −3)"],
    correctAnswer: "(2, 3)",
    explanation: "y=(x-p)²+q の頂点は (p, q) です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-02", subject: "math", unit: "高校数学・数と式", difficulty: "easy",
    prompt: "(x+3)(x-5) を展開したものはどれ？",
    choices: ["x²+2x-15", "x²-2x-15", "x²-2x+15", "x²+8x-15"],
    correctAnswer: "x²-2x-15",
    explanation: "x²-5x+3x-15=x²-2x-15 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-03", subject: "math", unit: "高校数学・集合と命題", difficulty: "easy",
    prompt: "A={1,2,3}、B={2,3,4} のとき A∩B はどれ？",
    choices: ["{1, 4}", "{1, 2, 3, 4}", "{2, 3}", "{2}"],
    correctAnswer: "{2, 3}",
    explanation: "共通部分は両方に含まれる 2 と 3 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-04", subject: "math", unit: "高校数学・三角比", difficulty: "easy",
    prompt: "sin 30° の値はどれ？",
    choices: ["√3/2", "1/√2", "√3", "1/2"],
    correctAnswer: "1/2",
    explanation: "30°-60°-90° の直角三角形から sin30°=1/2 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-05", subject: "math", unit: "高校数学・データの分析", difficulty: "easy",
    prompt: "2, 4, 6, 8 の平均値はどれ？",
    choices: ["5", "4", "6", "20"],
    correctAnswer: "5",
    explanation: "(2+4+6+8)÷4=5 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-06", subject: "math", unit: "高校数学・場合の数と確率", difficulty: "easy",
    prompt: "硬貨を2回投げて、2回とも表が出る確率はどれ？",
    choices: ["1/2", "1/4", "1/3", "3/4"],
    correctAnswer: "1/4",
    explanation: "(1/2)×(1/2)=1/4 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-07", subject: "math", unit: "高校数学・図形の性質", difficulty: "easy",
    prompt: "三角形の内角の和はどれ？",
    choices: ["90°", "270°", "180°", "360°"],
    correctAnswer: "180°",
    explanation: "三角形の内角の和は180°です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-08", subject: "math", unit: "高校数学・整数の性質", difficulty: "easy",
    prompt: "84と60の最大公約数はどれ？",
    choices: ["6", "20", "420", "12"],
    correctAnswer: "12",
    explanation: "84=12×7、60=12×5 で、最大公約数は12です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-09", subject: "math", unit: "高校数学・二次関数", difficulty: "standard",
    prompt: "y=x²-6x+5 の最小値はどれ？",
    choices: ["-4", "-5", "3", "5"],
    correctAnswer: "-4",
    explanation: "y=(x-3)²-4 なので、x=3 で最小値 -4 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-10", subject: "math", unit: "高校数学・二次方程式", difficulty: "standard",
    prompt: "x²-5x+6=0 の解はどれ？",
    choices: ["x=-2, -3", "x=2, 3", "x=1, 6", "x=-1, -6"],
    correctAnswer: "x=2, 3",
    explanation: "(x-2)(x-3)=0 より x=2, 3 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-11", subject: "math", unit: "高校数学・三角比", difficulty: "standard",
    prompt: "cos 120° の値はどれ？",
    choices: ["1/2", "-√3/2", "-1/2", "√3/2"],
    correctAnswer: "-1/2",
    explanation: "cos120°=-cos60°=-1/2 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-12", subject: "math", unit: "高校数学・場合の数と確率", difficulty: "standard",
    prompt: "1から10までの整数から1つ選ぶとき、3の倍数である確率はどれ？",
    choices: ["1/3", "2/5", "7/10", "3/10"],
    correctAnswer: "3/10",
    explanation: "3の倍数は3,6,9の3個なので 3/10 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-13", subject: "math", unit: "高校数学・データの分析", difficulty: "standard",
    prompt: "あるデータの分散が9のとき、標準偏差はどれ？",
    choices: ["3", "81", "4.5", "9"],
    correctAnswer: "3",
    explanation: "標準偏差は分散の正の平方根なので √9=3 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-14", subject: "math", unit: "高校数学・数列", difficulty: "standard",
    prompt: "初項2、公差3の等差数列の第10項はどれ？",
    choices: ["26", "29", "30", "32"],
    correctAnswer: "29",
    explanation: "2+(10-1)×3=29 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-15", subject: "math", unit: "高校数学・指数関数", difficulty: "standard",
    prompt: "2³×2⁴ の値はどれ？",
    choices: ["64", "2¹²", "128", "14"],
    correctAnswer: "128",
    explanation: "2³×2⁴=2⁷=128 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-16", subject: "math", unit: "高校数学・対数関数", difficulty: "standard",
    prompt: "log₂32 の値はどれ？",
    choices: ["4", "6", "16", "5"],
    correctAnswer: "5",
    explanation: "2⁵=32 なので log₂32=5 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-17", subject: "math", unit: "高校数学・二次不等式", difficulty: "hard",
    prompt: "x²-4x-5<0 の解はどれ？",
    choices: ["-1<x<5", "x<-1, 5<x", "-5<x<1", "1<x<5"],
    correctAnswer: "-1<x<5",
    explanation: "(x+1)(x-5)<0 より -1<x<5 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-18", subject: "math", unit: "高校数学・三角比", difficulty: "hard",
    prompt: "θが鋭角で sinθ=3/5 のとき cosθ はどれ？",
    choices: ["3/4", "4/5", "5/4", "-4/5"],
    correctAnswer: "4/5",
    explanation: "sin²θ+cos²θ=1 と cosθ>0 から cosθ=4/5 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-19", subject: "math", unit: "高校数学・場合の数と確率", difficulty: "hard",
    prompt: "大小2つのさいころを投げて、目の和が7になる確率はどれ？",
    choices: ["1/12", "5/36", "1/6", "7/36"],
    correctAnswer: "1/6",
    explanation: "和が7になる組合せは6通り、全36通りなので 6/36=1/6 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-20", subject: "math", unit: "高校数学・場合の数と確率", difficulty: "hard",
    prompt: "5人が横一列に並ぶ並び方は何通り？",
    choices: ["25通り", "60通り", "3125通り", "120通り"],
    correctAnswer: "120通り",
    explanation: "5!=5×4×3×2×1=120通りです。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-21", subject: "math", unit: "高校数学・数列", difficulty: "hard",
    prompt: "1+2+4+8+16+32+64 の値はどれ？",
    choices: ["127", "128", "126", "255"],
    correctAnswer: "127",
    explanation: "初項1、公比2、7項の等比数列の和は 2⁷-1=127 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-22", subject: "math", unit: "高校数学・図形と計量", difficulty: "hard",
    prompt: "三角形で A=30°、対辺 a=5 のとき外接円の半径 R はどれ？",
    choices: ["2.5", "5", "10", "5√3"],
    correctAnswer: "5",
    explanation: "正弦定理 a=2RsinA より 5=2R×(1/2)、R=5 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-23", subject: "math", unit: "高校数学・整数の性質", difficulty: "hard",
    prompt: "3⁴ を5で割った余りはどれ？",
    choices: ["2", "3", "1", "4"],
    correctAnswer: "1",
    explanation: "3⁴=81=5×16+1 なので余りは1です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-math-24", subject: "math", unit: "高校数学・関数", difficulty: "hard",
    prompt: "f(x)=2x-1 のとき f(f(3)) はどれ？",
    choices: ["5", "11", "7", "9"],
    correctAnswer: "9",
    explanation: "f(3)=5、f(5)=9 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-01", subject: "english", unit: "高校英語・関係詞", difficulty: "easy",
    prompt: "The girl ___ is singing is my sister. 空所に入るのはどれ？",
    choices: ["who", "which", "whom", "whose"],
    correctAnswer: "who",
    explanation: "先行詞が人で主格なので who を使います。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-02", subject: "english", unit: "高校英語・受動態", difficulty: "easy",
    prompt: "This book was ___ by a famous writer.",
    choices: ["wrote", "written", "write", "writing"],
    correctAnswer: "written",
    explanation: "受動態は be動詞＋過去分詞 written です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-03", subject: "english", unit: "高校英語・比較", difficulty: "easy",
    prompt: "He is taller ___ his brother.",
    choices: ["then", "to", "than", "as"],
    correctAnswer: "than",
    explanation: "比較級 taller の後ろは than です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-04", subject: "english", unit: "高校英語・不定詞", difficulty: "easy",
    prompt: "I want ___ abroad someday.",
    choices: ["studying to", "study to", "to studying", "to study"],
    correctAnswer: "to study",
    explanation: "want to do で「〜したい」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-05", subject: "english", unit: "高校英語・時制", difficulty: "easy",
    prompt: "I ___ here since 2020.",
    choices: ["have lived", "live yesterday", "am live", "lives"],
    correctAnswer: "have lived",
    explanation: "since 2020 と続く状態は現在完了 have lived です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-06", subject: "english", unit: "高校英語・助動詞", difficulty: "easy",
    prompt: "You ___ wear a seat belt in a car.",
    choices: ["must to", "must", "are must", "musts"],
    correctAnswer: "must",
    explanation: "義務を表す助動詞 must の後ろは原形です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-07", subject: "english", unit: "高校英語・語彙", difficulty: "easy",
    prompt: "increase の反対の意味はどれ？",
    choices: ["improve", "include", "decrease", "invite"],
    correctAnswer: "decrease",
    explanation: "increase（増える）の反対は decrease（減る）です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-08", subject: "english", unit: "高校英語・接続詞", difficulty: "easy",
    prompt: "___ it was raining, we went out.",
    choices: ["Because of", "Despite of", "Unless of", "Although"],
    correctAnswer: "Although",
    explanation: "Although＋文で「〜だけれども」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-09", subject: "english", unit: "高校英語・関係詞", difficulty: "standard",
    prompt: "The house ___ roof is red is mine.",
    choices: ["whose", "who", "which of", "what"],
    correctAnswer: "whose",
    explanation: "所有を表す関係詞は whose です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-10", subject: "english", unit: "高校英語・仮定法", difficulty: "standard",
    prompt: "If I ___ you, I would apologize.",
    choices: ["am", "were", "will be", "have been"],
    correctAnswer: "were",
    explanation: "現在の事実に反する仮定法過去では were を使います。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-11", subject: "english", unit: "高校英語・動名詞", difficulty: "standard",
    prompt: "I enjoy ___ tennis on Sundays.",
    choices: ["to play to", "play to", "playing", "played to"],
    correctAnswer: "playing",
    explanation: "enjoy の目的語は動名詞 playing です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-12", subject: "english", unit: "高校英語・分詞", difficulty: "standard",
    prompt: "The man ___ over there is our teacher.",
    choices: ["stands to", "stood to", "stand to", "standing"],
    correctAnswer: "standing",
    explanation: "現在分詞 standing が man を後ろから修飾します。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-13", subject: "english", unit: "高校英語・比較", difficulty: "standard",
    prompt: "She is not as tall ___ her sister.",
    choices: ["as", "than", "to", "from"],
    correctAnswer: "as",
    explanation: "not as ... as で「〜ほど…ない」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-14", subject: "english", unit: "高校英語・話法", difficulty: "standard",
    prompt: "He said, \"I am busy.\" の間接話法はどれ？",
    choices: ["He said that he is busy yesterday.", "He said that he was busy.", "He said that I am busy.", "He said that he will busy."],
    correctAnswer: "He said that he was busy.",
    explanation: "伝達動詞が過去なので am は was に、I は he になります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-15", subject: "english", unit: "高校英語・語彙", difficulty: "standard",
    prompt: "inevitable の意味に最も近いのはどれ？",
    choices: ["invisible", "unnecessary", "unavoidable", "impossible to see"],
    correctAnswer: "unavoidable",
    explanation: "inevitable は「避けられない」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-16", subject: "english", unit: "高校英語・前置詞", difficulty: "standard",
    prompt: "I am interested ___ history.",
    choices: ["at", "on", "for", "in"],
    correctAnswer: "in",
    explanation: "be interested in 〜で「〜に興味がある」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-17", subject: "english", unit: "高校英語・仮定法", difficulty: "hard",
    prompt: "If I had known that, I ___ you.",
    choices: ["would have helped", "will help yesterday", "would helps", "helped to"],
    correctAnswer: "would have helped",
    explanation: "過去の事実に反する仮定法過去完了です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-18", subject: "english", unit: "高校英語・関係詞", difficulty: "hard",
    prompt: "___ he said is true.",
    choices: ["That of", "What", "Which thing", "Whose"],
    correctAnswer: "What",
    explanation: "What は「〜すること・もの」という名詞節を作ります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-19", subject: "english", unit: "高校英語・倒置", difficulty: "hard",
    prompt: "Never ___ such a beautiful view.",
    choices: ["I have seen never", "seen I have", "have I seen", "I seen have"],
    correctAnswer: "have I seen",
    explanation: "否定語 Never が文頭に来ると助動詞が主語の前に出ます。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-20", subject: "english", unit: "高校英語・使役", difficulty: "hard",
    prompt: "I had my hair ___ yesterday.",
    choices: ["cutting to", "to cut me", "cuts", "cut"],
    correctAnswer: "cut",
    explanation: "have＋目的語＋過去分詞で「〜してもらう」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-21", subject: "english", unit: "高校英語・強調構文", difficulty: "hard",
    prompt: "It was yesterday ___ I met her.",
    choices: ["that", "what", "which of", "whose"],
    correctAnswer: "that",
    explanation: "It is ... that ... の強調構文です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-22", subject: "english", unit: "高校英語・語彙", difficulty: "hard",
    prompt: "ambiguous の意味に最も近いのはどれ？",
    choices: ["very clear", "having more than one possible meaning", "extremely loud", "completely empty"],
    correctAnswer: "having more than one possible meaning",
    explanation: "ambiguous は「意味が複数にとれる、あいまいな」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-23", subject: "english", unit: "高校英語・接続詞", difficulty: "hard",
    prompt: "Unless you hurry, you will miss the train. と同じ意味はどれ？",
    choices: ["If you hurry, you will miss the train.", "Because you hurry, you will miss the train.", "If you do not hurry, you will miss the train.", "Although you hurry, you will miss the train."],
    correctAnswer: "If you do not hurry, you will miss the train.",
    explanation: "unless は if ... not と同じ意味です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-eng-24", subject: "english", unit: "高校英語・主語と動詞の一致", difficulty: "hard",
    prompt: "The number of students ___ increasing.",
    choices: ["are", "were yesterday", "be", "is"],
    correctAnswer: "is",
    explanation: "The number of 〜は単数扱いで is です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-01", subject: "science", unit: "高校理科・物理", difficulty: "easy",
    prompt: "100mを20秒で進む速さはどれ？",
    choices: ["5m/s", "2m/s", "20m/s", "2000m/s"],
    correctAnswer: "5m/s",
    explanation: "速さ=距離÷時間=100÷20=5m/s です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-02", subject: "science", unit: "高校理科・物理", difficulty: "easy",
    prompt: "力の単位はどれ？",
    choices: ["J（ジュール）", "N（ニュートン）", "W（ワット）", "Pa（パスカル）"],
    correctAnswer: "N（ニュートン）",
    explanation: "力のSI単位はニュートンです。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-03", subject: "science", unit: "高校理科・物理", difficulty: "standard",
    prompt: "初速度0、加速度2m/s²で3秒後の速さはどれ？",
    choices: ["1.5m/s", "5m/s", "6m/s", "9m/s"],
    correctAnswer: "6m/s",
    explanation: "v=at=2×3=6m/s です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-04", subject: "science", unit: "高校理科・物理", difficulty: "standard",
    prompt: "10Nの力で物体を力の向きに3m動かした仕事はどれ？",
    choices: ["3J", "13J", "7J", "30J"],
    correctAnswer: "30J",
    explanation: "仕事=力×距離=10×3=30J です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-05", subject: "science", unit: "高校理科・物理", difficulty: "hard",
    prompt: "重力加速度を10m/s²として、静止から自由落下した物体が2秒間に落ちる距離はどれ？",
    choices: ["20m", "10m", "40m", "5m"],
    correctAnswer: "20m",
    explanation: "(1/2)gt²=(1/2)×10×4=20m です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-06", subject: "science", unit: "高校理科・物理", difficulty: "hard",
    prompt: "振動数5Hz、波長2mの波の速さはどれ？",
    choices: ["2.5m/s", "10m/s", "7m/s", "25m/s"],
    correctAnswer: "10m/s",
    explanation: "波の速さ=振動数×波長=5×2=10m/s です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-07", subject: "science", unit: "高校理科・化学", difficulty: "easy",
    prompt: "水の化学式はどれ？",
    choices: ["CO₂", "O₂", "H₂O", "NaCl"],
    correctAnswer: "H₂O",
    explanation: "水は水素原子2個と酸素原子1個からなります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-08", subject: "science", unit: "高校理科・化学", difficulty: "easy",
    prompt: "元素記号 Na が表す元素はどれ？",
    choices: ["窒素", "ニッケル", "ネオン", "ナトリウム"],
    correctAnswer: "ナトリウム",
    explanation: "Na はナトリウムです。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-09", subject: "science", unit: "高校理科・化学", difficulty: "standard",
    prompt: "水18gはおよそ何molか（水のモル質量18g/mol）？",
    choices: ["1mol", "0.5mol", "2mol", "18mol"],
    correctAnswer: "1mol",
    explanation: "18g÷18g/mol=1mol です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-10", subject: "science", unit: "高校理科・化学", difficulty: "standard",
    prompt: "塩酸と水酸化ナトリウム水溶液の中和でできる塩はどれ？",
    choices: ["硫酸ナトリウム", "塩化ナトリウム", "炭酸ナトリウム", "硝酸ナトリウム"],
    correctAnswer: "塩化ナトリウム",
    explanation: "HCl+NaOH→NaCl+H₂O です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-11", subject: "science", unit: "高校理科・化学", difficulty: "hard",
    prompt: "0.50mol/Lの溶液2.0Lに含まれる溶質は何molか？",
    choices: ["0.25mol", "2.5mol", "1.0mol", "4.0mol"],
    correctAnswer: "1.0mol",
    explanation: "0.50×2.0=1.0mol です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-12", subject: "science", unit: "高校理科・化学", difficulty: "hard",
    prompt: "CO₂中の炭素の酸化数はどれ？",
    choices: ["+2", "-4", "0", "+4"],
    correctAnswer: "+4",
    explanation: "酸素を-2とすると x+2×(-2)=0 より x=+4 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-13", subject: "science", unit: "高校理科・生物", difficulty: "easy",
    prompt: "光合成が行われる細胞小器官はどれ？",
    choices: ["葉緑体", "ミトコンドリア", "核", "液胞"],
    correctAnswer: "葉緑体",
    explanation: "光合成は葉緑体で行われます。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-14", subject: "science", unit: "高校理科・生物", difficulty: "easy",
    prompt: "DNAでアデニン（A）と対になる塩基はどれ？",
    choices: ["グアニン（G）", "チミン（T）", "シトシン（C）", "ウラシル（U）"],
    correctAnswer: "チミン（T）",
    explanation: "DNAではA-T、G-Cが対になります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-15", subject: "science", unit: "高校理科・生物", difficulty: "standard",
    prompt: "呼吸でATPを多く作る細胞小器官はどれ？",
    choices: ["葉緑体", "リボソーム", "ミトコンドリア", "ゴルジ体"],
    correctAnswer: "ミトコンドリア",
    explanation: "ミトコンドリアは呼吸によるATP合成の場です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-16", subject: "science", unit: "高校理科・生物", difficulty: "standard",
    prompt: "減数分裂で染色体数はどうなる？",
    choices: ["2倍になる", "変わらない", "4倍になる", "半分になる"],
    correctAnswer: "半分になる",
    explanation: "配偶子形成の減数分裂で染色体数は半減します。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-17", subject: "science", unit: "高校理科・生物", difficulty: "hard",
    prompt: "遺伝子型Aa同士を交配したとき、aaが生まれる確率はどれ？",
    choices: ["1/4", "1/2", "3/4", "1/16"],
    correctAnswer: "1/4",
    explanation: "子の遺伝子型はAA:Aa:aa=1:2:1です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-18", subject: "science", unit: "高校理科・生物", difficulty: "hard",
    prompt: "酵素を高温にすると働きが失われる主な理由はどれ？",
    choices: ["酵素がすべて蒸発するため", "タンパク質の立体構造が壊れるため", "基質が必ず凍るため", "DNAが増えるため"],
    correctAnswer: "タンパク質の立体構造が壊れるため",
    explanation: "高温で酵素タンパク質が変性し、活性部位の形が失われます。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-19", subject: "science", unit: "高校理科・地学", difficulty: "easy",
    prompt: "昼と夜ができる主な原因はどれ？",
    choices: ["地球の公転", "月の自転", "地球の自転", "太陽の自転"],
    correctAnswer: "地球の自転",
    explanation: "地球が自転することで昼夜が入れ替わります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-20", subject: "science", unit: "高校理科・地学", difficulty: "easy",
    prompt: "地震が発生した地下の場所を何という？",
    choices: ["震央", "震度", "マグニチュード", "震源"],
    correctAnswer: "震源",
    explanation: "地下の発生場所が震源、その真上が震央です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-21", subject: "science", unit: "高校理科・地学", difficulty: "standard",
    prompt: "海洋プレートが大陸プレートの下に沈み込む場所にできやすい地形はどれ？",
    choices: ["海溝", "中央海嶺", "砂丘", "カルデラ"],
    correctAnswer: "海溝",
    explanation: "沈み込み帯では深い海溝ができます。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-22", subject: "science", unit: "高校理科・地学", difficulty: "standard",
    prompt: "日本付近で夏に吹く季節風の向きとして代表的なのはどれ？",
    choices: ["北西の風", "南東の風", "北東の風", "南西の風"],
    correctAnswer: "南東の風",
    explanation: "夏は太平洋高気圧から南東の湿った風が吹きます。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-23", subject: "science", unit: "高校理科・地学", difficulty: "hard",
    prompt: "地震波について正しいのはどれ？",
    choices: ["S波はP波より速く伝わる", "P波は液体中を伝わらない", "P波はS波より速く伝わる", "S波だけが初期微動を起こす"],
    correctAnswer: "P波はS波より速く伝わる",
    explanation: "P波が先に届いて初期微動、S波が主要動を起こします。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-sci-24", subject: "science", unit: "高校理科・地学", difficulty: "hard",
    prompt: "星の色と表面温度の関係で正しいのはどれ？",
    choices: ["赤い星ほど表面温度が高い", "色と温度は無関係", "白い星が最も低温である", "青い星ほど表面温度が高い"],
    correctAnswer: "青い星ほど表面温度が高い",
    explanation: "表面温度が高い星ほど青く見えます。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-01", subject: "social", unit: "高校地理", difficulty: "easy",
    prompt: "世界で最も大きい海洋はどれ？",
    choices: ["太平洋", "大西洋", "インド洋", "北極海"],
    correctAnswer: "太平洋",
    explanation: "太平洋は地球の表面の約3分の1を占める最大の海洋です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-02", subject: "social", unit: "高校地理", difficulty: "easy",
    prompt: "赤道の緯度はどれ？",
    choices: ["23.4度", "0度", "45度", "90度"],
    correctAnswer: "0度",
    explanation: "赤道は緯度0度です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-03", subject: "social", unit: "高校地理", difficulty: "easy",
    prompt: "サハラ砂漠がある大陸はどれ？",
    choices: ["南アメリカ大陸", "オーストラリア大陸", "アフリカ大陸", "ユーラシア大陸"],
    correctAnswer: "アフリカ大陸",
    explanation: "サハラ砂漠はアフリカ北部に広がります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-04", subject: "social", unit: "高校地理", difficulty: "easy",
    prompt: "日本で最も長い川はどれ？",
    choices: ["利根川", "石狩川", "天竜川", "信濃川"],
    correctAnswer: "信濃川",
    explanation: "信濃川は長さ約367kmで日本最長です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-05", subject: "social", unit: "高校地理", difficulty: "standard",
    prompt: "季節によって向きが変わる風を何という？",
    choices: ["モンスーン（季節風）", "偏西風", "貿易風", "フェーン"],
    correctAnswer: "モンスーン（季節風）",
    explanation: "モンスーンは季節で向きが逆転する風です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-06", subject: "social", unit: "高校地理", difficulty: "standard",
    prompt: "EU（欧州連合）の本部機関が多く置かれる都市はどれ？",
    choices: ["パリ", "ブリュッセル", "ベルリン", "ローマ"],
    correctAnswer: "ブリュッセル",
    explanation: "欧州委員会などはベルギーのブリュッセルにあります。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-07", subject: "social", unit: "高校地理", difficulty: "standard",
    prompt: "経度15度で生じる時差はおよそどれ？",
    choices: ["15分", "30分", "1時間", "2時間"],
    correctAnswer: "1時間",
    explanation: "地球は24時間で360度回るため15度で1時間です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-08", subject: "social", unit: "高校地理", difficulty: "standard",
    prompt: "砂漠気候の特徴として正しいのはどれ？",
    choices: ["一年中雨が多い", "冬だけ雪が多い", "湿度が常に高い", "降水量が非常に少ない"],
    correctAnswer: "降水量が非常に少ない",
    explanation: "砂漠気候は降水量が少なく乾燥しています。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-09", subject: "social", unit: "高校地理", difficulty: "hard",
    prompt: "地中海性気候の特徴はどれ？",
    choices: ["夏に乾燥し、冬に雨が多い", "夏に雨が多く、冬に乾燥する", "一年中高温多雨である", "一年中低温で乾燥する"],
    correctAnswer: "夏に乾燥し、冬に雨が多い",
    explanation: "地中海性気候は夏乾燥・冬湿潤です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-10", subject: "social", unit: "高校地理", difficulty: "hard",
    prompt: "アンデス山脈が形成された主な要因はどれ？",
    choices: ["大陸同士の衝突のみ", "海洋プレートの沈み込み", "氷河の侵食のみ", "火山灰の堆積のみ"],
    correctAnswer: "海洋プレートの沈み込み",
    explanation: "ナスカプレートの沈み込みでアンデス山脈が隆起しました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-11", subject: "social", unit: "高校地理", difficulty: "hard",
    prompt: "人口ピラミッドで底辺が狭く上部が広い形が示すのはどれ？",
    choices: ["出生数が非常に多い", "若年層だけが多い", "少子高齢化が進んでいる", "人口が急増している"],
    correctAnswer: "少子高齢化が進んでいる",
    explanation: "若年層が少なく高齢層の割合が高い形です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-geo-12", subject: "social", unit: "高校地理", difficulty: "hard",
    prompt: "再生可能エネルギーに含まれるのはどれ？",
    choices: ["石炭", "石油", "天然ガス", "太陽光"],
    correctAnswer: "太陽光",
    explanation: "太陽光は繰り返し利用できる再生可能エネルギーです。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-01", subject: "social", unit: "高校歴史", difficulty: "easy",
    prompt: "明治維新が始まった年として一般的なのはどれ？",
    choices: ["1868年", "1603年", "1945年", "1192年"],
    correctAnswer: "1868年",
    explanation: "1868年に明治政府が成立し、近代化が進みました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-02", subject: "social", unit: "高校歴史", difficulty: "easy",
    prompt: "第二次世界大戦が終わった年はどれ？",
    choices: ["1918年", "1945年", "1939年", "1951年"],
    correctAnswer: "1945年",
    explanation: "1945年にドイツと日本が降伏し終戦しました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-03", subject: "social", unit: "高校歴史", difficulty: "easy",
    prompt: "日本最初の武家政権とされる幕府はどれ？",
    choices: ["室町幕府", "江戸幕府", "鎌倉幕府", "平氏政権"],
    correctAnswer: "鎌倉幕府",
    explanation: "源頼朝が開いた鎌倉幕府が最初の武家政権です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-04", subject: "social", unit: "高校歴史", difficulty: "easy",
    prompt: "古代エジプト文明が栄えた川の流域はどれ？",
    choices: ["チグリス川", "インダス川", "黄河", "ナイル川"],
    correctAnswer: "ナイル川",
    explanation: "エジプト文明はナイル川流域で栄えました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-05", subject: "social", unit: "高校歴史", difficulty: "standard",
    prompt: "産業革命が最初に起こった国はどれ？",
    choices: ["イギリス", "フランス", "ドイツ", "アメリカ"],
    correctAnswer: "イギリス",
    explanation: "18世紀後半のイギリスで蒸気機関などが発達しました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-06", subject: "social", unit: "高校歴史", difficulty: "standard",
    prompt: "フランス革命が始まった年はどれ？",
    choices: ["1688年", "1789年", "1848年", "1917年"],
    correctAnswer: "1789年",
    explanation: "1789年にバスティーユ牢獄襲撃などが起こりました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-07", subject: "social", unit: "高校歴史", difficulty: "standard",
    prompt: "江戸幕府が大名に江戸と領地を往復させた制度はどれ？",
    choices: ["検地", "刀狩", "参勤交代", "楽市楽座"],
    correctAnswer: "参勤交代",
    explanation: "参勤交代は大名統制の制度でした。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-08", subject: "social", unit: "高校歴史", difficulty: "standard",
    prompt: "冷戦で対立した二大陣営の中心国はどれ？",
    choices: ["イギリスとフランス", "中国とインド", "ドイツとイタリア", "アメリカとソ連"],
    correctAnswer: "アメリカとソ連",
    explanation: "資本主義のアメリカと社会主義のソ連が対立しました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-09", subject: "social", unit: "高校歴史", difficulty: "hard",
    prompt: "第一次世界大戦の講和条約はどれ？",
    choices: ["ヴェルサイユ条約", "サンフランシスコ平和条約", "ポーツマス条約", "下関条約"],
    correctAnswer: "ヴェルサイユ条約",
    explanation: "1919年のヴェルサイユ条約でドイツとの講和が結ばれました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-10", subject: "social", unit: "高校歴史", difficulty: "hard",
    prompt: "645年に始まった政治改革はどれ？",
    choices: ["大宝律令", "大化の改新", "承久の乱", "建武の新政"],
    correctAnswer: "大化の改新",
    explanation: "中大兄皇子らによる改革が大化の改新です。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-11", subject: "social", unit: "高校歴史", difficulty: "hard",
    prompt: "1215年にイングランドで出された、王権を制限した文書はどれ？",
    choices: ["権利章典", "独立宣言", "マグナ・カルタ", "人権宣言"],
    correctAnswer: "マグナ・カルタ",
    explanation: "マグナ・カルタは王の権力を法で制限しました。", source: "study-os-original", format: "choice"
  },
  {
    id: "hs-hist-12", subject: "social", unit: "高校歴史", difficulty: "hard",
    prompt: "シルクロードの東の起点として知られる中国の都市はどれ？",
    choices: ["北京", "南京", "広州", "長安（現在の西安）"],
    correctAnswer: "長安（現在の西安）",
    explanation: "長安はシルクロードの東端として栄えました。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-jp-01", subject: "japanese", unit: "大学受験基礎・現代文", difficulty: "easy",
    prompt: "「抽象」の反対の意味に近い語はどれ？",
    choices: ["具体", "普遍", "客観", "主観"],
    correctAnswer: "具体",
    explanation: "抽象は性質を抜き出すこと、具体は実際に形があることです。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-jp-02", subject: "japanese", unit: "大学受験基礎・現代文", difficulty: "easy",
    prompt: "「したがって」が表す関係はどれ？",
    choices: ["逆接", "結論・帰結", "並列", "例示"],
    correctAnswer: "結論・帰結",
    explanation: "したがっては前の内容から結論を導きます。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-jp-03", subject: "japanese", unit: "大学受験基礎・古文", difficulty: "standard",
    prompt: "古語の助動詞「けり」が主に表す意味はどれ？",
    choices: ["未来の推量", "打消", "過去・詠嘆", "使役"],
    correctAnswer: "過去・詠嘆",
    explanation: "けりは過去や詠嘆を表します。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-jp-04", subject: "japanese", unit: "大学受験基礎・漢文", difficulty: "standard",
    prompt: "漢文の返り点「レ点」の働きはどれ？",
    choices: ["文全体を逆に読む", "読まない字を示す", "主語を省略する", "直後の1字を先に読む"],
    correctAnswer: "直後の1字を先に読む",
    explanation: "レ点は下の字を先に読んでから上の字に戻ります。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-jp-05", subject: "japanese", unit: "大学受験基礎・現代文", difficulty: "hard",
    prompt: "文章の要約として最も適切なのはどれ？",
    choices: ["筆者の主張と根拠を短くまとめる", "例をすべて写す", "感想だけを書く", "難しい語を増やす"],
    correctAnswer: "筆者の主張と根拠を短くまとめる",
    explanation: "要約では主張と根拠を中心に圧縮します。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-math-01", subject: "math", unit: "大学受験基礎・微分", difficulty: "easy",
    prompt: "x³ を x で微分したものはどれ？",
    choices: ["x²", "3x²", "3x", "x⁴/4"],
    correctAnswer: "3x²",
    explanation: "(xⁿ)'=nxⁿ⁻¹ より 3x² です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-math-02", subject: "math", unit: "大学受験基礎・積分", difficulty: "easy",
    prompt: "∫₀¹ x dx の値はどれ？",
    choices: ["1", "1/3", "1/2", "2"],
    correctAnswer: "1/2",
    explanation: "[x²/2]₀¹=1/2 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-math-03", subject: "math", unit: "大学受験基礎・ベクトル", difficulty: "standard",
    prompt: "ベクトル (1,2) と (3,4) の内積はどれ？",
    choices: ["7", "10", "14", "11"],
    correctAnswer: "11",
    explanation: "1×3+2×4=11 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-math-04", subject: "math", unit: "大学受験基礎・確率", difficulty: "hard",
    prompt: "袋に赤玉3個・白玉2個がある。1個取り出して赤玉だったとき、それを戻さずもう1個取り出して赤玉である確率はどれ？",
    choices: ["1/2", "3/5", "2/5", "3/10"],
    correctAnswer: "1/2",
    explanation: "残りは赤2個・白2個なので 2/4=1/2 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-math-05", subject: "math", unit: "大学受験基礎・対数", difficulty: "hard",
    prompt: "log₂x=3 を満たす x はどれ？",
    choices: ["6", "8", "9", "3"],
    correctAnswer: "8",
    explanation: "x=2³=8 です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-eng-01", subject: "english", unit: "大学受験基礎・語彙", difficulty: "easy",
    prompt: "significant の意味に最も近いのはどれ？",
    choices: ["silent", "similar", "important", "simple"],
    correctAnswer: "important",
    explanation: "significant は「重要な、意味のある」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-eng-02", subject: "english", unit: "大学受験基礎・文法", difficulty: "standard",
    prompt: "___ the rain, the game continued.",
    choices: ["Although of", "Because", "Unless", "Despite"],
    correctAnswer: "Despite",
    explanation: "Despite＋名詞で「〜にもかかわらず」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-eng-03", subject: "english", unit: "大学受験基礎・読解", difficulty: "standard",
    prompt: "\"The library opens at nine, so students who arrive earlier must wait outside.\" から分かるのはどれ？",
    choices: ["9時前に着いた生徒は外で待つ", "図書館は9時に閉まる", "生徒は中に入れる", "図書館は休みである"],
    correctAnswer: "9時前に着いた生徒は外で待つ",
    explanation: "earlier than nine の生徒は wait outside と書かれています。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-eng-04", subject: "english", unit: "大学受験基礎・熟語", difficulty: "hard",
    prompt: "take into account の意味はどれ？",
    choices: ["計算を間違える", "考慮に入れる", "口座を開く", "数え直す"],
    correctAnswer: "考慮に入れる",
    explanation: "take A into account で「Aを考慮する」です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-eng-05", subject: "english", unit: "大学受験基礎・比較", difficulty: "hard",
    prompt: "The more you practice, ___ you become.",
    choices: ["more better", "the best of", "the better", "better than"],
    correctAnswer: "the better",
    explanation: "The 比較級 ..., the 比較級 ... の構文です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-sci-01", subject: "science", unit: "大学受験基礎・物理", difficulty: "easy",
    prompt: "質量2kgの物体が速さ3m/sで動くとき運動量の大きさはどれ？",
    choices: ["1.5kg·m/s", "5kg·m/s", "9kg·m/s", "6kg·m/s"],
    correctAnswer: "6kg·m/s",
    explanation: "運動量=mv=2×3=6kg·m/s です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-sci-02", subject: "science", unit: "大学受験基礎・化学", difficulty: "standard",
    prompt: "1molの粒子数はおよそどれ？",
    choices: ["6.0×10²³個", "6.0×10¹²個", "1.0×10²³個", "22.4個"],
    correctAnswer: "6.0×10²³個",
    explanation: "アボガドロ定数は約6.0×10²³/molです。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-sci-03", subject: "science", unit: "大学受験基礎・生物", difficulty: "standard",
    prompt: "自然選択の説明として正しいのはどれ？",
    choices: ["生物が望めば形質が変わる", "環境に適した形質を持つ個体が子孫を残しやすい", "すべての個体が同じ形質になる", "獲得した形質が必ず遺伝する"],
    correctAnswer: "環境に適した形質を持つ個体が子孫を残しやすい",
    explanation: "適した形質が世代を重ねて広がります。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-sci-04", subject: "science", unit: "大学受験基礎・地学", difficulty: "hard",
    prompt: "温室効果ガスに含まれるのはどれ？",
    choices: ["酸素", "窒素", "二酸化炭素", "アルゴン"],
    correctAnswer: "二酸化炭素",
    explanation: "二酸化炭素は赤外線を吸収する温室効果ガスです。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-sci-05", subject: "science", unit: "大学受験基礎・物理", difficulty: "hard",
    prompt: "摩擦がない場合、落下する物体で保存されるのはどれ？",
    choices: ["運動エネルギーだけ", "位置エネルギーだけ", "速さ", "力学的エネルギー"],
    correctAnswer: "力学的エネルギー",
    explanation: "運動エネルギーと位置エネルギーの和が一定です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-soc-01", subject: "social", unit: "大学受験基礎・公民", difficulty: "easy",
    prompt: "日本国憲法第9条が定めるのはどれ？",
    choices: ["戦争の放棄", "納税の義務", "教育を受ける権利", "地方自治"],
    correctAnswer: "戦争の放棄",
    explanation: "第9条は戦争放棄と戦力不保持を定めます。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-soc-02", subject: "social", unit: "大学受験基礎・経済", difficulty: "standard",
    prompt: "需要が増え供給が変わらないとき、価格は一般にどうなる？",
    choices: ["下がる", "上がる", "必ず0になる", "変わらない"],
    correctAnswer: "上がる",
    explanation: "買いたい人が増えると価格は上がりやすくなります。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-soc-03", subject: "social", unit: "大学受験基礎・地理", difficulty: "easy",
    prompt: "日本の標準時子午線はどれ？",
    choices: ["東経140度", "東経120度", "東経135度", "東経150度"],
    correctAnswer: "東経135度",
    explanation: "明石市を通る東経135度が標準時子午線です。", source: "study-os-original", format: "choice"
  },
  {
    id: "exam-soc-04", subject: "social", unit: "大学受験基礎・歴史", difficulty: "hard",
    prompt: "大日本帝国憲法が発布された年はどれ？",
    choices: ["1868年", "1912年", "1946年", "1889年"],
    correctAnswer: "1889年",
    explanation: "1889年に発布され、翌年施行されました。", source: "study-os-original", format: "choice"
  },
];
