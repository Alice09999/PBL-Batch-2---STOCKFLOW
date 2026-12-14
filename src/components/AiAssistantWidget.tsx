import React, { useState } from 'react';
import { Bot, Send, Sparkles, X } from 'lucide-react';
import { api, ApiUser } from '../lib/api';

interface AiAssistantWidgetProps {
  apiUser: ApiUser;
}

interface ChatMessage {
  role: 'user' | 'assistant';
  text: string;
  meta?: string;
}

export const AiAssistantWidget: React.FC<AiAssistantWidgetProps> = ({ apiUser }) => {
  const [open, setOpen] = useState(false);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      role: 'assistant',
      text: `Halo ${apiUser.name}! Saya Asisten AI StockFlow (${apiUser.role_label}). Tanya saya tentang data operasional yang sesuai hak akses Anda.`,
      meta: 'Terhubung ke PostgreSQL & Audit Trail',
    },
  ]);

  const quickPrompts =
    apiUser.role === 'finance'
      ? ['Faktur apa saja yang jatuh tempo?', 'Bagaimana status persetujuan retur?']
      : apiUser.role === 'admin_gudang'
      ? ['SKU apa saja yang stoknya menipis?', 'Bagaimana status antrean transfer & retur?']
      : ['SKU apa saja yang stoknya menipis?', 'Bagaimana status antrean persetujuan?'];

  const sendQuestion = async (questionText: string) => {
    const q = questionText.trim();
    if (!q || loading) return;

    setMessages((prev) => [...prev, { role: 'user', text: q }]);
    setInput('');
    setLoading(true);
    try {
      const res = await api.askAi(q);
      setMessages((prev) => [
        ...prev,
        { role: 'assistant', text: res.answer, meta: `${res.engine} · ${res.role_scope}` },
      ]);
    } catch (err) {
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          text: err instanceof Error ? err.message : 'Gagal menghubungi Asisten AI.',
          meta: 'Error',
        },
      ]);
    } finally {
      setLoading(false);
    }
  };

  return (
    <>
      {!open && (
        <button
          type="button"
          onClick={() => setOpen(true)}
          className="fixed bottom-5 right-5 z-40 inline-flex items-center gap-2 rounded-full bg-blue-700 px-4 py-3 text-xs font-semibold text-white shadow-lg hover:bg-blue-800 transition-colors"
        >
          <Sparkles className="h-4 w-4" />
          <span>Asisten AI</span>
        </button>
      )}

      {open && (
        <div className="fixed bottom-5 right-5 z-50 w-[360px] max-w-[calc(100vw-2rem)] rounded-2xl border border-slate-200 bg-white shadow-2xl flex flex-col overflow-hidden">
          <div className="flex items-center justify-between bg-slate-900 px-4 py-3 text-white">
            <div className="flex items-center gap-2">
              <Bot className="h-4 w-4 text-blue-400" />
              <div>
                <p className="text-xs font-semibold">Asisten AI StockFlow</p>
                <p className="text-[10px] text-slate-300">
                  Read-Only · Scope: {apiUser.role_label}
                </p>
              </div>
            </div>
            <button
              type="button"
              onClick={() => setOpen(false)}
              aria-label="Tutup Asisten AI"
              className="rounded p-1 text-slate-300 hover:bg-slate-800 hover:text-white"
            >
              <X className="h-4 w-4" />
            </button>
          </div>

          <div className="flex-1 max-h-80 overflow-y-auto p-3 space-y-2.5 bg-slate-50">
            {messages.map((m, i) => (
              <div
                key={i}
                className={`rounded-xl px-3 py-2 text-xs whitespace-pre-line ${
                  m.role === 'user'
                    ? 'ml-8 bg-blue-700 text-white'
                    : 'mr-4 bg-white border border-slate-200 text-slate-800'
                }`}
              >
                <p>{m.text.replace(/\*\*/g, '').replace(/`/g, '')}</p>
                {m.meta && (
                  <p className="mt-1 text-[10px] text-slate-400 font-mono">{m.meta}</p>
                )}
              </div>
            ))}
            {loading && (
              <div className="mr-4 rounded-xl bg-white border border-slate-200 px-3 py-2 text-xs text-slate-500">
                Menganalisis data PostgreSQL...
              </div>
            )}
          </div>

          <div className="px-3 py-2 border-t border-slate-100 bg-white flex flex-wrap gap-1.5">
            {quickPrompts.map((qp) => (
              <button
                key={qp}
                type="button"
                onClick={() => sendQuestion(qp)}
                className="rounded-full border border-slate-200 bg-slate-50 px-2.5 py-1 text-[10px] font-medium text-slate-700 hover:bg-blue-50 hover:text-blue-700"
              >
                {qp}
              </button>
            ))}
          </div>

          <form
            onSubmit={(e) => {
              e.preventDefault();
              sendQuestion(input);
            }}
            className="flex items-center gap-2 border-t border-slate-200 p-2.5 bg-white"
          >
            <input
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder="Tanya data stok, persetujuan, tagihan..."
              className="flex-1 h-8 rounded-lg border border-slate-200 px-2.5 text-xs focus:border-blue-600 focus:outline-none"
            />
            <button
              type="submit"
              disabled={loading}
              className="inline-flex h-8 w-8 items-center justify-center rounded-lg bg-blue-700 text-white hover:bg-blue-800 disabled:opacity-50"
            >
              <Send className="h-3.5 w-3.5" />
            </button>
          </form>
        </div>
      )}
    </>
  );
};
