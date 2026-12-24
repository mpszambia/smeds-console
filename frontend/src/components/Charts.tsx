import { Paper, Text } from '@mantine/core';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/** A titled chart panel. The label is read out by screen readers. */
export function ChartPanel({ title, children }: { title: string; children: ReactNode }) {
  return (
    <Paper withBorder p="sm" px="md" component="figure" m={0} aria-label={title} style={{ minWidth: 0 }}>
      <Text fw={600} mb={8}>{title}</Text>
      {children}
    </Paper>
  );
}

export interface Bar {
  label: string;
  count: number;
  /** Where the bar leads: usually the list filtered to it. */
  to?: string;
}

/** Horizontal bars, biggest first; the leader in brand red. Rows past `max` are summed as "Other …". */
export function BarList({ bars, max = 8, otherNoun = 'items', empty = 'Nothing recorded.', format = (v) => v.toLocaleString('en-GB') }:
  { bars: Bar[] | undefined; max?: number; otherNoun?: string; empty?: string; format?: (v: number) => string }) {
  if (bars === undefined) return null; // still loading
  const shown = bars.length > max ? [...bars.slice(0, max - 1), {
    label: `Other ${bars.length - (max - 1)} ${otherNoun}`,
    count: bars.slice(max - 1).reduce((n, b) => n + b.count, 0),
  }] : bars;
  const top = Math.max(1, ...shown.map((b) => b.count));
  if (bars.length === 0) return <Text fz={13} c="dimmed">{empty}</Text>;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 5 }}>
      {shown.map((b, i) => {
        const row = (
          <>
            <span style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{b.label}</span>
            <span style={{ height: 11, borderRadius: 4, width: `${(b.count / top) * 100}%`, background: i === 0 ? '#D40924' : '#9FB3BD' }} />
            <span style={{ textAlign: 'right', fontWeight: 600, fontVariantNumeric: 'tabular-nums' }}>{format(b.count)}</span>
          </>
        );
        const style = { display: 'grid', gridTemplateColumns: 'minmax(64px, 42%) minmax(24px, 1fr) auto', alignItems: 'center', gap: 10, fontSize: 12.5, color: 'inherit', textDecoration: 'none' } as const;
        return 'to' in b && b.to
          ? <Link key={b.label} to={b.to} style={style}>{row}</Link>
          : <div key={b.label} style={style}>{row}</div>;
      })}
    </div>
  );
}

/** Vertical bars by month ("YYYY-MM"); missing months in the range are drawn as zero. */
export function MonthBars({ points, months, format = (v) => v.toLocaleString('en-GB'), empty = 'Nothing in this period.', end }:
  { points: { month: string; value: number }[] | undefined; months: number; format?: (v: number) => string; empty?: string;
    /** Last month shown, as an ISO date or 'YYYY-MM'; defaults to this month. */ end?: string }) {
  const loading = points === undefined;
  const now = end ? new Date(Number(end.slice(0, 4)), Number(end.slice(5, 7)) - 1, 1) : new Date();
  const keys = Array.from({ length: months }, (_, i) => {
    const d = new Date(now.getFullYear(), now.getMonth() - (months - 1 - i), 1);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
  });
  const byKey = new Map((points ?? []).map((p) => [p.month, Number(p.value)]));
  const values = keys.map((k) => byKey.get(k) ?? 0);
  const top = Math.max(1, ...values);
  const anything = values.some((v) => v > 0);
  return (
    <div style={{ position: 'relative', display: 'flex', gap: months > 8 ? 6 : 12, alignItems: 'flex-end', height: 132, borderBottom: '1px solid #E3E7EA', paddingBottom: 4 }}>
      {keys.map((k, i) => (
        <div key={k} style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'flex-end', gap: 4, height: '100%' }}>
          {values[i] > 0 && <span style={{ fontSize: 11, fontWeight: 600 }}>{format(values[i])}</span>}
          <span style={{ width: '62%', height: Math.max(values[i] > 0 ? 2 : 1, (values[i] / top) * 90), borderRadius: '4px 4px 0 0', background: values[i] > 0 ? '#9FB3BD' : '#E3E7EA' }} />
          <span style={{ fontSize: 11, color: '#5B6770', whiteSpace: 'nowrap' }} title={MONTHS[Number(k.slice(5, 7)) - 1]}>
            {months > 8 ? MONTHS[Number(k.slice(5, 7)) - 1].charAt(0) : MONTHS[Number(k.slice(5, 7)) - 1]}
          </span>
        </div>
      ))}
      {!anything && !loading && <Text fz={13} c="dimmed" style={{ position: 'absolute', inset: 0, display: 'grid', placeItems: 'center' }}>{empty}</Text>}
    </div>
  );
}

/** Compact thousands: 12 → "12", 4 500 → "4.5k", 212 000 → "212k". */
export function compact(v: number) {
  if (v >= 1_000_000) return `${(v / 1_000_000).toFixed(v >= 10_000_000 ? 0 : 1)}m`;
  if (v >= 10_000) return `${Math.round(v / 1000)}k`;
  if (v >= 1000) return `${(v / 1000).toFixed(1)}k`;
  return String(Math.round(v));
}
