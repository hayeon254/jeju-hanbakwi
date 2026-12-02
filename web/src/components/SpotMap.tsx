"use client";

// 실제 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 SpotMapView 를 통해 불러옵니다.
// 점 하나하나에 번호와 짧은 이름을 붙여, 지도만 봐도 어디인지 알 수 있게 합니다.
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import Link from "next/link";
import { useEffect } from "react";
import { MapContainer, Marker, Popup, TileLayer, useMap } from "react-leaflet";
import { SpotVisual } from "./SpotVisual";

export type MapSpot = {
  id: number;
  title: string;
  label: string;
  lat: number;
  lng: number;
  experience: boolean; // 체험 마을·업체면 다른 색(주황)으로 찍습니다
  imageUrl: string | null; // 점을 누르면 뜨는 작은 창에 보여 줄 사진
  imageCredit: string | null; // 공개 라이선스 사진이라 사진과 함께 출처를 꼭 보여 줍니다
  oneLiner: string;
};

// 이름은 우리 데이터지만, HTML 로 넣으므로 꺾쇠 같은 글자는 바꿔 둡니다.
function escapeHtml(text: string) {
  return text.replace(/[&<>"']/g, (ch) => `&#${ch.charCodeAt(0)};`);
}

// Leaflet 기본 핀 이미지는 번들러에서 경로가 깨지기 쉬워서, CSS 로 그린 표시(divIcon)를 씁니다. 모양은 globals.css 의 .spot-marker
function markerIcon(number: number | null, label: string, selected: boolean, experience: boolean) {
  const mark = number == null ? "" : String(number);
  return L.divIcon({
    className: "", // Leaflet 기본 클래스(흰 네모)를 없앱니다
    html: `<div class="spot-marker${experience ? " is-experience" : ""}${selected ? " is-selected" : ""}"><span class="spot-marker__label">${escapeHtml(label)}</span><span class="spot-marker__dot">${mark}</span></div>`,
    iconSize: [0, 0],
    iconAnchor: [0, 0], // 위치는 CSS 에서 점 가운데가 좌표에 오도록 맞춥니다
    popupAnchor: [0, -14],
  });
}

// 점이 여러 개면 전부 보이도록 지도 범위를 맞춥니다.
function FitBounds({ spots }: { spots: MapSpot[] }) {
  const map = useMap();
  useEffect(() => {
    if (spots.length > 1) {
      map.fitBounds(
        spots.map((s) => [s.lat, s.lng] as [number, number]),
        { padding: [30, 30], maxZoom: 13 },
      );
    }
  }, [map, spots]);
  return null;
}

type Props = {
  spots: MapSpot[];
  /** 점 안에 1, 2, 3… 번호를 씁니다(spots 순서). 옆에 같은 번호 목록을 둘 때 씁니다. */
  numbered?: boolean;
  selectedId?: number;
  className?: string;
};

export default function SpotMap({ spots, numbered = false, selectedId, className = "" }: Props) {
  const first = spots[0];
  const center: [number, number] = spots.length === 1 && first ? [first.lat, first.lng] : [33.38, 126.55]; // 제주도 가운데
  const zoom = spots.length === 1 ? 13 : 9;

  return (
    // fadeAnimation 을 끕니다: 탭이 뒤에 있으면 흐려지는 효과가 멈춰 지도가 회색으로 남을 때가 있어서입니다.
    // scrollWheelZoom: 마우스 휠로 지도를 키우고 줄입니다(휴대폰은 두 손가락으로 벌리고 오므리기).
    <MapContainer
      center={center}
      zoom={zoom}
      scrollWheelZoom
      wheelPxPerZoomLevel={90}
      fadeAnimation={false}
      className={`z-0 rounded-card ${className}`}
    >
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      <FitBounds spots={spots} />
      {spots.map((spot, index) => (
        <Marker
          key={spot.id}
          position={[spot.lat, spot.lng]}
          icon={markerIcon(numbered ? index + 1 : null, spot.label, spot.id === selectedId, spot.experience)}
          title={spot.title}
        >
          {/* 점을 누르면 사진 · 이름 · 한 줄 소개 · 자세히 보기. 사진이 없으면 SpotVisual 이 대체 그림을 보여 줍니다. */}
          <Popup minWidth={220} maxWidth={240} className="spot-popup">
            <Link href={`/spots/${spot.id}`} className="block w-[220px] text-ink no-underline">
              <SpotVisual
                name={spot.title}
                src={spot.imageUrl}
                credit={spot.imageCredit}
                className="h-36 w-full rounded-lg"
                sizes="240px"
              />
              <strong className="mt-2 block text-sm">{spot.title}</strong>
              <span className="mt-0.5 line-clamp-2 block text-xs text-muted">{spot.oneLiner}</span>
              <span className="mt-1.5 inline-block text-xs font-semibold text-secondary underline">자세히 보기</span>
            </Link>
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
}
