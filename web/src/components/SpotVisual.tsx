// 사진 자리. 저작권을 확인한 사진이 아직 없어서 바다색 그라데이션과 이름으로 대신합니다.
// 사진이 생기면 이 컴포넌트 안만 <img> 로 바꾸면 카드·상세 화면이 함께 바뀝니다.
import { Waves } from "lucide-react";

export function SpotVisual({ name, className = "" }: { name: string; className?: string }) {
  return (
    <div
      className={`relative flex items-end overflow-hidden bg-gradient-to-br from-secondary to-sea p-3 text-white ${className}`}
      role="img"
      aria-label={`${name} (사진 준비 중)`}
    >
      <Waves size={64} className="absolute -right-2 -top-2 opacity-25" aria-hidden="true" />
      <span className="text-sm font-semibold opacity-90">사진 준비 중</span>
    </div>
  );
}
