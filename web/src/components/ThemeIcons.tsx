// lucide 에 없는 제주 바다 아이콘을 직접 그렸습니다. lucide 아이콘과 같은 모양(24칸, 둥근 선, 글자색)이라 섞어 써도 어울립니다.
// 앱 widgets/theme_icons.dart 에 같은 모양이 있습니다. 모양을 바꾸면 둘 다 고치세요.
import type { SVGProps } from "react";

type Props = { size?: number; strokeWidth?: number } & Omit<SVGProps<SVGSVGElement>, "width" | "height">;

function Base({ size = 24, strokeWidth = 2, children, ...rest }: Props & { children: React.ReactNode }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      {...rest}
    >
      {children}
    </svg>
  );
}

/** 스노클 마스크: 두 눈 유리 + 옆의 J 모양 숨대롱 + 아래 물결 */
export function SnorkelMask(props: Props) {
  return (
    <Base {...props}>
      <path d="M3 9.5A2.5 2.5 0 0 1 5.5 7h11A2.5 2.5 0 0 1 19 9.5v3a3 3 0 0 1-3 3h-2l-1.5-1.5h-3L8 15.5H6a3 3 0 0 1-3-3z" />
      <path d="M11 7v3" />
      <path d="M21 2.5V13a4.5 4.5 0 0 1-4.5 4.5H15" />
      <path d="M3 21q2-1.5 4 0t4 0t4 0" />
    </Base>
  );
}

/** 해녀: 동그란 얼굴, 이마 위에 올린 동그란 수경(빗금 = 유리 반짝임), 앞머리, 눈썹, 웃는 입 (사용자가 고른 "가" 시안) */
export function Haenyeo(props: Props) {
  return (
    <Base {...props}>
      <circle cx="12" cy="12.6" r="9.4" />
      <path d="M4.6 15.4Q5.2 10.6 9 9.6M15 9.6q3.8 1 4.4 5.8" />
      <ellipse cx="12" cy="7.4" rx="4.3" ry="3" />
      <path d="M10.3 9.2l2.6-3.4M12.9 9.6l1.6-2.1" />
      <path d="M8.4 12.9q1-.8 2 0M13.6 12.9q1-.8 2 0" />
      <path d="M9.4 14.6h.01M14.6 14.6h.01" />
      <path d="M10.9 17h2.2q-.2 1.6-1.1 1.6T10.9 17z" />
    </Base>
  );
}

/** 드라이브: 동글동글한 작은 자동차(옆모습), 창문 두 칸과 앞 전조등 점 (사용자가 고른 1번 시안) */
export function DriveCar(props: Props) {
  return (
    <Base {...props}>
      <path d="M4.6 17H3.4v-3.1a2.6 2.6 0 0 1 2-2.5l1.8-.5 2.4-4A2.6 2.6 0 0 1 11.8 5.6h1.6a2.6 2.6 0 0 1 2.1 1.1l2.9 4.1 1.5.5a2.2 2.2 0 0 1 1.5 2.1V17h-1.1" />
      <path d="M9.6 17h4.8" />
      <circle cx="7.1" cy="17" r="2.2" />
      <circle cx="16.9" cy="17" r="2.2" />
      <path d="M8.3 11h9.4M12.8 6v5" />
      <path d="M19.6 13.6h.01" />
    </Base>
  );
}

export type ThemeIcon = (props: Props) => React.ReactNode;
