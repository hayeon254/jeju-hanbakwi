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

/** 해녀: 물안경 쓴 머리가 물 위로 나오고, 옆에 물에 반쯤 뜬 둥근 테왁(해녀가 붙잡는 부표) */
export function Haenyeo(props: Props) {
  return (
    <Base {...props}>
      <circle cx="7" cy="9.6" r="3.6" />
      <rect x="4.2" y="8.2" width="5.6" height="2.6" rx="1.3" />
      <path d="M13 14a4 4 0 0 1 8 0" />
      <path d="M13.6 12h6.8" />
      <path d="M10.4 12.3l2.8.5" />
      <path d="M2 14.5q2.25-1.5 4.5 0t4.5 0t4.5 0t4.5 0" />
      <path d="M4 19q2-1.4 4 0t4 0t4 0" />
    </Base>
  );
}

export type ThemeIcon = (props: Props) => React.ReactNode;
