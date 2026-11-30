/**
 * Ponto único de saída das mensagens automáticas.
 * Envia pela Evolution e, só se o envio deu certo, grava no histórico —
 * assim a inbox mostra exatamente o que o cliente recebeu.
 */
import { sendText } from './waSend';
import { recordOutgoing } from './waService';

export interface SendAutoResult {
  ok: boolean;
  error?: string;
}

/**
 * Devolve o motivo da falha, não só um booleano. O `waSend` já extrai a
 * mensagem da Evolution com cuidado; engolir isso aqui deixava a tela com
 * "Falha ao enviar pela Evolution" e nada mais — sem saber se era instância
 * desconectada, número inexistente ou token vencido.
 */
export async function sendAuto(
  userId: string,
  phone: string,
  text: string,
  msgType: string
): Promise<SendAutoResult> {
  const result = await sendText(phone, text);
  if (!result.ok) {
    console.error(`[WA] Falha ao enviar ${msgType} para ${phone}: ${result.error}`);
    return { ok: false, error: result.error };
  }
  try {
    await recordOutgoing(userId, phone, text, msgType);
  } catch (err: any) {
    // Já foi entregue ao cliente; falhar aqui só perde histórico.
    console.error('[WA] Enviado mas não registrado:', err?.message || err);
  }
  return { ok: true };
}
