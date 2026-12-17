// Plays the demo tournaments through the real API so every row in the seed is produced by
// the backend's own logic (FIE bout order, standings, tableau seeding, bracket advancement).
// Usage: node play_demo.mjs http://localhost:8090
const BASE = (process.argv[2] ?? 'http://localhost:8090') + '/api';
const PASSWORD = 'password123';

// Deterministic RNG so the seed is reproducible
let seed = 20261217;
const rand = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 2147483648);
const randInt = (lo, hi) => lo + Math.floor(rand() * (hi - lo + 1));

// Higher = stronger. Nicolás (5110, the presenter's athlete) dominates the Apertura poules.
const STRENGTH = {
  5110: 9, 5111: 7, 5112: 6, 5113: 6, 5114: 5, 5115: 5, 5116: 8,
  5117: 4, 5118: 7, 5119: 4, 5120: 3, 5121: 3, 5122: 5, 5123: 6,
};

async function call(token, method, path, body) {
  const res = await fetch(BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(`${method} ${path} -> ${res.status}: ${json.message ?? ''}`);
  return json.data;
}

async function login(email) {
  return (await call(null, 'POST', '/auth/login', { email, password: PASSWORD })).token;
}

const org = await login('organizador.demo@touche.com');
const ref1 = await login('arbitro.demo1@touche.com');
const ref2 = await login('arbitro.demo2@touche.com');
const REFEREES = [{ id: 5001, token: ref1 }, { id: 5002, token: ref2 }];

/** Plays one bout to the end with a plausible score, as the referee would. */
async function playBout(bout, referee, { favour } = {}) {
  const left = bout.athleteLeft.id;
  const right = bout.athleteRight.id;
  const target = bout.touchesTarget;
  const sL = STRENGTH[left] ?? 5;
  const sR = STRENGTH[right] ?? 5;
  let leftWins = rand() < sL / (sL + sR);
  if (favour === left) leftWins = true;
  if (favour === right) leftWins = false;
  const loserScore = randInt(Math.max(0, target - 4 - randInt(0, 3)), target - 1);
  const final = leftWins ? [target, loserScore] : [loserScore, target];

  await call(referee.token, 'POST', `/bouts/${bout.id}/start`);
  // Interleave the touches so the event log reads like a real bout
  const touches = [];
  let l = 0, r = 0;
  while (l < final[0] || r < final[1]) {
    const pickLeft = r >= final[1] || (l < final[0] && rand() < 0.5);
    if (pickLeft) { l++; touches.push('LEFT'); } else { r++; touches.push('RIGHT'); }
  }
  // The winning touch must be the last one
  const winSide = leftWins ? 'LEFT' : 'RIGHT';
  const lastWin = touches.lastIndexOf(winSide);
  touches.splice(lastWin, 1);
  touches.push(winSide);
  for (const side of touches) {
    await call(referee.token, 'POST', `/bouts/${bout.id}/events`, { side, eventType: 'TOUCHE' });
  }
  if (rand() < 0.15) {
    await call(referee.token, 'POST', `/bouts/${bout.id}/events`, { side: rand() < 0.5 ? 'LEFT' : 'RIGHT', eventType: 'YELLOW_CARD' });
  }
  const elapsed = bout.eliminationRound ? randInt(200, 420) % 180 + 60 : randInt(70, 175);
  await call(referee.token, 'PATCH', `/bouts/${bout.id}/time`, { elapsedSeconds: Math.min(elapsed, 180), timerPaused: true });
  return call(referee.token, 'POST', `/bouts/${bout.id}/finish`);
}

async function drawPoules(tournamentId) {
  const poules = await call(org, 'POST', `/organizer/tournaments/${tournamentId}/generate-poules`);
  for (const [i, poule] of poules.entries()) {
    const referee = REFEREES[i % REFEREES.length];
    await call(org, 'POST', `/poules/${poule.id}/referees`, { refereeUserId: referee.id });
    for (const bout of poule.bouts) {
      await call(org, 'PATCH', `/bouts/${bout.id}/piste`, { piste: `Pista ${i + 1}` });
    }
  }
  return poules;
}

async function playPoules(tournamentId, poules, { leaveLastBoutOfPoule } = {}) {
  for (const [i, poule] of poules.entries()) {
    const referee = REFEREES[i % REFEREES.length];
    await call(referee.token, 'POST', `/poules/${poule.id}/start`);
    const bouts = [...poule.bouts].sort((a, b) => a.boutOrder - b.boutOrder);
    const toPlay = poule.number === leaveLastBoutOfPoule ? bouts.slice(0, -1) : bouts;
    for (const bout of toPlay) {
      await playBout(bout, referee, { favour: tournamentId === 5201 ? 5110 : undefined });
    }
  }
}

async function playElimination(tournamentId) {
  await call(org, 'POST', `/organizer/tournaments/${tournamentId}/generate-bracket`);
  for (;;) {
    const bracket = await call(org, 'GET', `/tournaments/${tournamentId}/bracket`);
    const pending = Object.values(bracket.roundBouts).flat()
      .filter(b => b.status === 'PENDING' && b.athleteLeft && b.athleteRight);
    if (pending.length === 0) break;
    for (const [i, bout] of pending.entries()) {
      const referee = REFEREES[i % REFEREES.length];
      await call(org, 'POST', `/bouts/${bout.id}/referees`, { refereeUserId: referee.id });
      await call(org, 'PATCH', `/bouts/${bout.id}/piste`, { piste: i % 2 === 0 ? 'Pista Central' : 'Pista 2' });
      const fresh = await call(org, 'GET', `/bouts/${bout.id}`);
      await playBout(fresh, referee);
    }
  }
}

// 5202 — finished tournament: full poules and a full bracket
const finishedPoules = await drawPoules(5202);
await playPoules(5202, finishedPoules);
await playElimination(5202);
console.log('5202 phase:', (await call(null, 'GET', '/tournaments/5202/results')) ? 'results ok' : '?');

// 5201 — poules in progress with one bout left in the last poule
const apertura = await drawPoules(5201);
await playPoules(5201, apertura, { leaveLastBoutOfPoule: apertura.length });
const left = (await call(null, 'GET', '/tournaments/5201/poules'))
  .map(p => `poule ${p.number}: ${p.finishedBouts}/${p.totalBouts} ${p.status}`);
console.log('5201', left.join(' | '));
