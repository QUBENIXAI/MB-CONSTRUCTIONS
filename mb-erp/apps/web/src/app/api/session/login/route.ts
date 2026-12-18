import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(4),
});

const DEMO_USERS: Record<string, { id: string; name: string; role: 'OWNER' | 'ACCOUNTS' | 'PM' }> = {
  'owner@mbconstructions.in': { id: 'usr_owner', name: 'Manoj Behera (Owner)', role: 'OWNER' },
  'accounts@mbconstructions.in': { id: 'usr_accounts', name: 'Ramesh Panda (Accounts)', role: 'ACCOUNTS' },
  'pm@mbconstructions.in': { id: 'usr_pm', name: 'Suresh Nayak (PM)', role: 'PM' },
};

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const parsed = loginSchema.safeParse(body);
    if (!parsed.success) {
      return NextResponse.json({ message: 'Invalid email or password format' }, { status: 400 });
    }

    const apiUrl = process.env.API_URL;
    if (apiUrl) {
      try {
        const upstream = await fetch(`${apiUrl}/auth/login`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(parsed.data),
        });
        if (upstream.ok) {
          const data = await upstream.json();
          const res = NextResponse.json({ mfaRequired: true, challengeToken: data.challengeToken ?? 'pending-mfa' });
          res.cookies.set('mfa_pending', JSON.stringify({ email: parsed.data.email, challengeToken: data.challengeToken }), {
            httpOnly: true,
            sameSite: 'lax',
            path: '/',
            maxAge: 300,
          });
          return res;
        }
      } catch {
        // Fall through to local preview auth when API is offline
      }
    }

    const user = DEMO_USERS[parsed.data.email.toLowerCase()] ?? {
      id: 'usr_owner',
      name: 'Manoj Behera (Owner)',
      role: 'OWNER' as const,
    };

    const res = NextResponse.json({ mfaRequired: true, email: parsed.data.email, role: user.role });
    res.cookies.set('mfa_pending', JSON.stringify({ email: parsed.data.email, ...user }), {
      httpOnly: true,
      sameSite: 'lax',
      path: '/',
      maxAge: 300,
    });
    return res;
  } catch {
    return NextResponse.json({ message: 'Unable to process login' }, { status: 500 });
  }
}
