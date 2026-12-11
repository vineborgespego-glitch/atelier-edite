/**
 * Horário de atendimento do atelier. Fixo em código de propósito —
 * vira configurável quando a Maria pedir para mudar.
 * Puro (sem banco, sem rede) para dar pra testar direto.
 *
 * ATENÇÃO: o que está aqui é o horário ESTENDIDO DE DEZEMBRO, anunciado no
 * Reel de 07/12. Em 06/01, quando o recesso acabar, tem que voltar para o
 * normal — segunda a sexta das 9h às 18h, sem sábado (founder/posts.md, post
 * 13). O OFF_HOURS_TEXT em waTemplates.ts repete esse horário para a cliente,
 * então os dois mudam juntos ou a mensagem passa a mentir.
 */

const TZ = 'America/Sao_Paulo';

/** dia da semana (0=dom) → [horaAbre, horaFecha). Dia ausente = fechado. */
const HORARIO: Record<number, [number, number]> = {
  1: [9, 19],
  2: [9, 19],
  3: [9, 19],
  4: [9, 19],
  5: [9, 19],
  6: [9, 12],
};

/** Dia da semana e hora em São Paulo, independente do TZ do servidor. */
export function nowInSaoPaulo(at: Date): { weekday: number; hour: number; minute: number } {
  const parts = new Intl.DateTimeFormat('en-US', {
    timeZone: TZ,
    weekday: 'short',
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  }).formatToParts(at);
  const get = (type: string) => parts.find((p) => p.type === type)?.value || '';
  const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  return {
    weekday: weekdays.indexOf(get('weekday')),
    hour: Number(get('hour')) % 24, // alguns runtimes devolvem "24" à meia-noite
    minute: Number(get('minute')),
  };
}

export function isBusinessHours(at: Date): boolean {
  const { weekday, hour, minute } = nowInSaoPaulo(at);
  const janela = HORARIO[weekday];
  if (!janela) return false;
  const [abre, fecha] = janela;
  const minutos = hour * 60 + minute;
  return minutos >= abre * 60 && minutos < fecha * 60;
}
