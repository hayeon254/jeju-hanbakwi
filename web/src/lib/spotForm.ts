// 관리자 명소 폼의 계산(화면 없이 테스트합니다): 빈 폼 · 명소 → 폼 · 폼 → 서버로 보낼 본문 · 입력 확인.
// 폼 칸은 입력 상자에 맞게 글자로 들고 있다가, 보낼 때 서버 모양(docs/api.md 의 POST·PATCH /admin/spots)으로 바꿉니다.
import type { AdminSpot, Level } from "./types";

/** 편의시설 칸: "true" = 있음, "" = 확인 필요(null). 없다고 적힌 자료는 아직 없어 "없음"은 고르지 않습니다(docs/api.md). */
export type AmenityValue = "true" | "";

export const AMENITY_FIELDS = [
  ["has_parking", "주차장"],
  ["has_toilet", "화장실"],
  ["has_shower", "샤워시설"],
  ["has_store", "편의점·매점"],
] as const;
type AmenityKey = (typeof AMENITY_FIELDS)[number][0];

export type SpotFormValues = {
  title: string;
  category: string;
  area: string;
  side: string;
  address: string;
  lat: string;
  lng: string;
  one_liner: string;
  overview: string;
  level: Level;
  official_beach: boolean;
  theme_tags: string[];
  companions: string[];
  purposes: string[];
  water_type: string; // "" = 물에 들어가지 않는 곳(null)
  amenity_note: string;
  image_url: string;
  image_credit: string;
  image_source_url: string;
} & Record<AmenityKey, AmenityValue>;

export function emptyForm(): SpotFormValues {
  return {
    title: "", category: "", area: "", side: "", address: "", lat: "", lng: "",
    one_liner: "", overview: "", level: "beginner", official_beach: false,
    theme_tags: [], companions: [], purposes: [], water_type: "",
    has_parking: "", has_toilet: "", has_shower: "", has_store: "", amenity_note: "",
    image_url: "", image_credit: "", image_source_url: "",
  };
}

export function formFromSpot(spot: AdminSpot): SpotFormValues {
  return {
    title: spot.title, category: spot.category, area: spot.area, side: spot.side, address: spot.address,
    lat: spot.lat === null ? "" : String(spot.lat), lng: spot.lng === null ? "" : String(spot.lng),
    one_liner: spot.one_liner, overview: spot.overview, level: spot.level, official_beach: spot.official_beach,
    theme_tags: [...spot.theme_tags], companions: [...spot.companions], purposes: [...spot.purposes],
    water_type: spot.water_type ?? "",
    has_parking: spot.has_parking ? "true" : "", has_toilet: spot.has_toilet ? "true" : "",
    has_shower: spot.has_shower ? "true" : "", has_store: spot.has_store ? "true" : "",
    amenity_note: spot.amenity_note,
    image_url: spot.image_url ?? "", image_credit: spot.image_credit ?? "", image_source_url: spot.image_source_url ?? "",
  };
}

const orNull = (text: string) => (text.trim() === "" ? null : text.trim());
const numberOrNull = (text: string) => (text.trim() === "" ? null : Number(text));

/** 서버로 보낼 전체 본문. 빈 칸은 서버가 "없음"으로 알아듣는 값(null · 빈 글자)으로 바꿉니다. */
export function toBody(values: SpotFormValues): Record<string, unknown> {
  const body: Record<string, unknown> = {
    title: values.title.trim(), category: values.category, area: values.area, side: values.side,
    address: values.address.trim(), lat: numberOrNull(values.lat), lng: numberOrNull(values.lng),
    one_liner: values.one_liner.trim(), overview: values.overview.trim(),
    level: values.level, official_beach: values.official_beach,
    theme_tags: values.theme_tags, companions: values.companions, purposes: values.purposes,
    water_type: values.water_type || null, amenity_note: values.amenity_note.trim(),
    image_url: orNull(values.image_url), image_credit: orNull(values.image_credit), image_source_url: orNull(values.image_source_url),
  };
  for (const [key] of AMENITY_FIELDS) body[key] = values[key] === "true" ? true : null;
  return body;
}

/** 수정할 때는 바뀐 칸만 보냅니다. 다른 사람이 그사이 고친 칸을 덮어쓰지 않게 하려는 것입니다. */
export function patchBody(original: AdminSpot, values: SpotFormValues): Record<string, unknown> {
  const body = toBody(values);
  const before = original as unknown as Record<string, unknown>;
  return Object.fromEntries(Object.entries(body).filter(([key, value]) => JSON.stringify(value) !== JSON.stringify(before[key] ?? null)));
}

/** 보내기 전에 화면에서 먼저 확인합니다. 문제가 없으면 null. (같은 검사를 서버도 합니다) */
export function validateForm(values: SpotFormValues): string | null {
  if (!values.title.trim()) return "이름을 적어 주세요.";
  if (!values.category) return "분류를 골라 주세요.";
  if (!values.area) return "제주시·서귀포시를 골라 주세요.";
  if (!values.side) return "서쪽·동쪽을 골라 주세요.";
  const lat = numberOrNull(values.lat);
  const lng = numberOrNull(values.lng);
  if ((lat === null) !== (lng === null)) return "위도와 경도는 함께 적거나 함께 비워 주세요.";
  if (lat !== null && (Number.isNaN(lat) || lat < 32.5 || lat > 34.5)) return "위도는 제주 근처(32.5~34.5)여야 해요.";
  if (lng !== null && (Number.isNaN(lng) || lng < 125.5 || lng > 127.5)) return "경도는 제주 근처(125.5~127.5)여야 해요.";
  const photo = values.image_url.trim();
  if (photo && !/^https:\/\/\S+$/.test(photo) && !/^\/photos\/[\w-]+(\/[\w-]+)*\.(jpg|jpeg|png|webp)$/.test(photo)) {
    return "사진 주소는 https:// 로 시작하거나 /photos/파일.jpg 모양이어야 해요.";
  }
  const source = values.image_source_url.trim();
  if (source && !source.startsWith("https://")) return "사진 출처 주소는 https:// 로 시작해야 해요.";
  return null;
}

/** 목록 칸(꼬리표)에서 하나를 넣거나 뺍니다. */
export function toggle(list: string[], item: string): string[] {
  return list.includes(item) ? list.filter((x) => x !== item) : [...list, item];
}

/** 지도에서 고른 점 → 위도·경도 칸에 넣을 글자. 소수 4자리(약 10m)면 명소 위치로 충분합니다. */
export function pickedPoint(lat: number, lng: number): { lat: string; lng: string } {
  return { lat: lat.toFixed(4), lng: lng.toFixed(4) };
}

/** 위도·경도 칸 → 지도에 찍을 점. 비었거나 숫자가 아니면 null(점을 찍지 않음). */
export function formPoint(values: Pick<SpotFormValues, "lat" | "lng">): [number, number] | null {
  const lat = numberOrNull(values.lat);
  const lng = numberOrNull(values.lng);
  if (lat === null || lng === null || Number.isNaN(lat) || Number.isNaN(lng)) return null;
  return [lat, lng];
}
