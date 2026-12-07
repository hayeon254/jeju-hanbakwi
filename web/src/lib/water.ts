// 물놀이 명소를 고르고 찾는 순수 함수. 화면 없이 테스트할 수 있게 여기에 모았습니다.
// 선택지는 서버의 api/constants.py (GET /meta) 와 같은 이름을 씁니다.
import type { Level, Spot } from "./types";

export const LEVEL_LABEL: Record<Level, string> = {
  beginner: "초보",
  intermediate: "중급",
  advanced: "상급",
};

export const CITIES = ["제주시", "서귀포시"] as const;

export const THEMES = ["해수욕", "스노쿨링", "아이와", "주차 편한", "해녀 체험", "카약·배 체험", "낚시 체험", "바다 풍경", "드라이브"];

/** 드라이브(해안도로)의 종류 이름. 물에 들어가는 곳이 아니라 난이도·수심·안전 요원 칸을 보여 주지 않습니다. */
export const DRIVE_CATEGORY = "해안 드라이브";

/** 해안도로(드라이브)인가. 지도에서 다른 색 점으로 찍고, 물놀이 칸을 숨기는 데 씁니다. */
export function isDrive(spot: Pick<Spot, "category">): boolean {
  return spot.category === DRIVE_CATEGORY;
}

/**
 * 물에 들어가지 않는 곳인가(해안도로, 산방산·광치기해변 같은 바다 풍경).
 * 서버가 물 종류(water_type)를 비워 보내는 곳이라, 난이도·수심·안전 요원 칸을 숨기는 데 씁니다.
 */
export function isDry(spot: Pick<Spot, "category" | "water_type">): boolean {
  return isDrive(spot) || spot.water_type == null;
}

export type SpotFilter = { city?: string; theme?: string; query?: string };

/** 지역·테마·검색어를 모두 만족하는 명소만 남깁니다. 비어 있는 조건은 건너뜁니다. */
/** 명소 목록은 한 번에 이만큼만 그리고, "더 보기"를 누를 때마다 이만큼 더 보여 줍니다. */
export const LIST_STEP = 20;

/** "더 보기"를 누른 뒤 보여 줄 개수. 전체보다 많아지지 않습니다. */
export function nextShown(shown: number, total: number, step = LIST_STEP): number {
  return Math.min(shown + step, total);
}

export function filterSpots(spots: Spot[], filter: SpotFilter): Spot[] {
  const query = filter.query?.trim().toLowerCase() ?? "";
  return spots.filter((spot) => {
    if (filter.city && spot.area !== filter.city) return false;
    if (filter.theme && !spot.theme_tags.includes(filter.theme)) return false;
    if (query) {
      // 이름뿐 아니라 주소·해안·할 수 있는 물놀이·테마로도 찾을 수 있게 합니다. ("애월", "스노클링", "스노쿨링" 등)
      const text = [spot.title, spot.address, spot.coast, spot.category, ...spot.activities, ...spot.theme_tags]
        .join(" ")
        .toLowerCase();
      if (!text.includes(query)) return false;
    }
    return true;
  });
}

/** 주소의 [id] 글자를 서버 번호로 바꿉니다. 숫자가 아니면 null. */
export function parseId(value: string): number | null {
  return /^\d+$/.test(value) ? Number(value) : null;
}

/** 주소 쿼리에서 받은 값이 여러 개일 수 있어(?theme=a&theme=b) 첫 번째 글자 하나로 맞춥니다. */
export function firstParam(value: string | string[] | undefined): string | undefined {
  return Array.isArray(value) ? value[0] : value;
}

/** 목록 화면 주소를 만듭니다. 빈 값은 주소에 넣지 않습니다. */
export function listHref(filter: SpotFilter): string {
  const params = new URLSearchParams();
  if (filter.city) params.set("city", filter.city);
  if (filter.theme) params.set("theme", filter.theme);
  if (filter.query?.trim()) params.set("q", filter.query.trim());
  const text = params.toString();
  return text ? `/spots?${text}` : "/spots";
}

/** 지도에 찍을 수 있는(좌표가 있는) 명소만. */
export function withCoords(spots: Spot[]): (Spot & { lat: number; lng: number })[] {
  return spots.filter((spot): spot is Spot & { lat: number; lng: number } => spot.lat != null && spot.lng != null);
}

/** 홈 "많이 찾는 곳" 아래에 쓰는 출처 안내. */
export const POPULARITY_NOTE =
  "한국관광 데이터랩 인기 관광지 Top100 의 T map 내비게이션 검색 건수(2025년 1~12월) 순서예요. 순위권 밖인 곳은 뒤에 와요.";

/** 검색 건수가 많은 순서. 건수가 없는(순위권 밖) 곳은 뒤로, 그 안에서는 원래 순서(id)대로 둡니다. */
export function byPopularity<T extends Pick<Spot, "id" | "search_count">>(spots: T[]): T[] {
  return [...spots].sort((a, b) => (b.search_count ?? -1) - (a.search_count ?? -1) || a.id - b.id);
}

/** 지도 점 위에 쓸 짧은 이름. 괄호 속 설명과 "해수욕장"을 떼어 냅니다. ("김녕해수욕장" → "김녕") */
export function shortName(title: string): string {
  const name = title.replace(/\s*\(.*?\)\s*/g, "").replace(/해수욕장$/, "").trim();
  return name || title;
}

/** 검색 건수를 짧게: 121832 → "12.2만", 8091 → "8,091". 카드에 "내비 검색 12.2만 건"처럼 씁니다. */
export function formatCount(count: number): string {
  if (count >= 10000) return `${(Math.round(count / 1000) / 10).toLocaleString("ko-KR")}만`;
  return count.toLocaleString("ko-KR");
}

/** 카드 사진 위 작은 꼬리표. 체험이면 "체험", 해안도로면 "드라이브", 지정 해수욕장이면 "지정 해수욕장", 아니면 없음. */
export function cardBadge(spot: Pick<Spot, "category" | "official_beach">): string | null {
  if (spot.category === "물놀이 체험") return "체험";
  if (isDrive(spot)) return "드라이브";
  if (spot.official_beach) return "지정 해수욕장";
  return null;
}

/** 한국 시각으로 지금 몇 월인지(1~12). 서버가 외국 시간대에서 돌아도 제주 기준 달을 씁니다. */
export function koreaMonth(date = new Date()): number {
  return Number(new Intl.DateTimeFormat("en-US", { timeZone: "Asia/Seoul", month: "numeric" }).format(date));
}

/**
 * 카드에 붙일 "개장 철" 한 줄. season 글자("6월 말~8월 말 무렵 개장", "4~10월 09:00~18:00")의 맨 앞 달 범위만 읽습니다.
 * 연중 여는 곳이나 달을 읽을 수 없는 곳은 null(표시 안 함). 날짜는 해마다 바뀌어 "철"이라고만 씁니다.
 */
export function seasonNote(spot: Pick<Spot, "season" | "official_beach">, month: number): { text: string; now: boolean } | null {
  const match = /^(\d{1,2})월?\s*(?:초|중순|말)?\s*~\s*(\d{1,2})월/.exec(spot.season.trim());
  if (!match) return null;
  const from = Number(match[1]);
  const to = Number(match[2]);
  const now = from <= to ? month >= from && month <= to : month >= from || month <= to;
  const word = spot.official_beach ? "개장" : "이용";
  return now ? { text: `지금 ${word} 철`, now } : { text: `${word} ${from}~${to}월`, now };
}

/** 두 좌표 사이 거리(km). 제주 안 거리는 지구를 평면처럼 셈해도 오차가 1% 안팎이라 충분합니다. */
export function distanceKm(a: { lat: number; lng: number }, b: { lat: number; lng: number }): number {
  const dy = ((b.lat - a.lat) * Math.PI) / 180;
  const dx = (((b.lng - a.lng) * Math.PI) / 180) * Math.cos((a.lat * Math.PI) / 180);
  return 6371 * Math.hypot(dx, dy);
}

/** 내 위치에서 가까운 순서. 좌표가 없는 곳은 거리를 알 수 없어 맨 뒤로 보냅니다. */
export function sortByDistance(spots: Spot[], here: { lat: number; lng: number }): { spot: Spot; km: number | null }[] {
  return spots
    .map((spot) => ({ spot, km: spot.lat != null && spot.lng != null ? distanceKm(here, { lat: spot.lat, lng: spot.lng }) : null }))
    .sort((a, b) => (a.km ?? Infinity) - (b.km ?? Infinity));
}

/** 거리 글자: 1km 안은 m, 그 밖은 소수 한 자리 km. */
export function formatDistance(km: number): string {
  return km < 1 ? `${Math.round(km * 1000)}m` : `${km.toFixed(1)}km`;
}
