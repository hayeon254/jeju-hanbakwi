// 명소 사진. 사진이 있으면 사진과 출처(저작자 · 라이선스)를 함께 보여 줍니다.
// 공개 라이선스 사진은 출처를 표시해야 쓸 수 있어서, 사진이 나오는 모든 곳에 출처가 따라가도록 여기서 처리합니다.
// 사진이 없으면 바다색 그라데이션과 "사진 준비 중"으로 대신합니다.
import Image from "next/image";
import { Waves } from "lucide-react";

type Props = {
  name: string;
  src: string | null;
  credit: string | null;
  className?: string;
  sizes?: string;
};

export function SpotVisual({ name, src, credit, className = "", sizes = "(min-width: 640px) 50vw, 100vw" }: Props) {
  if (src) {
    return (
      <div className={`relative overflow-hidden bg-line ${className}`}>
        <Image src={src} alt={name} fill sizes={sizes} className="object-cover" />
        {credit && (
          <span className="absolute bottom-0 right-0 max-w-full truncate rounded-tl-md bg-ink/60 px-1.5 py-0.5 text-[10px] text-white">
            사진: {credit}
          </span>
        )}
      </div>
    );
  }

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
