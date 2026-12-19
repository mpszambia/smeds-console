import { Anchor, Group } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';
import { KIND_LABELS, type Kind } from './api';

export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="Schemes views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function ActiveChip({ active }: { active: boolean }) {
  return active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />;
}

export function KindChips({ kinds }: { kinds: Kind[] }) {
  if (kinds.length === 0) return <>–</>;
  return <Group gap={4} wrap="wrap">{kinds.map((k) => <StatusChip key={k} label={KIND_LABELS[k] ?? k} tone="neutral" />)}</Group>;
}

export function SchemeLink({ id, name }: { id: number; name: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover">{name}</Anchor>;
}
