/**
 * Check da montagem do número enviado à Evolution.
 * Roda com: npx tsx src/services/waSend.test.ts
 *
 * Existe porque foi exatamente aqui que o envio quebrava: telefone do cadastro
 * saía sem DDI, não formava JID e a Evolution devolvia 400.
 */
import assert from 'assert';
import { normalizeNumber } from './waSend';

// ── Telefone brasileiro digitado no cadastro (sem DDI) ──────────────────────
assert.equal(normalizeNumber('(41) 99593-7861'), '5541995937861', 'celular com máscara');
assert.equal(normalizeNumber('41995937861'), '5541995937861', 'celular só dígitos');
assert.equal(normalizeNumber('4133334444'), '554133334444', 'fixo, 10 dígitos');
assert.equal(normalizeNumber('41 9959-37861'), '5541995937861', 'espaços e hífen no meio');

// ── Já veio completo (webhook manda o JID com DDI) ──────────────────────────
assert.equal(normalizeNumber('5541995937861'), '5541995937861', 'não duplica o DDI');
assert.equal(normalizeNumber('554133334444'), '554133334444', 'fixo já com DDI');

// ── DDD 55 (Santa Maria/RS): a armadilha óbvia ─────────────────────────────
// 11 dígitos começando com 55 é DDD, não DDI. Tem que virar 5555…
assert.equal(normalizeNumber('55999887766'), '5555999887766', 'DDD 55 ganha o DDI');

// ── Estrangeiro: não inventa DDI em cima ───────────────────────────────────
assert.equal(normalizeNumber('351912345678'), '351912345678', 'Portugal passa intacto');

// ── Lixo é recusado antes de gastar request ────────────────────────────────
assert.equal(normalizeNumber('123'), null, 'curto demais');
assert.equal(normalizeNumber(''), null, 'vazio');
assert.equal(normalizeNumber('abc-def'), null, 'sem dígito nenhum');
assert.equal(normalizeNumber('  '), null, 'só espaço');

console.log('waSend: número montado corretamente em todos os casos');
