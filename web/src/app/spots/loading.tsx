// 서버에서 명소를 받아 오는 동안 보이는 화면.
import { CardSkeletons } from "@/components/States";

export default function Loading() {
  return (
    <div className="space-y-4 pt-2">
      <div className="h-9 w-2/3 animate-pulse rounded bg-line" />
      <CardSkeletons />
    </div>
  );
}
