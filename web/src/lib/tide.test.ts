import { describe, expect, it } from "vitest";
import { koreaTime, nextTide, seaAreaFor } from "./tide";
import type { SeaArea } from "./types";

const area = (name: string) => ({ area: name, tides: [] }) as unknown as SeaArea;

describe("오늘 물때", () => {
  it("서귀포시 명소는 서귀포 앞바다, 제주시 명소는 제주시 앞바다", () => {
    const areas = [area("제주시 앞바다"), area("서귀포 앞바다")];
    expect(seaAreaFor({ area: "서귀포시" }, areas)?.area).toBe("서귀포 앞바다");
    expect(seaAreaFor({ area: "제주시" }, areas)?.area).toBe("제주시 앞바다");
    expect(seaAreaFor({ area: "제주시" }, [])).toBeNull();
  });
  it("지금 뒤의 첫 물때를 고르고, 없으면 null", () => {
    const tides = [{ time: "03:10" }, { time: "09:20" }, { time: "15:40" }, { time: "21:50" }];
    expect(nextTide(tides, "10:00")?.time).toBe("15:40");
    expect(nextTide(tides, "22:00")).toBeNull();
  });
  it("한국 시각으로 시:분을 쓴다", () => {
    expect(koreaTime(new Date("2026-12-07T05:07:00Z"))).toBe("14:07");
  });
});
