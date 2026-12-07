"use client";
// 위치 고르기 지도 본체. 누른 곳이나 끌어 놓은 곳의 좌표를 부모에게 알려 줍니다.
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect } from "react";
import { MapContainer, Marker, TileLayer, useMap, useMapEvents } from "react-leaflet";

// 제주도 가운데. 아직 좌표가 없을 때 처음 보여 줄 곳입니다.
const JEJU_CENTER: [number, number] = [33.38, 126.55];
const JEJU_BOUNDS = L.latLngBounds([32.95, 126.0], [33.75, 127.1]);

// 기본 핀 그림은 번들러에서 경로가 깨지기 쉬워, 명소 지도와 같은 CSS 점(globals.css .spot-marker)을 씁니다.
const pin = L.divIcon({
  className: "",
  html: '<div class="spot-marker is-selected"><span class="spot-marker__label">여기</span><span class="spot-marker__dot"></span></div>',
  iconSize: [0, 0],
  iconAnchor: [0, 0],
});

function ClickToPick({ onPick }: { onPick: (lat: number, lng: number) => void }) {
  useMapEvents({ click: (e) => onPick(e.latlng.lat, e.latlng.lng) });
  return null;
}

// 칸에 숫자를 직접 고쳐 적었을 때도 지도가 그 점을 따라가게 합니다.
function FollowPoint({ point }: { point: [number, number] | null }) {
  const map = useMap();
  useEffect(() => {
    if (point && !map.getBounds().contains(point)) map.setView(point, Math.max(map.getZoom(), 15));
  }, [map, point]);
  return null;
}

type Props = { point: [number, number] | null; onPick: (lat: number, lng: number) => void };

export default function LocationPickerMap({ point, onPick }: Props) {
  return (
    <MapContainer
      center={point ?? JEJU_CENTER}
      zoom={point ? 16 : 10}
      maxZoom={18}
      scrollWheelZoom
      maxBounds={JEJU_BOUNDS}
      maxBoundsViscosity={1}
      fadeAnimation={false}
      className="z-0 h-64 rounded-card"
    >
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      <ClickToPick onPick={onPick} />
      <FollowPoint point={point} />
      {point && (
        <Marker
          position={point}
          icon={pin}
          draggable
          eventHandlers={{ dragend: (e) => { const p = (e.target as L.Marker).getLatLng(); onPick(p.lat, p.lng); } }}
        />
      )}
    </MapContainer>
  );
}
