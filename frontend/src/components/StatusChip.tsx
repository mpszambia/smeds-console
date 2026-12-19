import classes from './ui.module.css';

export type StatusTone = 'good' | 'pending' | 'bad' | 'neutral';

const TONES: Record<StatusTone, { background: string; color: string }> = {
  good: { background: '#E3F3E8', color: '#1E6B34' },
  pending: { background: '#FFF1D6', color: '#7A4F00' },
  bad: { background: '#FCE4E4', color: '#A3101E' },
  neutral: { background: '#EEF0F2', color: '#4B5560' },
};

/** Status always carries its word; colour only supports it. */
export function StatusChip({ label, tone }: { label: string; tone: StatusTone }) {
  return <span className={classes.chip} style={TONES[tone]}>{label}</span>;
}
