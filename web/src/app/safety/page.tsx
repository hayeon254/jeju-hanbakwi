// 안전·준비물 안내. 물놀이는 사고가 나면 위험하니 명소 정보와 따로 한 화면으로 모았습니다.
import type { Metadata } from "next";
import { Backpack, Phone, ShieldAlert, Waves } from "lucide-react";

export const metadata: Metadata = { title: "안전·준비물" };

const SECTIONS = [
  {
    icon: Backpack,
    title: "준비물",
    items: ["구명조끼(아이는 꼭)", "래시가드(햇볕·해파리 막기)", "아쿠아슈즈(바위·조개껍데기)", "스노클 마스크(스노클링할 때)", "마실 물"],
  },
  {
    icon: Waves,
    title: "물때 보기",
    items: [
      "밀물·썰물 시간은 국립해양조사원 '바다누리' 같은 곳에서 확인해요.",
      "썰물에는 수심이 얕아져 바위에 다치기 쉽고, 물이 빠져나가는 흐름이 생겨요.",
    ],
  },
  {
    icon: ShieldAlert,
    title: "들어가지 말아야 할 때",
    items: [
      "풍랑·태풍 특보가 있을 때",
      "파도가 높거나 바람이 셀 때",
      "혼자일 때 — 꼭 일행과 함께 들어가요",
      "출입 통제·낙석 위험 안내판이 있을 때",
      "지정 해수욕장의 개장 기간·시간 밖일 때 (안전 요원이 없어요)",
      "술을 마셨을 때",
    ],
  },
];

const CONTACTS = [
  { label: "119", desc: "물놀이 사고·응급" },
  { label: "122", desc: "해양경찰 (바다 사고)" },
];

export default function SafetyPage() {
  return (
    <div className="space-y-6">
      <header className="space-y-2">
        <h1 className="text-2xl font-extrabold">안전·준비물</h1>
        <p className="text-muted">바다는 날마다 달라요. 들어가기 전에 한 번 더 확인해 주세요.</p>
      </header>

      <div className="grid gap-4 md:grid-cols-3">
        {SECTIONS.map(({ icon: Icon, title, items }) => (
          <section key={title} className="space-y-3 rounded-card border border-line bg-surface p-5">
            <h2 className="flex items-center gap-2 font-bold">
              <Icon size={20} className="text-secondary" aria-hidden="true" /> {title}
            </h2>
            <ul className="list-disc space-y-1 pl-5 text-sm">
              {items.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          </section>
        ))}
      </div>

      <section className="space-y-3">
        <h2 className="flex items-center gap-2 text-lg font-bold">
          <Phone size={20} className="text-primary" aria-hidden="true" /> 응급 연락처
        </h2>
        <div className="grid gap-3 sm:grid-cols-2">
          {CONTACTS.map(({ label, desc }) => (
            <a
              key={label}
              href={`tel:${label}`}
              className="flex items-center gap-4 rounded-card bg-primary p-4 text-white hover:bg-primary-dark"
            >
              <span className="text-3xl font-extrabold">{label}</span>
              <span>{desc}</span>
            </a>
          ))}
        </div>
      </section>
    </div>
  );
}
