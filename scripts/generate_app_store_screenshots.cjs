const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const root = path.resolve(__dirname, "..");
const outDir = path.join(root, "app-store-screenshots");
fs.mkdirSync(outDir, { recursive: true });

const W = 1242;
const H = 2688;

const colors = {
  bg: "#F8FAF8",
  green: "#8FD89A",
  greenDark: "#1F7B3A",
  greenDeep: "#0E5C31",
  greenSoft: "#EAF7EC",
  ink: "#1D1D1F",
  muted: "#8C9198",
  line: "#E5E8E5",
  card: "#FFFFFF",
  cream: "#F6EFE3",
  red: "#FF5D5D"
};

function esc(s) {
  return String(s)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;");
}

function svgShell(body) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">
  <defs>
    <filter id="softShadow" x="-20%" y="-20%" width="140%" height="150%">
      <feDropShadow dx="0" dy="22" stdDeviation="28" flood-color="#DCE8DD" flood-opacity="0.75"/>
    </filter>
    <filter id="tinyShadow" x="-30%" y="-30%" width="160%" height="160%">
      <feDropShadow dx="0" dy="10" stdDeviation="16" flood-color="#DDEADD" flood-opacity="0.65"/>
    </filter>
    <linearGradient id="petA" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#F4D1A6"/>
      <stop offset="55%" stop-color="#C98E62"/>
      <stop offset="100%" stop-color="#4A332B"/>
    </linearGradient>
    <linearGradient id="petB" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#C8D9D1"/>
      <stop offset="55%" stop-color="#8AA9A0"/>
      <stop offset="100%" stop-color="#303A3C"/>
    </linearGradient>
    <linearGradient id="petC" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFE3B3"/>
      <stop offset="55%" stop-color="#E79E55"/>
      <stop offset="100%" stop-color="#6A3B24"/>
    </linearGradient>
  </defs>
  <rect width="${W}" height="${H}" fill="${colors.bg}"/>
  ${statusBar()}
  ${body}
</svg>`;
}

function statusBar() {
  return `
  <text x="130" y="95" font-size="44" font-weight="800" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">9:41</text>
  <rect x="1000" y="56" width="8" height="34" rx="4" fill="#111"/><rect x="1016" y="45" width="8" height="45" rx="4" fill="#111"/><rect x="1032" y="34" width="8" height="56" rx="4" fill="#111"/><rect x="1048" y="22" width="8" height="68" rx="4" fill="#111"/>
  <path d="M1082 54 Q1114 26 1146 54" stroke="#111" stroke-width="10" fill="none" stroke-linecap="round"/>
  <path d="M1098 72 Q1114 58 1130 72" stroke="#111" stroke-width="10" fill="none" stroke-linecap="round"/>
  <rect x="1165" y="39" width="54" height="30" rx="8" fill="none" stroke="#111" stroke-width="6"/>
  <rect x="1220" y="49" width="7" height="10" rx="3" fill="#111"/>
  <rect x="1171" y="45" width="36" height="18" rx="5" fill="${colors.green}"/>`;
}

function tabBar(active) {
  const items = [
    ["首页", "⌂"],
    ["账本", "▤"],
    ["日记", "▰"],
    ["提醒", "◖"]
  ];
  return `
  <rect x="0" y="2418" width="${W}" height="270" fill="#FFFFFF" opacity="0.96"/>
  ${items.map((it, i) => {
    const x = 185 + i * 290;
    const is = it[0] === active;
    return `<text x="${x}" y="2505" text-anchor="middle" font-size="58" font-weight="700" fill="${is ? colors.green : "#8C8F96"}" font-family="-apple-system, BlinkMacSystemFont, sans-serif">${it[1]}</text>
    <text x="${x}" y="2588" text-anchor="middle" font-size="32" font-weight="700" fill="${is ? colors.green : "#8C8F96"}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${it[0]}</text>`;
  }).join("")}`;
}

function petAvatar(cx, cy, r, grad, name, selected = false) {
  return `
  ${selected ? `<circle cx="${cx}" cy="${cy}" r="${r + 14}" fill="none" stroke="${colors.green}" stroke-width="7"/>` : `<circle cx="${cx}" cy="${cy}" r="${r + 8}" fill="none" stroke="${colors.green}" stroke-width="5" opacity="0.65"/>`}
  <circle cx="${cx}" cy="${cy}" r="${r}" fill="url(#${grad})"/>
  <circle cx="${cx - r * 0.35}" cy="${cy - r * 0.12}" r="${r * 0.1}" fill="#111" opacity="0.82"/>
  <circle cx="${cx + r * 0.35}" cy="${cy - r * 0.12}" r="${r * 0.1}" fill="#111" opacity="0.82"/>
  <path d="M${cx - r * 0.18} ${cy + r * 0.22} Q${cx} ${cy + r * 0.38} ${cx + r * 0.18} ${cy + r * 0.22}" stroke="#221" stroke-width="${Math.max(4, r * 0.06)}" fill="none" stroke-linecap="round"/>
  <text x="${cx}" y="${cy + r + 66}" text-anchor="middle" font-size="28" font-weight="800" fill="${selected ? colors.greenDark : colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(name)}</text>`;
}

function addCircle(cx, cy, r) {
  return `
  <circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="#D8DCDC" stroke-width="6" stroke-dasharray="14 16"/>
  <path d="M${cx - 26} ${cy} H${cx + 26} M${cx} ${cy - 26} V${cy + 26}" stroke="#8E9398" stroke-width="7" stroke-linecap="round"/>
  <text x="${cx}" y="${cy + r + 66}" text-anchor="middle" font-size="28" font-weight="700" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">添加</text>`;
}

function pill(x, y, w, h, text, fill, color = colors.greenDeep) {
  return `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${h / 2}" fill="${fill}"/>
  <text x="${x + w / 2}" y="${y + h * 0.65}" text-anchor="middle" font-size="26" font-weight="800" fill="${color}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(text)}</text>`;
}

function bottomNav(active) {
  return tabBar(active);
}

function home() {
  return svgShell(`
  <circle cx="95" cy="182" r="46" fill="${colors.greenSoft}" filter="url(#tinyShadow)"/>
  <text x="95" y="200" text-anchor="middle" font-size="46" fill="${colors.green}" font-family="-apple-system, BlinkMacSystemFont, sans-serif">●</text>
  <text x="175" y="205" font-size="58" font-weight="900" fill="${colors.greenDeep}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">宠昵</text>

  ${petAvatar(115, 445, 70, "petA", "奶茶", true)}
  ${petAvatar(295, 445, 70, "petB", "米卡")}
  ${petAvatar(475, 445, 70, "petC", "团子")}
  ${addCircle(655, 445, 70)}

  ${petCard(45, 705, "奶茶", "金毛 · 女孩", "2021.05.12", "1042天", "疫苗接种（05.28）", "petA", true)}
  ${petCard(45, 1122, "米卡", "英短 · 男孩", "2022.08.15", "614天", "体重记录（明天）", "petB", false)}
  ${petCard(45, 1539, "团子", "布偶 · 女孩", "2023.03.01", "452天", "驱虫提醒（本周六）", "petC", false)}
  ${bottomNav("首页")}`);
}

function petCard(x, y, name, meta, birthday, days, reminder, grad, active) {
  return `
  <rect x="${x}" y="${y}" width="1152" height="330" rx="58" fill="#FFFFFF" filter="url(#softShadow)"/>
  <circle cx="${x + 150}" cy="${y + 140}" r="86" fill="url(#${grad})"/>
  <circle cx="${x + 122}" cy="${y + 128}" r="10" fill="#111" opacity="0.82"/>
  <circle cx="${x + 178}" cy="${y + 128}" r="10" fill="#111" opacity="0.82"/>
  ${active ? pill(x + 86, y + 72, 120, 44, "ACTIVE", colors.greenDark, "#FFFFFF") : ""}
  <text x="${x + 300}" y="${y + 105}" font-size="46" font-weight="900" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(name)}</text>
  <text x="${x + 300}" y="${y + 153}" font-size="28" font-weight="700" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(meta)}</text>
  <rect x="${x + 300}" y="${y + 185}" width="260" height="92" rx="22" fill="${colors.greenSoft}"/>
  <text x="${x + 328}" y="${y + 222}" font-size="24" font-weight="700" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">生日</text>
  <text x="${x + 328}" y="${y + 258}" font-size="31" font-weight="900" fill="${colors.greenDeep}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${birthday}</text>
  <rect x="${x + 590}" y="${y + 185}" width="150" height="92" rx="22" fill="${colors.cream}"/>
  <text x="${x + 622}" y="${y + 222}" font-size="24" font-weight="700" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">陪伴</text>
  <text x="${x + 622}" y="${y + 258}" font-size="31" font-weight="900" fill="#4C4B47" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${days}</text>
  <rect x="${x + 300}" y="${y + 292}" width="520" height="54" rx="27" fill="#F1F2F1"/>
  <text x="${x + 340}" y="${y + 329}" font-size="26" font-weight="800" fill="#686D70" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">▣  下次提醒：${esc(reminder)}</text>
  <text x="${x + 1066}" y="${y + 88}" font-size="56" font-weight="900" fill="#B7BBC0" font-family="-apple-system, BlinkMacSystemFont, sans-serif">⋮</text>`;
}

function ledger() {
  return svgShell(`
  <text x="55" y="210" font-size="70" font-weight="950" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">账本</text>
  <rect x="45" y="300" width="1152" height="430" rx="62" fill="#FFFFFF" filter="url(#softShadow)"/>
  <text x="95" y="380" font-size="30" font-weight="800" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">本月支出</text>
  <text x="95" y="470" font-size="76" font-weight="950" fill="${colors.greenDeep}" font-family="-apple-system, BlinkMacSystemFont, sans-serif">¥2,486.80</text>
  ${pill(900, 348, 180, 58, "全部宠物", colors.greenSoft)}
  <circle cx="1010" cy="570" r="82" fill="none" stroke="${colors.greenSoft}" stroke-width="34"/>
  <path d="M1010 488 A82 82 0 1 1 940 614" fill="none" stroke="${colors.green}" stroke-width="34" stroke-linecap="round"/>
  <text x="1010" y="584" text-anchor="middle" font-size="32" font-weight="900" fill="${colors.greenDeep}" font-family="-apple-system, BlinkMacSystemFont, sans-serif">68%</text>
  ${category(60, 800, "医疗", "¥1,280", colors.greenSoft, colors.greenDeep)}
  ${category(335, 800, "食品", "¥536", "#FFF5E8", "#8A5B19")}
  ${category(610, 800, "用品", "¥420", "#EDF2FF", "#4561A5")}
  ${category(885, 800, "美容", "¥250", "#F6EFFF", "#7A4BA0")}
  <text x="55" y="1070" font-size="44" font-weight="900" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">最近账单</text>
  ${transaction(45, 1135, "年度疫苗接种", "奶茶 · 医疗", "¥680.00", colors.greenSoft)}
  ${transaction(45, 1328, "进口猫粮", "米卡 · 食品", "¥328.00", "#FFF5E8")}
  ${transaction(45, 1521, "宠物洗护", "团子 · 美容", "¥168.00", "#F6EFFF")}
  ${transaction(45, 1714, "牵引绳与玩具", "奶茶 · 用品", "¥156.80", "#EDF2FF")}
  ${fab()}
  ${bottomNav("账本")}`);
}

function category(x, y, title, amount, fill, textColor) {
  return `<rect x="${x}" y="${y}" width="240" height="180" rx="40" fill="${fill}"/>
  <text x="${x + 44}" y="${y + 72}" font-size="34" font-weight="900" fill="${textColor}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${title}</text>
  <text x="${x + 44}" y="${y + 125}" font-size="30" font-weight="800" fill="#5D6368" font-family="-apple-system, BlinkMacSystemFont, sans-serif">${amount}</text>`;
}

function transaction(x, y, title, sub, amount, iconFill) {
  return `<rect x="${x}" y="${y}" width="1152" height="150" rx="38" fill="#FFFFFF" filter="url(#tinyShadow)"/>
  <circle cx="${x + 82}" cy="${y + 75}" r="42" fill="${iconFill}"/>
  <text x="${x + 150}" y="${y + 65}" font-size="34" font-weight="850" fill="#222" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(title)}</text>
  <text x="${x + 150}" y="${y + 108}" font-size="25" font-weight="700" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(sub)}</text>
  <text x="${x + 1060}" y="${y + 82}" text-anchor="end" font-size="34" font-weight="900" fill="#222" font-family="-apple-system, BlinkMacSystemFont, sans-serif">${amount}</text>`;
}

function diary() {
  return svgShell(`
  <text x="55" y="210" font-size="70" font-weight="950" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">日记</text>
  ${filterButton(310, 151)}
  ${diaryCard(45, 320, "奶茶第一次完成体检", "今天带奶茶去做了年度体检，医生说状态很好，回家路上还买了新的磨牙零食。", "奶茶 · 2026.05.26", "petA")}
  ${diaryCard(45, 830, "米卡的午后小憩", "阳光刚好落在窗边，米卡睡得很香。记录一下这个软乎乎的下午。", "米卡 · 2026.05.24", "petB")}
  ${diaryCard(45, 1340, "团子的玩具时间", "新买的小球很受欢迎，追着跑了二十分钟，最后趴在地毯上休息。", "团子 · 2026.05.21", "petC")}
  ${fab()}
  ${bottomNav("日记")}`);
}

function diaryCard(x, y, title, body, meta, grad) {
  return `<rect x="${x}" y="${y}" width="1152" height="430" rx="54" fill="#FFFFFF" filter="url(#softShadow)"/>
  <rect x="${x + 40}" y="${y + 42}" width="285" height="285" rx="42" fill="url(#${grad})"/>
  <circle cx="${x + 140}" cy="${y + 150}" r="16" fill="#111" opacity="0.85"/>
  <circle cx="${x + 230}" cy="${y + 150}" r="16" fill="#111" opacity="0.85"/>
  <path d="M${x + 155} ${y + 230} Q${x + 185} ${y + 260} ${x + 215} ${y + 230}" stroke="#221" stroke-width="8" fill="none" stroke-linecap="round"/>
  <text x="${x + 365}" y="${y + 90}" font-size="39" font-weight="900" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(title)}</text>
  <text x="${x + 365}" y="${y + 150}" font-size="28" font-weight="700" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(meta)}</text>
  ${wrapText(body, x + 365, y + 218, 680, 33, 3, "#555B60")}
  <rect x="${x + 365}" y="${y + 342}" width="214" height="52" rx="26" fill="${colors.greenSoft}"/>
  <text x="${x + 472}" y="${y + 377}" text-anchor="middle" font-size="24" font-weight="850" fill="${colors.greenDeep}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">成长记录</text>`;
}

function reminder() {
  return svgShell(`
  <text x="55" y="210" font-size="70" font-weight="950" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">提醒</text>
  ${filterButton(310, 151)}
  <rect x="45" y="320" width="520" height="200" rx="42" fill="${colors.greenSoft}"/>
  <text x="140" y="410" font-size="30" font-weight="850" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">今日待办</text>
  <text x="140" y="475" font-size="60" font-weight="950" fill="#111" font-family="-apple-system, BlinkMacSystemFont, sans-serif">3</text>
  <text x="82" y="446" font-size="50" fill="#333" font-family="-apple-system, BlinkMacSystemFont, sans-serif">●</text>
  <rect x="625" y="320" width="520" height="200" rx="42" fill="#FFFFFF" filter="url(#tinyShadow)"/>
  <text x="720" y="410" font-size="30" font-weight="850" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">今日已完成</text>
  <text x="720" y="475" font-size="60" font-weight="950" fill="#111" font-family="-apple-system, BlinkMacSystemFont, sans-serif">2</text>
  <text x="662" y="446" font-size="50" fill="#555" font-family="-apple-system, BlinkMacSystemFont, sans-serif">✓</text>
  <text x="55" y="675" font-size="50" font-weight="950" fill="#111" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">待办事项</text>
  ${reminderRow(45, 760, "奶茶的疫苗接种", "奶茶", "09:00", "今天", false, true)}
  ${reminderRow(45, 960, "米卡驱虫处理", "米卡", "18:30", "明天", false, false)}
  ${reminderRow(45, 1160, "团子体重记录", "团子", "20:00", "每周", true, false)}
  ${fab()}
  ${bottomNav("提醒")}`);
}

function reminderRow(x, y, title, pet, time, tag, done, overdue) {
  return `<rect x="${x}" y="${y}" width="1152" height="150" rx="44" fill="#FFFFFF" filter="url(#tinyShadow)"/>
  <circle cx="${x + 78}" cy="${y + 75}" r="43" fill="${done ? colors.green : "#F5F6F6"}"/>
  <text x="${x + 78}" y="${y + 91}" text-anchor="middle" font-size="45" font-weight="900" fill="${done ? "#FFFFFF" : "#D0D3D6"}" font-family="-apple-system, BlinkMacSystemFont, sans-serif">✓</text>
  <text x="${x + 150}" y="${y + 62}" font-size="34" font-weight="900" fill="${done ? colors.muted : "#111"}" text-decoration="${done ? "line-through" : "none"}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(title)}</text>
  ${overdue ? `<text x="${x + 392}" y="${y + 62}" font-size="24" font-weight="850" fill="${colors.red}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">●  逾期</text>` : ""}
  <text x="${x + 150}" y="${y + 108}" font-size="27" font-weight="800" fill="${colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">●  ${esc(pet)}</text>
  <text x="${x + 925}" y="${y + 62}" font-size="34" font-weight="950" fill="${overdue ? colors.red : "#111"}" font-family="-apple-system, BlinkMacSystemFont, sans-serif">${time}</text>
  <rect x="${x + 900}" y="${y + 86}" width="112" height="42" rx="14" fill="${overdue ? "#FFECEC" : "#F2F3F2"}"/>
  <text x="${x + 956}" y="${y + 116}" text-anchor="middle" font-size="24" font-weight="850" fill="${overdue ? colors.red : colors.muted}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${tag}</text>`;
}

function filterButton(x, y) {
  return `<circle cx="${x + 42}" cy="${y + 42}" r="42" fill="${colors.greenSoft}"/>
  <circle cx="${x + 42}" cy="${y + 42}" r="20" fill="none" stroke="${colors.green}" stroke-width="6"/>
  <path d="M${x + 30} ${y + 38} H${x + 54} M${x + 30} ${y + 47} H${x + 54}" stroke="${colors.green}" stroke-width="5" stroke-linecap="round"/>`;
}

function fab() {
  return `<circle cx="1065" cy="2255" r="78" fill="${colors.green}" filter="url(#softShadow)"/>
  <path d="M1028 2255 H1102 M1065 2218 V2292" stroke="#FFFFFF" stroke-width="12" stroke-linecap="round"/>`;
}

function wrapText(text, x, y, maxWidth, fontSize, lines, color) {
  const charsPerLine = Math.floor(maxWidth / fontSize * 1.85);
  const chunks = [];
  let rest = text;
  while (rest.length && chunks.length < lines) {
    chunks.push(rest.slice(0, charsPerLine));
    rest = rest.slice(charsPerLine);
  }
  return chunks.map((line, i) => `<text x="${x}" y="${y + i * (fontSize + 12)}" font-size="${fontSize}" font-weight="650" fill="${color}" font-family="-apple-system, BlinkMacSystemFont, 'PingFang SC', sans-serif">${esc(line)}</text>`).join("");
}

const pages = [
  ["01-home.svg", home()],
  ["02-ledger.svg", ledger()],
  ["03-diary.svg", diary()],
  ["04-reminder.svg", reminder()]
];

for (const [name, content] of pages) {
  const svgPath = path.join(outDir, name);
  const pngPath = svgPath.replace(/\.svg$/, ".png");
  fs.writeFileSync(svgPath, content, "utf8");
  try {
    execFileSync("sips", ["-s", "format", "png", svgPath, "--out", pngPath], { stdio: "ignore" });
  } catch {
    console.warn(`Skipped PNG conversion for ${name}; SVG was generated.`);
  }
}

console.log(`Generated ${pages.length} screenshots in ${outDir}`);
