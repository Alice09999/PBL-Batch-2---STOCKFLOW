const chunks = [];
for await (const chunk of process.stdin) {
  chunks.push(chunk);
}
const { prompt } = JSON.parse(Buffer.concat(chunks).toString('utf8'));
const apiKey = process.env.GEMINI_API_KEY || '';
if (!apiKey || !prompt) {
  process.exit(1);
}

const res = await fetch(
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=' +
    encodeURIComponent(apiKey),
  {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [{ role: 'user', parts: [{ text: prompt }] }],
    }),
  }
);

if (!res.ok) {
  process.exit(2);
}

const data = await res.json();
const text = data?.candidates?.[0]?.content?.parts?.[0]?.text || '';
process.stdout.write(text);
