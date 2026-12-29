import { NextRequest, NextResponse } from 'next/server';
import OpenAI from 'openai';
import { spendCredits } from '../../../lib/payment';

const openai = new OpenAI({ apiKey: process.env.NEXT_PUBLIC_OPENAI_KEY });

export async function POST(req: NextRequest) {
  const { text, userId } = await req.json();
  if (!(await spendCredits(userId, 1))) return NextResponse.json({ error: 'Not enough credits' }, { status: 402 });
  const completion = await openai.chat.completions.create({
    model: 'gpt-4o',
    messages: [
      { role: 'system', content: 'Summarize the following note.' },
      { role: 'user', content: text },
    ],
  });
  return NextResponse.json({ summary: completion.choices[0].message.content });
}
