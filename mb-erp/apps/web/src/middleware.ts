import { NextRequest, NextResponse } from 'next/server';

const ADMIN_ROLES = new Set(['OWNER', 'ACCOUNTS', 'PM']);

export function middleware(req: NextRequest) {
  const { pathname } = req.nextUrl;
  const accessToken = req.cookies.get('at')?.value;
  const userRaw = req.cookies.get('mb_user')?.value;

  const isPublic =
    pathname.startsWith('/login') ||
    pathname.startsWith('/vendor/login') ||
    pathname.startsWith('/contractor/login') ||
    pathname.startsWith('/api/session');

  if (!isPublic && !accessToken) {
    return NextResponse.redirect(new URL('/login', req.url));
  }

  if (accessToken && userRaw) {
    try {
      const user = JSON.parse(userRaw) as { role?: string };
      if (pathname === '/login' || pathname === '/login/mfa') {
        if (user.role && ADMIN_ROLES.has(user.role)) {
          return NextResponse.redirect(new URL('/', req.url));
        }
        if (user.role === 'VENDOR') {
          return NextResponse.redirect(new URL('/vendor', req.url));
        }
        if (user.role === 'CONTRACTOR') {
          return NextResponse.redirect(new URL('/contractor', req.url));
        }
      }
    } catch {
      // Ignore malformed cookie and allow navigation
    }
  }

  return NextResponse.next();
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico).*)'],
};
