"use client";
// 구글 로그인 상태(토큰·이메일)와 로그인·로그아웃. Supabase 는 로그인에만 씁니다(데이터는 우리 서버로).
// 설정 값(NEXT_PUBLIC_SUPABASE_URL·ANON_KEY)이 없으면 configured=false → 화면은 "로그인 준비 중" 안내만 보여 줍니다.
import { useCallback, useEffect, useState } from "react";
import type { Session } from "@supabase/supabase-js";
import { getSupabase, supabaseConfigured } from "@/lib/supabase";

export function useLogin() {
  const [session, setSession] = useState<Session | null>(null);
  // 설정이 없으면 확인할 세션도 없으므로 처음부터 loading=false
  const [loading, setLoading] = useState(supabaseConfigured);

  useEffect(() => {
    const supabase = getSupabase();
    if (!supabase) return;
    // 처음 열 때의 세션(구글에서 돌아온 직후 주소의 토큰도 여기서 처리됩니다)
    supabase.auth.getSession().then(({ data }) => {
      setSession(data.session);
      setLoading(false);
    });
    // 로그인·로그아웃·토큰 갱신이 일어날 때마다 알려 줍니다.
    const { data } = supabase.auth.onAuthStateChange((_event, next) => setSession(next));
    return () => data.subscription.unsubscribe();
  }, []);

  /** 구글로 로그인하고 지금 화면으로 돌아옵니다. 이 주소가 Supabase 의 Redirect URLs 에 있어야 합니다. */
  const signIn = useCallback(async () => {
    const supabase = getSupabase();
    if (!supabase) return;
    await supabase.auth.signInWithOAuth({
      provider: "google",
      options: { redirectTo: window.location.origin + window.location.pathname },
    });
  }, []);

  const signOut = useCallback(async () => {
    const supabase = getSupabase();
    if (!supabase) return;
    const { error } = await supabase.auth.signOut();
    // Supabase 에 닿지 못해도 이 기기에 남은 로그인 정보는 지웁니다(눌렀는데 그대로인 일이 없게).
    if (error) await supabase.auth.signOut({ scope: "local" });
  }, []);

  return {
    configured: supabaseConfigured,
    loading,
    email: session?.user.email ?? null,
    token: session?.access_token ?? null,
    signIn,
    signOut,
  };
}
