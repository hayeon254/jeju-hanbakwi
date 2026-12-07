"use client";
// 관리자 폼의 "지도에서 위치 고르기". Leaflet 은 브라우저에서만 돌아서 dynamic 으로 불러옵니다(SpotMapView 와 같은 방식).
// 숫자만 보고 좌표를 넣으면 호텔·주차장 자리가 들어가도 알아채기 어려워, 저장 전에 지도로 눈으로 확인하게 합니다.
import dynamic from "next/dynamic";

const LocationPickerMap = dynamic(() => import("./LocationPickerMap"), {
  ssr: false,
  loading: () => (
    <div role="status" className="flex h-64 items-center justify-center rounded-card bg-sea-pale text-sm text-muted">
      지도를 불러오는 중이에요...
    </div>
  ),
});

type Props = { point: [number, number] | null; onPick: (lat: number, lng: number) => void };

export function LocationPicker({ point, onPick }: Props) {
  return (
    <div className="sm:col-span-2">
      <p className="mb-1 text-sm font-semibold">지도에서 위치 고르기</p>
      <p className="mb-2 text-xs text-muted">지도를 누르거나 점을 끌어 옮기면 위도·경도 칸이 바뀌어요. 해변·포구 위에 있는지 확인해 주세요.</p>
      <div role="region" aria-label="위치 고르기 지도">
        <LocationPickerMap point={point} onPick={onPick} />
      </div>
    </div>
  );
}
