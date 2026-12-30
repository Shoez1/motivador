process.env.SQLITE_PATH = ':memory:';
process.env.API_KEY = 'test-api-key';

const { test } = require('node:test');
const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');

const srv = require('./index.js');

const VALID_QUOTES = [
  {
    text: 'A constancia transforma o que a motivacao sozinha nao sustenta.',
    author: 'Autor Um',
    sourceUrl: 'https://www.pensador.com/frases_motivacionais/'
  },
  {
    text: 'Pequenos passos consistentes constroem grandes mudancas ao longo do tempo.',
    author: 'Autor Dois',
    sourceUrl: 'https://www.pensador.com/frases_motivacionais/'
  },
  {
    text: 'Cuide da sua energia como cuida dos seus sonhos todos os dias.',
    author: 'Autor Tres',
    sourceUrl: 'https://www.pensador.com/frases_motivacionais/'
  }
];

function fingerprint(text) {
  const normalized = String(text)
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  return createHash('sha256').update(normalized).digest('hex');
}

async function seedQuoteCache(db, periodo, quotes = VALID_QUOTES) {
  await db.run(
    `INSERT OR REPLACE INTO quote_cache (cache_key, payload, created_at)
     VALUES (?, ?, ?)`,
    [
      `pensador:${periodo}`,
      JSON.stringify({ dateKey: '2026-05-24', quotes }),
      Date.now()
    ]
  );
}

test('normalizePeriodo accepts only manha and tarde', () => {
  assert.equal(srv.normalizePeriodo('manha'), 'manha');
  assert.equal(srv.normalizePeriodo('tarde'), 'tarde');
  assert.equal(srv.normalizePeriodo('noite'), null);
  assert.equal(srv.normalizePeriodo(''), null);
});

test('clampSentence adds punctuation and truncates long text', () => {
  assert.equal(srv.clampSentence('Sem ponto final'), 'Sem ponto final.');
  assert.equal(srv.clampSentence('Ja tem ponto.'), 'Ja tem ponto.');

  const longText = `${'Frase muito longa '.repeat(30)}.`;
  const clamped = srv.clampSentence(longText);
  assert.ok(clamped.length <= 240, `expected <= 240, got ${clamped.length}`);
  assert.match(clamped, /[.!?]$/);
});

test('decodeHtmlEntities decodes accents and numeric entities', () => {
  assert.equal(
    srv.decodeHtmlEntities('Motiva&ccedil;&atilde;o &#233; &#x2764;'),
    'Motivação é ❤'
  );
});

test('msUntilNextBrasiliaTime computes delay to the next window', () => {
  const morning = new Date('2026-05-24T14:00:00Z'); // 11:00 BRT
  assert.equal(srv.msUntilNextBrasiliaTime(18, 0, morning), 7 * 60 * 60 * 1000);

  const dawn = new Date('2026-05-24T05:00:00Z'); // 02:00 BRT
  assert.equal(srv.msUntilNextBrasiliaTime(5, 0, dawn), 3 * 60 * 60 * 1000);

  const exact = new Date('2026-05-24T08:00:00Z'); // 05:00 BRT
  assert.equal(srv.msUntilNextBrasiliaTime(5, 0, exact), 24 * 60 * 60 * 1000);
});

test('extractPensadorQuotes uses only the author inside the same card', () => {
  const html = `
    <div class="card">
      <p class="frase">Primeira frase sem autor e longa o suficiente para passar.</p>
    </div>
    <div class="card">
      <p class="frase">Segunda frase com autor valido e longa o suficiente para passar.</p>
      <span class="author-name">Autor Correto</span>
    </div>
  `;

  const quotes = srv.extractPensadorQuotes(html, 'https://www.pensador.com/teste/');
  assert.equal(quotes.length, 1);
  assert.equal(quotes[0].author, 'Autor Correto');
  assert.match(quotes[0].text, /^Segunda frase/);
});

test('extractPensadorQuotes extracts text and author from a card', () => {
  const html = `
    <p class="frase">A calma tamb&eacute;m &eacute; uma forma de coragem todos os dias.</p>
    <span class="author-name">Autor Exemplo</span>
  `;

  const quotes = srv.extractPensadorQuotes(html, 'https://www.pensador.com/teste/');
  assert.equal(quotes.length, 1);
  assert.equal(quotes[0].text, 'A calma também é uma forma de coragem todos os dias.');
  assert.equal(quotes[0].author, 'Autor Exemplo');
});

test('assignDeviceDailyPhrase is stable, records history and avoids seen texts', async () => {
  const db = await srv.getDb();
  await seedQuoteCache(db, 'manha');

  const first = await srv.assignDeviceDailyPhrase(db, 'device-alpha', 'manha');
  const second = await srv.assignDeviceDailyPhrase(db, 'device-alpha', 'manha');
  assert.equal(second.id, first.id);
  assert.ok(first.id.startsWith('quote-'));

  const historyCount = await db.get(
    'SELECT COUNT(*) as n FROM device_text_history WHERE device_id = ?',
    ['device-alpha']
  );
  assert.equal(historyCount.n, 1);

  const sentCount = await db.get(
    'SELECT COUNT(*) as n FROM sent WHERE device_id = ?',
    ['device-alpha']
  );
  assert.equal(sentCount.n, 1);

  const seenDevice = 'device-seen';
  await db.run(
    'INSERT OR IGNORE INTO device_text_history (device_id, text_hash, first_sent_at) VALUES (?, ?, ?)',
    [seenDevice, fingerprint(VALID_QUOTES[0].text), Date.now()]
  );
  const assigned = await srv.assignDeviceDailyPhrase(db, seenDevice, 'manha');
  assert.notEqual(assigned.texto, srv.clampSentence(VALID_QUOTES[0].text));
});

test('assignDeviceDailyPhrase serializes concurrent requests for the same device', async () => {
  const db = await srv.getDb();
  await seedQuoteCache(db, 'tarde');

  const [a, b] = await Promise.all([
    srv.assignDeviceDailyPhrase(db, 'device-concurrent', 'tarde'),
    srv.assignDeviceDailyPhrase(db, 'device-concurrent', 'tarde')
  ]);

  assert.equal(a.id, b.id);

  const rows = await db.all(
    `SELECT phrase_id FROM device_daily_phrases
     WHERE device_id = ? AND periodo = ?`,
    ['device-concurrent', 'tarde']
  );
  assert.equal(rows.length, 1);
});

test('HTTP API validates headers and period and serves cached test data', async () => {
  const db = await srv.getDb();
  await seedQuoteCache(db, 'manha');

  const server = srv.app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  const port = server.address().port;
  const base = `http://127.0.0.1:${port}`;

  try {
    const health = await fetch(`${base}/health`);
    assert.equal(health.status, 200);

    const noKey = await fetch(`${base}/api/frase?periodo=manha`);
    assert.equal(noKey.status, 401);

    const noDevice = await fetch(`${base}/api/frase?periodo=manha`, {
      headers: { 'x-api-key': 'test-api-key' }
    });
    assert.equal(noDevice.status, 400);

    const badPeriod = await fetch(`${base}/api/frase?periodo=noite`, {
      headers: {
        'x-api-key': 'test-api-key',
        'x-device-id': 'device-http'
      }
    });
    assert.equal(badPeriod.status, 400);

    const teste = await fetch(`${base}/api/teste?periodo=manha`);
    assert.equal(teste.status, 200);
    const body = await teste.json();
    assert.equal(body.ok, true);
    assert.equal(body.quote_count, VALID_QUOTES.length);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});

test('start rejects when API_KEY is missing', async () => {
  const previous = process.env.API_KEY;
  process.env.API_KEY = '';
  try {
    await assert.rejects(() => srv.start(), /API_KEY/);
  } finally {
    process.env.API_KEY = previous;
  }
});
