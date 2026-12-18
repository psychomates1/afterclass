export default async (req) => {
  if (req.method !== 'POST') return new Response('Method not allowed', { status: 405 });
  const key = process.env.OPENAI_API_KEY;
  if (!key) return Response.json({ error: 'OPENAI_API_KEY is not configured.' }, { status: 503 });
  try {
    const { type, topic, subject, semester } = await req.json();
    if (!topic || !subject || !type) return Response.json({ error: 'type, subject and topic are required.' }, { status: 400 });
    const prompt = `You are an academic psychology educator and editor. Create: ${type}. Subject: ${subject}. Semester: ${semester}. Topic/unit: ${topic}. Write a professional, detailed, student-friendly resource with clear headings, learning outcomes, definitions, theory, examples, applications, limitations, critical thinking, mark-appropriate practice questions and model answers where appropriate. Use accurate, established psychology. Do not invent authors, studies, DOI numbers, books or citations. If a source cannot be verified, explicitly mark it for editorial verification. Distinguish established findings from theoretical debate. Do not diagnose people or present educational material as clinical advice. Output well-structured Markdown.`;
    const response = await fetch('https://api.openai.com/v1/responses', { method: 'POST', headers: { 'Authorization': `Bearer ${key}`, 'Content-Type': 'application/json' }, body: JSON.stringify({ model: process.env.OPENAI_MODEL || 'gpt-4.1-mini', input: prompt, max_output_tokens: 7000 }) });
    if (!response.ok) return Response.json({ error: 'AI provider request failed.', detail: await response.text() }, { status: 502 });
    const data = await response.json();
    const content = (data.output || []).flatMap(x => x.content || []).filter(x => x.type === 'output_text').map(x => x.text).join('\n');
    return Response.json({ content });
  } catch (e) { return Response.json({ error: 'Unable to generate content.' }, { status: 500 }); }
};
