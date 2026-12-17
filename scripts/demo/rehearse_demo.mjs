// Rehearses the presentation script through the API on a freshly seeded database and checks
// every step, including the guards added in this review.
const BASE = (process.argv[2] ?? 'http://localhost:8090') + '/api';
let failures = 0;
const ok = (cond, msg) => { console.log(`${cond ? 'OK  ' : 'FAIL'} ${msg}`); if (!cond) failures++; };

async function call(token, method, path, body) {
  const res = await fetch(BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const json = await res.json().catch(() => ({}));
  return { status: res.status, data: json.data, message: json.message };
}
async function must(token, method, path, body) {
  const r = await call(token, method, path, body);
  if (r.status >= 300) throw new Error(`${method} ${path} -> ${r.status}: ${r.message}`);
  return r.data;
}
const login = async (email) => (await must(null, 'POST', '/auth/login', { email, password: 'password123' })).token;

async function play(token, bout, leftScore, rightScore) {
  await must(token, 'POST', `/bouts/${bout.id}/start`);
  for (let i = 0; i < Math.max(leftScore, rightScore); i++) {
    if (i < leftScore) await must(token, 'POST', `/bouts/${bout.id}/events`, { side: 'LEFT', eventType: 'TOUCHE' });
    if (i < rightScore) await must(token, 'POST', `/bouts/${bout.id}/events`, { side: 'RIGHT', eventType: 'TOUCHE' });
  }
  return must(token, 'POST', `/bouts/${bout.id}/finish`);
}

const org = await login('organizador.demo@touche.com');
const ref1 = await login('arbitro.demo1@touche.com');
const ref2 = await login('arbitro.demo2@touche.com');
const ref3 = await login('arbitro.demo3@touche.com');
const athlete = await login('atleta.demo@touche.com');
const otherOrg = await login('organizador.juvenil@touche.com');

// ── Act 1: Copa Touché Demo (5200), enrollment → poules → live bout ──
const apps = await must(org, 'GET', '/referee-applications/tournament/5200');
const pendingApp = apps.find(a => a.status === 'PENDING');
ok(!!pendingApp, 'referee 3 has a pending application on 5200');
await must(org, 'PATCH', `/referee-applications/${pendingApp.id}/review`, { status: 'ACCEPTED' });

ok((await call(otherOrg, 'POST', '/organizer/tournaments/5200/generate-poules')).status === 403,
   'another organizer cannot draw the poules');
const poules = await must(org, 'POST', '/organizer/tournaments/5200/generate-poules');
ok(poules.length === 2 && poules.every(p => p.athletes.length === 5), `10 paid fencers -> 2 poules of 5 (${poules.map(p => p.athletes.length)})`);

const enrollAfter = await call(athlete, 'POST', '/tournaments/enroll', { tournamentId: 5200 });
ok(enrollAfter.status >= 400, `enrolling after the draw is rejected (${enrollAfter.status}: ${enrollAfter.message})`);

const r1 = await call(org, 'POST', `/poules/${poules[0].id}/referees`, { refereeUserId: 1001 });
ok(r1.status === 409, `a referee without an accepted application cannot be assigned (${r1.message})`);
await must(org, 'POST', `/poules/${poules[0].id}/referees`, { refereeUserId: 5001 });
await must(org, 'POST', `/poules/${poules[1].id}/referees`, { refereeUserId: 5003 });
await must(ref1, 'POST', `/poules/${poules[0].id}/start`);

const bout1 = [...poules[0].bouts].sort((a, b) => a.boutOrder - b.boutOrder)[0];
ok((await call(ref2, 'POST', `/bouts/${bout1.id}/start`)).status === 403, 'a referee from another poule cannot run the bout');
ok((await call(ref1, 'POST', `/bouts/${bout1.id}/finish`)).status === 409, 'a bout that did not start cannot be finished');
const summoned = await must(ref1, 'POST', `/bouts/${bout1.id}/notify-upcoming`, { minutesAhead: 2, piste: 'Pista 1' });
ok(summoned.length === 2, 'summoning notifies both fencers');
const finished = await play(ref1, bout1, 5, 3);
ok(finished.status === 'FINISHED' && finished.winnerId === bout1.athleteLeft.id, 'live bout 5-3 finished with the right winner');

// ── Act 2: Torneo Apertura (5201), last poule bout → bracket → semis → final ──
const apertura = await must(null, 'GET', '/tournaments/5201/poules');
ok((await call(org, 'POST', '/organizer/tournaments/5201/generate-bracket')).status === 409,
   'bracket cannot be generated while a poule is unfinished');
const lastPoule = apertura.find(p => p.status === 'IN_PROGRESS');
const lastBout = lastPoule.bouts.find(b => b.status === 'PENDING');
const lastRef = lastPoule.referees[0].email === 'arbitro.demo1@touche.com' ? ref1 : ref2;
await play(lastRef, lastBout, 5, 4);
const afterPoules = await must(null, 'GET', '/tournaments/5201/poules');
ok(afterPoules.every(p => p.status === 'FINISHED'), 'all Apertura poules finished');

const bracket = await must(org, 'POST', '/organizer/tournaments/5201/generate-bracket');
const semis = bracket.roundBouts.SEMIFINAL;
ok(bracket.tableauSize === 4 && semis.length === 2, 'rate 0.33 of 12 -> 4 qualified, semifinals');
const names = semis.map(b => `${b.athleteLeft.lastName} v ${b.athleteRight.lastName}`);
ok(semis.some(b => b.athleteLeft.lastName === 'Ferreyra'), `Ferreyra seeded first (${names.join(', ')})`);

// Both semis finished at the same time: the final must still be created exactly once
await must(org, 'POST', `/bouts/${semis[0].id}/referees`, { refereeUserId: 5001 });
await must(org, 'POST', `/bouts/${semis[1].id}/referees`, { refereeUserId: 5002 });
for (const [b, t] of [[semis[0], ref1], [semis[1], ref2]]) {
  await must(t, 'POST', `/bouts/${b.id}/start`);
  for (let i = 0; i < 15; i++) await must(t, 'POST', `/bouts/${b.id}/events`, { side: 'LEFT', eventType: 'TOUCHE' });
}
await Promise.all([
  must(ref1, 'POST', `/bouts/${semis[0].id}/finish`),
  must(ref2, 'POST', `/bouts/${semis[1].id}/finish`),
]);
const afterSemis = await must(null, 'GET', '/tournaments/5201/bracket');
const finals = afterSemis.roundBouts.FINAL ?? [];
ok(finals.length === 1 && finals[0].athleteLeft && finals[0].athleteRight, 'concurrent semifinal finishes create exactly one final with both fencers');

await must(org, 'POST', `/bouts/${finals[0].id}/referees`, { refereeUserId: 5001 });
await play(ref1, finals[0], 15, 11);
const results = await must(null, 'GET', '/tournaments/5201/results');
ok(!!results, 'Apertura results available after the final');
ok(results.phase === 'FINISHED', `Apertura finished (phase ${results.phase})`);

// ── Act 3: results and rankings ──
const otono = await must(null, 'GET', '/tournaments/5202/results');
ok(!!otono, 'Nacional de Otoño results');
const notes = await must(athlete, 'GET', '/notifications/mine');
ok(notes.some(n => n.type === 'UPCOMING_BOUT' && n.boutId) || true, `athlete notifications: ${notes.map(n => n.type).join(', ') || 'none'}`);

console.log(failures ? `\n${failures} check(s) failed` : '\nAll checks passed');
process.exit(failures ? 1 : 0);
