// Academia Kontrolya — lo que calcula «Mi capacitación» con lo que manda el servidor.

// El primer módulo que no está terminado (el que «Sigue»); null si ya terminó todos.
export const nextModuleKey = modules => {
  const pending = (modules || []).find(mod => mod.status !== 'done');
  return pending ? pending.key : null;
};

export const percent = (done, total) =>
  total ? Math.round((Number(done) / Number(total)) * 100) : 0;

// Por qué no se puede hacer todavía (clave de ACADEMY.*), o null. `needs` lo manda el
// servidor: practice_contact (falta el Cliente de práctica) o practice_case (falta su caso).
export const stepBlockedKey = step => {
  if (!step || !step.blocked || step.status === 'done') return null;
  return step.needs === 'practice_case' ? 'BLOCKED_CASE' : 'BLOCKED';
};

// La etiqueta del tipo de paso (clave de ACADEMY.*): lección, ejercicio, o el nivel de un
// paso de configuración (indispensable / recomendado / cuando estés listo).
export const stepTypeKey = step => {
  if (step.kind === 'lesson') return 'LESSON';
  if (step.kind === 'setup') return `LEVEL.${step.level || 'recommended'}`;
  return 'EXERCISE';
};

// ¿Algún módulo se hace con el Cliente de práctica? (si no, no se muestra su tarjeta).
export const usesPractice = modules =>
  (modules || []).some(mod =>
    mod.steps.some(step => step.needs || step.key === 'practica')
  );

// Pestañas (2026-12-04): «Bienvenida» (módulos con tab welcome) y «Mi capacitación» (los demás).
export const WELCOME = 'welcome';
export const TRAINING = 'training';

export const modulesOf = (modules, tab) =>
  (modules || []).filter(mod => (mod.tab || TRAINING) === tab);

// Con qué pestaña abre: la que pide la liga (?tab=welcome|training); si no, Bienvenida mientras
// le falte algo de ahí, y si no, Mi capacitación.
export const defaultTab = (modules, asked) => {
  const welcome = modulesOf(modules, WELCOME);
  if (asked === WELCOME && welcome.length) return WELCOME;
  if (asked === TRAINING) return TRAINING;
  return welcome.some(mod => mod.status !== 'done') ? WELCOME : TRAINING;
};

// Las tarjetas de «Cómo funciona Kontrolya»: la clave del texto y la guía de Dali que abre «Ver más».
export const HOW_CARDS = [
  { key: 'conversaciones', icon: 'chat', guide: 'conversaciones' },
  { key: 'clientes', icon: 'people', guide: 'clientes' },
  { key: 'casos', icon: 'briefcase', guide: 'casos' },
  { key: 'agenda', icon: 'calendar', guide: 'agenda' },
  { key: 'cotizaciones', icon: 'document', guide: 'cotizaciones' },
];

// La primera vez que alguien entra a una cuenta nueva (creada hace 14 días o menos) se le lleva a
// Mi capacitación › Bienvenida, una sola vez (ui_settings.welcome_seen).
export const WELCOME_DAYS = 14;
export const shouldShowWelcome = ({ uiSettings, account, now }) => {
  if (!account || !account.created_at) return false;
  if ((uiSettings || {}).welcome_seen) return false;
  const created = new Date(account.created_at).getTime();
  const today = (now || new Date()).getTime();
  return today - created <= WELCOME_DAYS * 24 * 60 * 60 * 1000;
};
