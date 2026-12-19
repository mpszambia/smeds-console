import { Anchor } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';
import { humanize } from '@/lib/format';

export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="Contracts views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

const TONES: Record<string, 'good' | 'pending' | 'bad' | 'neutral'> = { ACTIVE: 'good', REGISTERED: 'pending', EXPIRED: 'bad', COMPLETE: 'neutral' };

export function ContractStatusChip({ status }: { status?: string }) {
  return <StatusChip label={humanize(status)} tone={TONES[status ?? ''] ?? 'neutral'} />;
}

export function ContractLink({ id, number }: { id: number; number: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover" style={{ fontVariantNumeric: "tabular-nums" }}>{number || `Contract ${id}`}</Anchor>;
}

/** Contract value = agreed volume × unit price (only meaningful when both are set). */
export const contractValue = (c: { volume: number; unitPrice: number }) => Number(c.volume) * Number(c.unitPrice);
