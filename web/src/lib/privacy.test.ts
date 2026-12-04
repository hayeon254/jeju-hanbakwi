import { describe, expect, it } from "vitest";
import { CONSENT_STORAGE, clearConsent, hasConsent, saveConsent, PRIVACY_VERSION, type ConsentStorage } from "./privacy";

function fakeStorage(initial: Record<string, string> = {}): ConsentStorage & { data: Record<string, string> } {
  const data = { ...initial };
  return {
    data,
    getItem: (k) => (k in data ? data[k] : null),
    setItem: (k, v) => {
      data[k] = v;
    },
    removeItem: (k) => {
      delete data[k];
    },
  };
}

const broken: ConsentStorage = {
  getItem: () => {
    throw new Error("막힘");
  },
  setItem: () => {
    throw new Error("막힘");
  },
  removeItem: () => {
    throw new Error("막힘");
  },
};

describe("동의 기록", () => {
  it("처음에는 동의 안 함", () => {
    expect(hasConsent(fakeStorage())).toBe(false);
  });

  it("저장하면 지금 버전과 시각이 남고 동의함", () => {
    const s = fakeStorage();
    expect(saveConsent(s, new Date("2026-12-04T01:02:03Z"))).toBe(true);
    expect(JSON.parse(s.data[CONSENT_STORAGE])).toEqual({ version: PRIVACY_VERSION, agreedAt: "2026-12-04T01:02:03.000Z" });
    expect(hasConsent(s)).toBe(true);
  });

  it("예전 버전에 동의했으면 다시 동의해야 함", () => {
    const s = fakeStorage({ [CONSENT_STORAGE]: JSON.stringify({ version: "2000-01-01" }) });
    expect(hasConsent(s)).toBe(false);
  });

  it("깨진 값·저장소 오류는 동의 안 함으로", () => {
    expect(hasConsent(fakeStorage({ [CONSENT_STORAGE]: "{깨짐" }))).toBe(false);
    expect(hasConsent(broken)).toBe(false);
    expect(saveConsent(broken)).toBe(false);
    expect(() => clearConsent(broken)).not.toThrow();
  });

  it("지우면 동의 안 함", () => {
    const s = fakeStorage();
    saveConsent(s);
    clearConsent(s);
    expect(hasConsent(s)).toBe(false);
  });
});
