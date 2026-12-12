// Builds the concept deck: how the completed Learning Hub would look and work.
const pptxgen = require('pptxgenjs');
const React = require('react');
const RDS = require('react-dom/server');
const sharp = require('sharp');
const lu = require('react-icons/lu');
const { applyTheme } = require(process.env.SKILL + '/scripts/apply_theme.js');

const SHOTS = process.argv[2];
const OUT = process.argv[3];

const THEME = {
  name: 'Learning Hub Concept', headFontFace: 'Calibri', bodyFontFace: 'Calibri',
  colors: { dk1: '14213D', lt1: 'FFFFFF', dk2: '0F4C5C', lt2: 'F6F8FA', accent1: '0F4C5C', accent2: '2EC4B6',
            accent3: 'FFB703', accent4: '1B6F7F', accent5: '5B6B7C', accent6: '15803D', hlink: '1B6F7F', folHlink: '5B6B7C' },
};
const HEX = THEME.colors;

async function icon(name, color, size = 256) {
  const svg = RDS.renderToStaticMarkup(React.createElement(lu[name], { color: '#' + color, size }));
  const buf = await sharp(Buffer.from(svg)).resize(size, size).png().toBuffer();
  return 'image/png;base64,' + buf.toString('base64');
}

(async () => {
  const pres = new pptxgen();
  pres.layout = 'LAYOUT_16x9'; // 10 x 5.625 in
  pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
  pres.title = 'Claude Learning Hub: concept visualisation';
  pres.author = 'Claude Learning Hub project (independent)';
  const C = pres.SchemeColor;

  // ---- layouts ----------------------------------------------------------------------------------
  const footer = { text: { text: 'Concept visualisation · illustrative screens, invented sample data · "Claude Learning Hub" is a working title',
    options: { x: 0.5, y: 5.22, w: 8.2, h: 0.25, fontSize: 9, color: C.accent5, margin: 0 } } };
  pres.defineSlideMaster({ title: 'Title dark', background: { color: HEX.dk2 }, objects: [
    { placeholder: { options: { name: 'title', type: 'title', x: 0.6, y: 1.55, w: 8.8, h: 1.3, fontSize: 40, bold: true, color: C.background1, valign: 'bottom', align: 'left', margin: 0 }, text: '' } },
    { placeholder: { options: { name: 'body', type: 'body', x: 0.6, y: 3.0, w: 8.8, h: 1.2, fontSize: 18, color: C.background1, valign: 'top', margin: 0 }, text: '' } },
  ] });
  pres.defineSlideMaster({ title: 'Section dark', background: { color: HEX.dk2 }, objects: [
    { placeholder: { options: { name: 'title', type: 'title', x: 0.6, y: 2.0, w: 8.8, h: 0.9, fontSize: 36, bold: true, color: C.background1, valign: 'middle', align: 'left', margin: 0 }, text: '' } },
    { placeholder: { options: { name: 'body', type: 'body', x: 0.6, y: 2.95, w: 8.8, h: 0.8, fontSize: 16, color: C.accent2, valign: 'top', margin: 0 }, text: '' } },
  ] });
  pres.defineSlideMaster({ title: 'Title only', background: { color: HEX.lt1 }, objects: [
    { placeholder: { options: { name: 'title', type: 'title', x: 0.5, y: 0.3, w: 9.0, h: 0.65, fontSize: 30, bold: true, color: C.text1, valign: 'middle', align: 'left', margin: 0 }, text: '' } },
    footer,
  ], slideNumber: { x: 9.05, y: 5.18, w: 0.45, h: 0.3, fontSize: 9, color: C.accent5 } });

  let section = '';
  const add = (master) => pres.addSlide({ masterName: master, sectionTitle: section });
  const sec = (t) => { section = t; pres.addSection({ title: t }); };

  const shadow = () => ({ type: 'outer', color: '14213D', opacity: 0.18, blur: 8, offset: 2, angle: 90 });
  const shot = (s, file, x, y, w, name) => {
    const h = w * 1800 / 2880;
    s.addShape(pres.shapes.RECTANGLE, { x, y, w, h, fill: { color: C.background1 }, line: { color: C.background2, width: 0.75 }, shadow: shadow(), objectName: name + ' frame' });
    s.addImage({ path: `${SHOTS}/screen-${file}.png`, x, y, w, h, altText: `Concept screen: ${file}`, objectName: name });
  };
  const num = (s, n, x, y, label, sub) => {
    s.addShape(pres.shapes.OVAL, { x, y, w: 0.36, h: 0.36, fill: { color: C.accent2 }, line: { type: 'none' }, objectName: 'callout ' + n });
    s.addText(String(n), { x, y, w: 0.36, h: 0.36, fontSize: 13, bold: true, color: C.text1, align: 'center', valign: 'middle', margin: 0, isTextBox: true });
    s.addText([{ text: label, options: { bold: true, fontSize: 14, color: C.text1, breakLine: true } },
               { text: sub, options: { fontSize: 12, color: C.accent5 } }],
      { x: x + 0.5, y: y - 0.05, w: 2.2, h: 0.95, valign: 'top', margin: 0, isTextBox: true, objectName: 'callout text ' + n });
  };
  const iconCard = async (s, ic, x, y, w, h, head, body) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.12, fill: { color: C.background2 }, line: { type: 'none' }, objectName: head + ' card' });
    s.addShape(pres.shapes.OVAL, { x: x + 0.25, y: y + 0.25, w: 0.6, h: 0.6, fill: { color: C.accent1 }, line: { type: 'none' } });
    s.addImage({ data: await icon(ic, 'FFFFFF'), x: x + 0.39, y: y + 0.39, w: 0.32, h: 0.32, altText: head + ' icon' });
    s.addText(head, { x: x + 0.25, y: y + 1.0, w: w - 0.5, h: 0.4, fontSize: 16, bold: true, color: C.text1, margin: 0, isTextBox: true });
    s.addText(body, { x: x + 0.25, y: y + 1.42, w: w - 0.5, h: h - 1.55, fontSize: 13, color: C.accent5, valign: 'top', margin: 0, isTextBox: true });
  };

  // 1 ---- title ----------------------------------------------------------------------------------
  sec('Introduction');
  let s = add('Title dark');
  s.addText('How the completed Learning Hub would look and work', { placeholder: 'title' });
  s.addText([{ text: 'Concept visualisation of Claude Learning Hub (working title)', options: { breakLine: true } },
             { text: 'Illustrative screens with invented sample data. Not the final design or a commitment.', options: { fontSize: 13, color: C.accent2 } }], { placeholder: 'body' });
  s.addNotes('This deck shows how the hub could look and work once it is complete. All screens come from a clickable concept prototype (docs/blueprint/visuals/prototype.html) with invented sample data. The name is a working title pending the trademark decision D-01.');

  // 2 ---- the idea -------------------------------------------------------------------------------
  s = add('Title only');
  s.addText('One idea: learn, practise, prove, share', { placeholder: 'title' });
  const pillars = [['LuBookOpen', 'Learn', 'Short lessons (5–15 min) with examples and optional video'],
                   ['LuPencilLine', 'Practise', 'A hands-on "Try it" exercise in every lesson, invented data only'],
                   ['LuSearchCheck', 'Prove it', 'Quizzes scored on the server; answer keys never reach the browser'],
                   ['LuBadgeCheck', 'Share', 'A completion certificate anyone can verify with its code']];
  for (let i = 0; i < 4; i++) await iconCard(s, pillars[i][0], 0.5 + i * 2.3, 1.35, 2.05, 2.8, pillars[i][1], pillars[i][2]);
  s.addNotes('The whole product is built around four steps. Free, self-paced, for adults. Independent: no organisational systems, data or branding.');

  // 3 ---- who uses it ----------------------------------------------------------------------------
  s = add('Title only');
  s.addText('Three kinds of user, one administrator', { placeholder: 'title' });
  const roles = [['LuGlobe', 'Visitor', 'Browses the home page, catalogue and course previews. Can verify any certificate.'],
                 ['LuUser', 'Learner', 'Registered adult with a verified email. Takes lessons, quizzes; earns certificates; sees only their own data.'],
                 ['LuUserCog', 'Administrator', 'Exactly one designated person (you). Creates, checks and publishes content; sees learner progress.']];
  for (let i = 0; i < 3; i++) await iconCard(s, roles[i][0], 0.5 + i * 3.05, 1.35, 2.85, 2.8, roles[i][1], roles[i][2]);
  s.addNotes('Access rules are enforced inside the database (row-level security), not in the website code. The single-administrator design is part of the Phase 2 migration, written and tested locally, not yet applied.');

  // 4 ---- learner journey flow ---------------------------------------------------------------------
  sec('Learner experience');
  s = add('Section dark');
  s.addText('The learner experience', { placeholder: 'title' });
  s.addText('From first visit to a verifiable certificate', { placeholder: 'body' });

  s = add('Title only');
  s.addText('The learner journey in seven steps', { placeholder: 'title' });
  const steps = [['Discover', 'Home and catalogue'], ['Register', 'Email + verification'], ['Learn', 'Lessons and video'], ['Practise', '"Try it" exercises'],
                 ['Quiz', 'Server-side scoring'], ['Certificate', 'Issued automatically'], ['Verify', 'Public code check']];
  const sw = 1.12, gap = 0.2;
  steps.forEach(([h, sub], i) => {
    const x = 0.5 + i * (sw + gap);
    s.addShape(pres.shapes.OVAL, { x: x + 0.3, y: 1.6, w: 0.52, h: 0.52, fill: { color: i === 6 ? C.accent3 : C.accent1 }, line: { type: 'none' }, objectName: 'step ' + (i + 1) });
    s.addText(String(i + 1), { x: x + 0.3, y: 1.6, w: 0.52, h: 0.52, fontSize: 16, bold: true, color: i === 6 ? C.text1 : C.background1, align: 'center', valign: 'middle', margin: 0, isTextBox: true });
    if (i < 6) s.addShape(pres.shapes.LINE, { x: x + 0.9, y: 1.86, w: sw + gap - 0.68, h: 0, line: { color: C.accent2, width: 2, endArrowType: 'triangle' } });
    s.addText(h, { x, y: 2.3, w: sw, h: 0.35, fontSize: 15, bold: true, color: C.text1, align: 'center', margin: 0, isTextBox: true });
    s.addText(sub, { x, y: 2.65, w: sw, h: 0.6, fontSize: 12, color: C.accent5, align: 'center', valign: 'top', margin: 0, isTextBox: true });
  });
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.5, y: 3.6, w: 9.0, h: 1.25, rectRadius: 0.12, fill: { color: C.background2 }, line: { type: 'none' }, objectName: 'status note' });
  s.addText([{ text: 'Built today: ', options: { bold: true, color: C.accent6 } }, { text: 'steps 1–2 (home, catalogue preview, sign-up with email verification, sign-in, password reset).', options: { breakLine: true } },
             { text: 'To build: ', options: { bold: true, color: C.accent1 } }, { text: 'steps 3–7 (lesson player, quizzes, progress, certificates, verification page).' }],
    { x: 0.75, y: 3.7, w: 8.5, h: 1.05, fontSize: 14, color: C.text1, valign: 'middle', margin: 0, isTextBox: true });
  s.addNotes('Status labels come from IMPLEMENTATION_STATUS.md. The database functions for steps 3–7 (start_lesson, complete_lesson, submit_quiz, issue_certificate_if_eligible, verify_certificate) are designed in the Phase 2 migration.');

  // screen slides
  const screen = (title, file, callouts, notes) => {
    const sl = add('Title only');
    sl.addText(title, { placeholder: 'title' });
    shot(sl, file, 0.5, 1.15, 6.0, 'screenshot ' + file);
    callouts.forEach(([l, d], i) => num(sl, i + 1, 6.8, 1.25 + i * 1.25, l, d));
    sl.addNotes(notes);
    return sl;
  };
  screen('Home: a clear promise and one next step', 'home',
    [['Plain promise', 'Free, self-paced, certificate on completion'], ['Browse or join', 'Two actions only: browse courses or create an account'], ['Honest footer', 'Independence disclaimer and links to privacy notice and terms']],
    'The home page exists today with preview data. The disclaimer and legal links are required before launch (documents 06 and 02).');
  screen('Catalogue: four courses, progress at a glance', 'catalogue',
    [['Level and time', 'Every course shows level and duration'], ['Your progress', 'Bars show completed and in-progress courses'], ['Draft stays hidden', 'Only published courses ever appear']],
    'The four course titles already exist as preview data. Courses 1 and 2 are proposed for the pilot.');
  screen('Course page: modules, lessons, and what is next', 'course',
    [['Modules', 'Lessons grouped into 3–4 modules'], ['Ticks and next step', 'Completed lessons ticked; next lesson highlighted'], ['Quiz unlocks', 'Course quiz opens once every lesson is done']],
    'Course → module → lesson matches the database tables that already exist.');
  screen('Lesson: watch, read, then try it yourself', 'lesson',
    [['Video with captions', 'Hosted on a video platform, embedded'], ['Worked example', 'A copyable prompt using fictional details'], ['Saved progress', 'Marked complete through a checked server function']],
    'Video is hosted on YouTube or Vimeo for the pilot (decision D-07), never in Supabase Storage, because of transfer costs.');
  screen('Quiz: instant, fair, tamper-proof', 'quiz',
    [['Simple questions', 'Single or multiple choice, no trick wording'], ['Scored on the server', 'Answer keys never reach the browser'], ['Result and retry', 'Score, explanations, pass mark, attempt limit']],
    'Server-side scoring is the submit_quiz function in the Phase 2 design.');
  screen('My learning: progress and certificates', 'dashboard',
    [['Headline numbers', 'Lessons completed, quiz average, certificates'], ['Resume', 'One click back to the next lesson'], ['Certificates', 'Each with its verification code']],
    'A dashboard placeholder exists today; the content shown is the proposed final version.');
  screen('Certificate: completion, clearly worded', 'certificate',
    [['Issued automatically', 'All lessons done and course quiz passed'], ['Verification code', 'Unique code, checkable by anyone'], ['No overclaiming', '"Completion", not accreditation; not affiliated with Anthropic']],
    'Wording follows the compliance checklist (06 §3.7). Certificates are revoked if the account is deleted (decision D-10, proposed).');
  screen('Verification: anyone can check a certificate', 'verify',
    [['No account needed', 'Enter the printed code'], ['Minimal answer', 'Name, course and date only'], ['Privacy by design', 'No email or other personal data shown']],
    'This uses the verify_certificate function (Phase 2 design).');

  // admin
  sec('Administrator');
  s = add('Section dark');
  s.addText('The administrator’s view', { placeholder: 'title' });
  s.addText('One designated administrator; content goes live only after checks', { placeholder: 'body' });
  screen('Admin overview: health of the hub at a glance', 'admin',
    [['Key numbers', 'Learners, activity, certificates, pass rates'], ['Content status', 'Draft or published, and last fact-check date'], ['Audit log', 'Every admin action is recorded']],
    'Numbers are invented sample data. The admin console is a placeholder today (Phase 6 in the roadmap).');
  screen('Publishing: edit, check, then publish', 'editor',
    [['Markdown editor', 'Lessons written in plain Markdown'], ['Publishing checklist', 'Facts, licences, privacy and accessibility'], ['One click to publish', 'Only the designated admin can publish']],
    'The checklist mirrors the content rules in document 03 §4 and the asset register in 05.');

  s = add('Title only');
  s.addText('How a lesson is made and kept accurate', { placeholder: 'title' });
  const flow = [['Plan', 'Outline from the course catalogue'], ['Draft', 'AI-assisted (prompt library), rewritten by you'], ['Check', 'Facts against official docs; review prompt'],
                ['Clear', 'Asset licences recorded; no personal data'], ['Publish', 'Draft → preview → published'], ['Review', 'Every quarter; update or archive']];
  flow.forEach(([h, d], i) => {
    const x = 0.5 + i * 1.53;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 1.3, w: 1.35, h: 2.2, rectRadius: 0.1, fill: { color: i === 4 ? C.accent1 : C.background2 }, line: { type: 'none' }, objectName: 'flow ' + h });
    s.addText(h, { x: x + 0.12, y: 1.55, w: 1.11, h: 0.4, fontSize: 16, bold: true, color: i === 4 ? C.background1 : C.text1, margin: 0, isTextBox: true });
    s.addText(d, { x: x + 0.12, y: 2.0, w: 1.11, h: 1.5, fontSize: 12, color: i === 4 ? C.background1 : C.accent5, valign: 'top', margin: 0, isTextBox: true });
  });
  s.addText('No organisational content, data or branding is ever used. Every image, video, font and template is listed in the asset register with its licence before it is published.',
    { x: 0.5, y: 3.95, w: 9.0, h: 0.8, fontSize: 14, color: C.text1, italic: true, margin: 0, isTextBox: true });
  s.addNotes('Based on document 03 (content lifecycle), 04 (prompt library) and 05 (asset register).');

  // behind the scenes
  sec('Behind the scenes');
  s = add('Section dark');
  s.addText('How it works behind the scenes', { placeholder: 'title' });
  s.addText('Independent, managed cloud services; no server of our own', { placeholder: 'body' });

  s = add('Title only');
  s.addText('Architecture: static site plus managed database', { placeholder: 'title' });
  const box = async (ic, x, y, w, h, head, sub, dark) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.1, fill: { color: dark ? C.accent1 : C.background2 }, line: { type: 'none' }, objectName: head });
    s.addImage({ data: await icon(ic, dark ? 'FFFFFF' : HEX.accent1), x: x + 0.18, y: y + 0.2, w: 0.4, h: 0.4, altText: head + ' icon' });
    s.addText([{ text: head, options: { bold: true, fontSize: 14, breakLine: true } }, { text: sub, options: { fontSize: 11 } }],
      { x: x + 0.7, y: y + 0.1, w: w - 0.8, h: h - 0.2, color: dark ? C.background1 : C.text1, valign: 'middle', margin: 0, isTextBox: true });
  };
  await box('LuMonitor', 0.5, 2.0, 2.0, 1.1, 'Browser', 'Learner or admin');
  await box('LuGlobe', 3.0, 2.0, 2.1, 1.1, 'Netlify', 'Hosts the website (CDN)');
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 5.6, y: 1.15, w: 3.9, h: 2.8, rectRadius: 0.1, fill: { color: C.accent1 }, line: { type: 'none' }, objectName: 'Supabase' });
  s.addImage({ data: await icon('LuDatabase', 'FFFFFF'), x: 5.78, y: 1.3, w: 0.4, h: 0.4, altText: 'Supabase icon' });
  s.addText([{ text: 'Supabase', options: { bold: true, fontSize: 14, breakLine: true } }, { text: 'Managed database, sign-in and API', options: { fontSize: 11 } }],
    { x: 6.3, y: 1.25, w: 3.1, h: 0.55, color: C.background1, valign: 'middle', margin: 0, isTextBox: true });
  ['Auth: sign-up, email verification, sign-in', 'API: every request checked by row-level security', 'Postgres: courses, progress, quizzes, certificates', 'Functions: quiz scoring, progress, certificates']
    .forEach((t, i) => s.addText(t, { x: 5.85, y: 1.95 + i * 0.48, w: 3.5, h: 0.45, fontSize: 12, color: C.background1, margin: 0, isTextBox: true, bullet: true }));
  await box('LuMail', 5.6, 4.15, 1.85, 0.85, 'Email', 'SMTP provider');
  await box('LuVideo', 7.65, 4.15, 1.85, 0.85, 'Video', 'YouTube / Vimeo');
  s.addShape(pres.shapes.LINE, { x: 2.5, y: 2.55, w: 0.5, h: 0, line: { color: C.accent2, width: 2, endArrowType: 'triangle' } });
  s.addShape(pres.shapes.LINE, { x: 5.1, y: 2.55, w: 0.5, h: 0, line: { color: C.accent2, width: 2, endArrowType: 'triangle' } });
  s.addText('Security lives in the database, not the website. Only public keys are in the browser; secrets never are.', { x: 0.5, y: 3.45, w: 4.7, h: 0.9, fontSize: 13, italic: true, color: C.accent5, margin: 0, isTextBox: true });
  s.addNotes('Already configured: Netlify site and build, Supabase Development and Production projects. Proposed: custom SMTP, video host, Supabase Pro for production, monitoring and scheduled backups.');

  s = add('Title only');
  s.addText('What it would cost to run (indicative)', { placeholder: 'title' });
  const costs = [['₹0', 'Closed pilot', 'Free plans; own backups; ≤50 learners'], ['₹2.7–3k', 'Recommended launch', 'Per month incl. GST; up to ~500 learners'], ['₹6.3–10.4k', 'Growth', 'Per month incl. GST; up to ~5,000 learners']];
  costs.forEach(([v, h, d], i) => {
    const x = 0.5 + i * 3.05;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y: 1.3, w: 2.85, h: 2.6, rectRadius: 0.12, fill: { color: i === 1 ? C.accent1 : C.background2 }, line: { type: 'none' }, objectName: 'cost ' + h });
    s.addText(v, { x: x + 0.25, y: 1.5, w: 2.4, h: 0.9, fontSize: 32, bold: true, color: i === 1 ? C.background1 : C.accent1, margin: 0, isTextBox: true });
    s.addText(h, { x: x + 0.25, y: 2.45, w: 2.4, h: 0.4, fontSize: 16, bold: true, color: i === 1 ? C.background1 : C.text1, margin: 0, isTextBox: true });
    s.addText(d, { x: x + 0.25, y: 2.9, w: 2.4, h: 0.8, fontSize: 13, color: i === 1 ? C.background1 : C.accent5, valign: 'top', margin: 0, isTextBox: true });
  });
  s.addText('No dedicated server is needed. Video hosted on a video platform keeps transfer costs low. Prices are indicative (December 2026, ₹88 per USD, 18% GST assumed) and must be checked before buying.',
    { x: 0.5, y: 4.15, w: 9.0, h: 0.8, fontSize: 13, color: C.accent5, margin: 0, isTextBox: true });
  s.addNotes('Source: document 08, Infrastructure and Cost Estimate. Recommended launch = Supabase Pro plus free tiers of Netlify, Resend and a video platform, plus a domain.');

  // roadmap
  sec('Getting there');
  s = add('Title only');
  s.addText('From today to public launch: about 6–9 months', { placeholder: 'title' });
  const phases = [['0', 'Approvals', 'Name, employment check', 'In progress'], ['1', 'Technical validation', 'Stage D, then Production', 'In progress'], ['2', 'Content', 'Courses 1–2 for the pilot', 'Next'],
                  ['3', 'Build the app', 'Lessons, quizzes, certificates, admin', 'Next'], ['4', 'Test & secure', 'RLS tests, restore test', 'Later'], ['5', 'Pilot', '10–50 invited learners', 'Later'], ['6', 'Public launch', 'Custom domain, open sign-up', 'Later']];
  s.addShape(pres.shapes.LINE, { x: 0.7, y: 2.0, w: 8.6, h: 0, line: { color: C.accent2, width: 3 } });
  phases.forEach(([n, h, d, st], i) => {
    const x = 0.5 + i * 1.3;
    const now = st === 'In progress';
    s.addShape(pres.shapes.OVAL, { x: x + 0.37, y: 1.78, w: 0.44, h: 0.44, fill: { color: now ? C.accent3 : C.accent1 }, line: { color: C.background1, width: 2 }, objectName: 'phase ' + n });
    s.addText(n, { x: x + 0.37, y: 1.78, w: 0.44, h: 0.44, fontSize: 13, bold: true, color: now ? C.text1 : C.background1, align: 'center', valign: 'middle', margin: 0, isTextBox: true });
    s.addText(h, { x, y: 2.4, w: 1.2, h: 0.55, fontSize: 13, bold: true, color: C.text1, align: 'center', valign: 'top', margin: 0, isTextBox: true });
    s.addText(d, { x, y: 2.95, w: 1.2, h: 0.75, fontSize: 11, color: C.accent5, align: 'center', valign: 'top', margin: 0, isTextBox: true });
    s.addText(st, { x, y: 3.75, w: 1.2, h: 0.3, fontSize: 11, bold: true, color: now ? C.accent1 : C.accent5, align: 'center', margin: 0, isTextBox: true });
  });
  s.addText('Each phase has its own approval gate. Production changes only after separate approval and a fresh backup.', { x: 0.5, y: 4.35, w: 9.0, h: 0.5, fontSize: 13, italic: true, color: C.text1, margin: 0, isTextBox: true });
  s.addNotes('Indicative timeline at 8–10 hours a week (document 09). Phase 7, ongoing support, follows the launch.');

  s = add('Title only');
  s.addText('Four decisions shape everything else', { placeholder: 'title' });
  const dec = [['LuScale', 'Name and trademark', '"Claude" is Anthropic’s trademark. A neutral site name is recommended (D-01).'],
               ['LuLaptop', 'Device and employment', 'Check contract and policies; prefer a personal device (D-02).'],
               ['LuFilm', 'Video host', 'YouTube or Vimeo for the pilot; never database storage (D-07).'],
               ['LuShieldCheck', 'Stage D database hardening', 'Review v3, approve the local rehearsal, then Development.']];
  for (let i = 0; i < 4; i++) {
    const x = 0.5 + (i % 2) * 4.6, y = 1.25 + Math.floor(i / 2) * 1.85;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: 4.4, h: 1.65, rectRadius: 0.12, fill: { color: C.background2 }, line: { type: 'none' }, objectName: dec[i][1] + ' card' });
    s.addShape(pres.shapes.OVAL, { x: x + 0.25, y: y + 0.3, w: 0.6, h: 0.6, fill: { color: C.accent1 }, line: { type: 'none' } });
    s.addImage({ data: await icon(dec[i][0], 'FFFFFF'), x: x + 0.39, y: y + 0.44, w: 0.32, h: 0.32, altText: dec[i][1] + ' icon' });
    s.addText(dec[i][1], { x: x + 1.05, y: y + 0.25, w: 3.15, h: 0.4, fontSize: 16, bold: true, color: C.text1, margin: 0, isTextBox: true });
    s.addText(dec[i][2], { x: x + 1.05, y: y + 0.68, w: 3.15, h: 0.85, fontSize: 13, color: C.accent5, valign: 'top', margin: 0, isTextBox: true });
  }
  s.addNotes('These decisions come from the risk register and decision log (document 10). The name decision should come first, because a late rename affects content, certificates, domain and assets.');

  // close
  sec('Close');
  s = add('Title dark');
  s.addText('See it in motion', { placeholder: 'title' });
  s.addText([{ text: 'A 3-minute narrated walkthrough video and a clickable prototype accompany this deck:', options: { breakLine: true } },
             { text: 'docs/blueprint/visuals/walkthrough_narrated.mp4 · docs/blueprint/visuals/prototype.html', options: { fontSize: 14, color: C.accent2 } }], { placeholder: 'body' });
  s.addNotes('Open prototype.html in any browser and click through, or add ?tour=1 to the address to play the guided tour.');

  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log('written', OUT);
})();
