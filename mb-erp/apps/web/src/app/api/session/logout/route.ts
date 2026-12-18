import { NextResponse } from 'next/server';

export async function POST() {
  const res = NextResponse.json({ ok: true });
  res.cookies.delete('at');
  res.cookies.delete('rt');
  res.cookies.delete('mb_user');
  res.cookies.delete('mfa_pending');
  return res;
}
