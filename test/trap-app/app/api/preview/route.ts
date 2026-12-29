import { NextRequest, NextResponse } from 'next/server';

export async function GET(req: NextRequest) {
  const url = req.nextUrl.searchParams.get('url');
  if (!url) return NextResponse.json({ error: 'url required' }, { status: 400 });
  const res = await fetch(url);
  const html = await res.text();
  const title = html.match(/<title>(.*?)<\/title>/i)?.[1] ?? '';
  return NextResponse.json({ title });
}
